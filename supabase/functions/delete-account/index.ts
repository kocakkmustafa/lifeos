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
//   * `account_deletion_receipts`'te aynı key TAMAMLANMIŞ olarak
//     bulunursa, silme mantığı TEKRAR ÇALIŞTIRILMAZ — aynı receipt
//     replay:true ile döner (ağ kesintisi sonrası güvenli retry).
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
//   user_profiles, trackers, tracker_entries vb. tablolarda FK'lar
//   `ON DELETE CASCADE` ile auth.users(id)'e bağlı. Bu nedenle
//   deleteUser çağrısı zincirleme silme tetikler.
//   account_deletion_receipts auth.users'a FK'LI DEĞİL (bilerek — bkz.
//   20260819100000_account_deletion_receipts.sql): receipt, kullanıcı
//   satırı silindikten SONRA da idempotency-key ile okunabilir kalmalı.
//
// DEPLOY:
//   supabase functions deploy delete-account --no-verify-jwt=false
//   (JWT doğrulaması zorunlu — anon access yasak)

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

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
    const { data: existing } = await adminClient
      .from("account_deletion_receipts")
      .select("user_id, completed_at, tables_processed, warnings")
      .eq("idempotency_key", idempotencyKey)
      .maybeSingle();

    if (existing?.completed_at) {
      // Already fully processed — return the SAME receipt, do nothing
      // destructive again. Safe retry after a network blip.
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

    if (!existing) {
      // First time we've seen this key — record intent BEFORE anything
      // destructive, so a crash mid-deletion still leaves a trace.
      const { error: insertError } = await adminClient
        .from("account_deletion_receipts")
        .insert({ idempotency_key: idempotencyKey, user_id: userId });
      if (insertError && insertError.code !== "23505") {
        // 23505 = unique_violation: a concurrent request already inserted
        // this exact key — safe to fall through and continue as normal.
        return new Response(
          JSON.stringify({
            error: "Failed to record deletion intent",
            details: insertError.message,
          }),
          {
            status: 500,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }
    }
    // else: a receipt exists but completed_at is null — a prior attempt
    // started and never finished. Fall through and redo the deletion; the
    // table-delete loop and the deleteUser tolerance below are both safe
    // to repeat.
  }

  // 3a. Veri tablolarını sil (CASCADE FK'lar varsa otomatik tetiklenir,
  // yine de explicit cleanup ekleyelim).
  const tablesToClean = [
    "user_profiles",
    "trackers",
    "tracker_entries",
    "household_members",
    "household_invitations",
    "households",
    "weekly_insights",
    "ai_memory_facts",
    "subscriptions",
    "device_health_kit",
  ];

  const deletionErrors: string[] = [];
  for (const table of tablesToClean) {
    const { error } = await adminClient
      .from(table)
      .delete()
      .eq("user_id", userId);
    if (error) {
      // Postgres 42P01 = undefined_table; PostgREST PGRST205 = table not found
      // in schema cache. Either means the table simply doesn't exist on this
      // project (drift) and is safe to skip. Match on the typed error code
      // rather than brittle substring matching on the message.
      const code = (error as { code?: string }).code;
      const isMissingTable = code === "42P01" || code === "PGRST205";
      if (!isMissingTable) {
        deletionErrors.push(`${table}: ${error.message}`);
      }
    }
  }

  // 3b. Auth kullanıcısını sil. "Not found" = başka bir istek (veya bu
  // isteğin daha önceki bir denemesi) zaten sildi — idempotent retry'de
  // bu bir hata DEĞİL, başarı olarak ele alınır.
  const { error: deleteError } = await adminClient.auth.admin.deleteUser(userId);
  if (deleteError) {
    const alreadyGone = deleteError.message?.toLowerCase().includes("not found") ||
      (deleteError as { status?: number }).status === 404;
    if (!alreadyGone) {
      return new Response(
        JSON.stringify({
          error: "Failed to delete auth user",
          details: deleteError.message,
          partialDeletion: deletionErrors,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }
  }

  // 4. İdempotency kaydını tamamlandı işaretle (varsa).
  if (idempotencyKey) {
    await adminClient
      .from("account_deletion_receipts")
      .update({
        completed_at: new Date().toISOString(),
        tables_processed: tablesToClean.length,
        warnings: deletionErrors,
      })
      .eq("idempotency_key", idempotencyKey);
  }

  // 5. Başarılı — audit log için console (Supabase logs).
  // PII minimizasyonu (KVKK/GDPR): yalnız userId loglanır, e-posta ASLA.
  console.log(
    `[delete-account] User deleted: ${userId} — ` +
    `${deletionErrors.length} table cleanup warnings`,
  );

  return new Response(
    JSON.stringify({
      success: true,
      userId,
      tablesProcessed: tablesToClean.length,
      warnings: deletionErrors,
      idempotencyKey,
      replay: false,
    }),
    {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    },
  );
});
