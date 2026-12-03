// LIFE-192: headers for server-side calls to the Supabase REST API with the
// service key. Only server environment values are passed in; never request data.
//
// - A legacy `service_role` key is a JWT. PostgREST reads the role from the
//   `Authorization` bearer, so both headers are sent (behaviour unchanged).
// - A new `sb_secret_...` key is NOT a JWT (Supabase docs: "short strings, not
//   JWTs"). It travels in `apikey` only; sent as a bearer it is refused as
//   "Invalid JWT", and the platform's own `verify_jwt` check does not understand
//   it either (docs read 2026-12-03, see LIFE-192 notes).
// Choosing by key shape lets the same code run before and after the key swap.
export function isSecretApiKey(key: string): boolean {
  return key.startsWith("sb_secret_");
}

export function serviceKeyHeaders(serviceKey: string): Record<string, string> {
  return isSecretApiKey(serviceKey)
    ? { apikey: serviceKey }
    : { apikey: serviceKey, Authorization: `Bearer ${serviceKey}` };
}
