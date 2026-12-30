// delete-account — Server-side hesap silme edge function.
//
// Apple App Store Guideline 5.1.1(v) zorunluluğu: hesap oluşturma sunan
// uygulamaların hesap silme akışı da sunması gerekiyor.
//
// FLOW:
//   1. İstemci JWT'sini doğrula (Supabase auth)
//   1b. Taze giriş (LIFE-181): JWT `amr` zamanı 600 sn'den eskiyse ya da
//       okunamıyorsa 403 {"error":"reauthentication_required",
//       "max_auth_age_seconds":600}; anonim kullanıcı muaf (auth_age.ts).
//   2. (varsa) idempotencyKey ile önceki-tamamlanmış-mı kontrolü — LIFEOS-P0-03
//   3. Kullanıcı verisini dar SECURITY DEFINER RPC ile temizle
//      (delete_account_cleanup_step; tablo DML'i service_role'de değil)
//   4. auth.admin.deleteUser() ile auth kullanıcısını sil
//   5. 200 dön — istemci local session'ı temizler ve onboarding'e döner
//
// IDEMPOTENCY (LIFEOS-P0-03, roadmap §9): istemci opsiyonel bir
// `{idempotencyKey}` body'si gönderebilir. Verilirse:
//   * Aynı kullanıcıya ait tamamlanmış receipt tarihsel kanıttır. getUser
//     hesabın halen var olduğunu doğruladıysa cleanup yeniden çalışır;
//     restore/backfill sonrasında eski receipt başarı diye yayımlanmaz.
//     Silinmiş Auth kullanıcısı JWT ile tekrar doğrulanamaz; kayıp yanıt
//     için destek mutabakatı gerekebilir.
//   * Bulunmazsa, silmeden ÖNCE requested_at ile bir satır yazılır (yarım
//     kalan denemenin izi kalsın), sonra silme çalışır, en sonda
//     completed_at/tables_processed/warnings ile işaretlenir.
// GERİYE UYUMLULUK: idempotencyKey verilmezse (body hiç yok veya alan
// eksik/geçersiz) — eski istemci sürümleri için — davranış BİREBİR eski
// (idempotency mantığı tamamen atlanır, doğrudan silme). Bu ZORUNLU
// (5.1.1(v)) ve zaten yayında bir akış; sözleşmeyi kırıcı değiştirmek
// güncellenmemiş kurulumlarda hesap silmeyi bozar.
//
// CASCADE NOTLARI:
//   Birçok tabloda auth.users FK'si `ON DELETE CASCADE`; invitation
//   consumed_by FK'si NO ACTION. Açık cleanup önce bu referansı ayırır.
//   account_deletion_receipts auth.users'a FK'LI DEĞİL (bilerek — bkz.
//   20260819100000_account_deletion_receipts.sql): receipt, kullanıcı
//   satırı silindikten sonra audit için kalır; aynı JWT ile replay
//   yapılabileceği anlamına gelmez.
//
// GÖVDE SINIRI + CORS (YENI-6): istek gövdesi 4 KiB'ı aşarsa 413 (handler.ts).
// CORS yalnız DELETE_ACCOUNT_ALLOWED_ORIGINS listesindeki kökenlere açılır
// (varsayılan: hiçbiri; yerel uygulama Origin göndermez).
//
// DEPLOY (sıra önemli): önce göç 20261214010000 (H1, canlı göç), sonra
//   supabase functions deploy delete-account
//   Ters sıra RPC yokluğundan hesap silmeyi kırar (her adım hata → auth
//   silinmez → 500). RPC'den önceki bir sürüme dönmeden önce tablo yetkileri
//   geri verilir: supabase/rollbacks/20261223010000_*.sql (L2-110).
//   LIFE-181 SIRASI (H1): bu sürüm, 403 reauthentication_required yanıtını
//   işleyen istemci sürümü mağazada yayındayken dağıtılır; önce dağıtılırsa
//   eski istemcide 10 dk'dan eski oturumla silme genel hata verir.
//   (verify_jwt = true supabase/config.toml'dan gelir; bayrak elle verilmez.
//   JWT doğrulaması zorunlu — anon access yasak)

import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import {
  cleanupSteps,
  deleteDataThenAuth,
  prepareOwnedDeletionIntent,
} from "./deletion_contract.ts";
import { createDeleteAccountHandler } from "./handler.ts";
import { sessionFor } from "./auth_age.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { publishableKeyOr } from "../_shared/publishable_key.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";

const allowedOrigins = (Deno.env.get("DELETE_ACCOUNT_ALLOWED_ORIGINS") ?? "")
  .split(",").map((s) => s.trim()).filter((s) => s.length > 0);

const handler = createDeleteAccountHandler({
  allowedOrigins,
  authenticate: async (authHeader) => {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const publishableKey = publishableKeyOr(
      "delete-account",
      Deno.env.get("SUPABASE_ANON_KEY"),
    );
    // JWT doğrulama — yayımlanabilir anahtar + caller'ın session token'ı
    const userClient = createClient(supabaseUrl, publishableKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user }, error: userError } = await userClient.auth
      .getUser();
    if (userError || !user) return { error: userError?.message ?? null };
    // LIFE-181: sign-in age from the (already verified) JWT's amr claim.
    return sessionFor(authHeader, user, Date.now());
  },
  prepareIntent: (userId, idempotencyKey) => {
    const adminClient = admin();
    return prepareOwnedDeletionIntent(
      userId,
      async () => {
        const { data, error } = await adminClient
          .from("account_deletion_receipts")
          .select("user_id, completed_at, tables_processed, warnings")
          .eq("idempotency_key", idempotencyKey)
          .maybeSingle();
        return { data, error };
      },
      async () => {
        const { error } = await adminClient
          .from("account_deletion_receipts")
          .insert({ idempotency_key: idempotencyKey, user_id: userId });
        return { error };
      },
    );
  },
  // 3a. Veri tablolarını sil (CASCADE FK'lar varsa otomatik tetiklenir,
  // yine de explicit cleanup ekleyelim).
  // 3b. Stop before auth deletion when any existing table failed to clean.
  // Keeping the auth user preserves an authenticated retry path. Every
  // cleanup table is required by this source's migrations; no error is safe
  // to reinterpret as completed erasure.
  deleteDataThenAuth: (userId) => {
    const adminClient = admin();
    return deleteDataThenAuth(
      cleanupSteps.map((step) => step.label),
      // One narrow SECURITY DEFINER RPC per step label (LIFE-192): the table,
      // column and operation of each step live in the function body
      // (20261214010000_delete_account_cleanup_rpc.sql), kept in step with
      // cleanupSteps by deletion_cleanup_rpc_test.ts.
      async (label) => {
        const { error } = await adminClient.rpc(
          "delete_account_cleanup_step",
          { p_user: userId, p_step: label },
        );
        return { error };
      },
      () => adminClient.auth.admin.deleteUser(userId),
    );
  },
  // 4. İdempotency kaydını tamamlandı işaretle.
  completeReceipt: async (idempotencyKey, userId, tablesProcessed) => {
    const { data: completed, error: receiptError } = await admin()
      .from("account_deletion_receipts")
      .update({
        completed_at: new Date().toISOString(),
        tables_processed: tablesProcessed,
        warnings: [],
      })
      .eq("idempotency_key", idempotencyKey)
      .eq("user_id", userId)
      .select("idempotency_key")
      .maybeSingle();
    return !receiptError && !!completed;
  },
});

Deno.serve(closedWhenIncomplete("delete-account", "main", handler));

function admin() {
  // Service role ile veri silme + auth silme
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    serviceKeyFor("delete-account"),
  );
}
