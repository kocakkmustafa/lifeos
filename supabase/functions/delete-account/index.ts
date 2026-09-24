// delete-account — Server-side hesap silme edge function.
//
// Apple App Store Guideline 5.1.1(v) zorunluluğu: hesap oluşturma sunan
// uygulamaların hesap silme akışı da sunması gerekiyor.
//
// FLOW:
//   1. İstemci JWT'sini doğrula (Supabase auth)
//   2. (varsa) idempotencyKey ile önceki-tamamlanmış-mı kontrolü — LIFEOS-P0-03
//   3. Tüm user-data tablolarındaki kayıtları sil (RLS uygulanacak)
//   4. auth.admin.deleteUser() ile auth kullanıcısını sil
//   5. 200 dön — istemci local session'ı temizler ve onboarding'e döner
//
// IDEMPOTENCY (LIFEOS-P0-03, roadmap §9): istemci opsiyonel bir
// `{idempotencyKey}` body'si gönderebilir. Verilirse:
//   * `account_deletion_receipts`'te aynı kullanıcıya ait key TAMAMLANMIŞ
//     bulunursa, silme mantığı TEKRAR ÇALIŞTIRILMAZ — receipt replay edilir.
//     Auth silindikten sonra JWT geçersizleşebilir; kayıp yanıt için replay
//     garanti değildir, destek mutabakatı gerekebilir.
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
// DEPLOY:
//   supabase functions deploy delete-account --no-verify-jwt=false
//   (JWT doğrulaması zorunlu — anon access yasak)

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import {
  cleanupSteps,
  deleteDataThenAuth,
  prepareOwnedDeletionIntent,
} from "./deletion_contract.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  // CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(
      JSON.stringify({ error: "Method not allowed" }),
      {
        status: 405,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY")!;

  // 1. JWT doğrulama — anon client + caller'ın session token'ı
  const authHeader = req.headers.get("Authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return new Response(
      JSON.stringify({ error: "Missing authorization header" }),
      {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const { data: { user }, error: userError } = await userClient.auth.getUser();
  if (userError || !user) {
    return new Response(
      JSON.stringify({ error: "Invalid token", details: userError?.message }),
      {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  const userId = user.id;

  // 2. İdempotency key — opsiyonel, geriye uyumlu (üstteki not).
  let idempotencyKey: string | null = null;
  try {
    const body = await req.json();
    const raw = body?.idempotencyKey;
    if (
      typeof raw === "string" && raw.length >= 8 && raw.length <= 128
    ) {
      idempotencyKey = raw;
    }
  } catch {
    // Body yok / JSON değil — eski istemci sürümü. idempotencyKey null
    // kalır, akış aşağıda hiç dokunulmamış eski davranışa düşer.
  }

  // 3. Service role ile veri silme + auth silme
  const adminClient = createClient(supabaseUrl, supabaseServiceKey);

  if (idempotencyKey) {
    const intent = await prepareOwnedDeletionIntent(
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
    if (intent.kind === "conflict") {
      return new Response(
        JSON.stringify({ error: "Deletion request conflict" }),
        {
          status: 409,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    if (intent.kind === "error") {
      return new Response(
        JSON.stringify({ error: "Failed to record deletion intent" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    if (intent.kind === "replay") {
      const existing = intent.receipt;
      // Historical receipts could be marked complete despite cleanup
      // warnings. Never replay those as a confirmed remote deletion.
      if (!Array.isArray(existing.warnings) || existing.warnings.length > 0) {
        return new Response(
          JSON.stringify({
            error: "Previous remote deletion unconfirmed",
            replay: true,
          }),
          {
            status: 409,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }
      // Already fully processed for this authenticated user — return the
      // same receipt without repeating destructive work.
      return new Response(
        JSON.stringify({
          success: true,
          userId: existing.user_id,
          tablesProcessed: existing.tables_processed,
          warnings: existing.warnings,
          idempotencyKey,
          replay: true,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
    // An owned but incomplete receipt can safely retry table cleanup.
  }

  // 3a. Veri tablolarını sil (CASCADE FK'lar varsa otomatik tetiklenir,
  // yine de explicit cleanup ekleyelim).
  // 3b. Stop before auth deletion when any existing table failed to clean.
  // Keeping the auth user preserves an authenticated retry path. Every
  // cleanup table is required by this source's migrations; no error is safe
  // to reinterpret as completed erasure.
  const outcome = await deleteDataThenAuth(
    cleanupSteps.map((step) => step.label),
    async (label) => {
      const step = cleanupSteps.find((candidate) => candidate.label === label)!;
      const { error } = "nullify" in step
        ? await adminClient.from(step.table).update({ consumed_by: null }).eq(
          step.column,
          userId,
        )
        : await adminClient.from(step.table).delete().eq(step.column, userId);
      return { error };
    },
    () => adminClient.auth.admin.deleteUser(userId),
  );
  if (!outcome.completed) {
    console.error(
      `[delete-account] Incomplete deletion for ${userId}: ${outcome.stage}`,
      outcome.stage === "data" ? outcome.failedTables : [],
    );
    return new Response(
      JSON.stringify({ error: "Remote account deletion incomplete" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }

  // 4. İdempotency kaydını tamamlandı işaretle (varsa).
  if (idempotencyKey) {
    const { data: completed, error: receiptError } = await adminClient
      .from("account_deletion_receipts")
      .update({
        completed_at: new Date().toISOString(),
        tables_processed: outcome.tablesProcessed,
        warnings: [],
      })
      .eq("idempotency_key", idempotencyKey)
      .eq("user_id", userId)
      .select("idempotency_key")
      .maybeSingle();
    if (receiptError || !completed) {
      return new Response(
        JSON.stringify({ error: "Deletion receipt unconfirmed" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
  }

  // 5. Başarılı — audit log için console (Supabase logs).
  // PII minimizasyonu (KVKK/GDPR): yalnız userId loglanır, e-posta ASLA.
  console.log(
    `[delete-account] User deleted: ${userId} — ` +
      "0 table cleanup warnings",
  );

  return new Response(
    JSON.stringify({
      success: true,
      userId,
      tablesProcessed: outcome.tablesProcessed,
      warnings: [],
      idempotencyKey,
      replay: false,
    }),
    {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    },
  );
});
