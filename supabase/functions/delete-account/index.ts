// delete-account — Server-side hesap silme edge function.
//
// Apple App Store Guideline 5.1.1(v) zorunluluğu: hesap oluşturma sunan
// uygulamaların hesap silme akışı da sunması gerekiyor.
//
// FLOW:
//   1. İstemci JWT'sini doğrula (Supabase auth)
//   2. Tüm user-data tablolarındaki kayıtları sil (RLS uygulanacak)
//   3. auth.admin.deleteUser() ile auth kullanıcısını sil
//   4. 200 dön — istemci local session'ı temizler ve onboarding'e döner
//
// CASCADE NOTLARI:
//   user_profiles, trackers, tracker_entries vb. tablolarda FK'lar
//   `ON DELETE CASCADE` ile auth.users(id)'e bağlı. Bu nedenle
//   deleteUser çağrısı zincirleme silme tetikler.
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

  // 2. Service role ile veri silme + auth silme
  const adminClient = createClient(supabaseUrl, supabaseServiceKey);

  // 2a. Veri tablolarını sil (CASCADE FK'lar varsa otomatik tetiklenir,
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

  // 2b. Auth kullanıcısını sil
  const { error: deleteError } = await adminClient.auth.admin.deleteUser(userId);
  if (deleteError) {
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

  // 3. Başarılı — audit log için console (Supabase logs).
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
    }),
    {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    },
  );
});
