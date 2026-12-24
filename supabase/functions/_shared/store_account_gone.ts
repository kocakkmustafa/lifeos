// L2-181: the answer of public.store_account_gone (migration 20261223180000),
// read the same way by apple-asn-v2 and google-rtdn. Each function makes the
// `.rpc(...)` call in its own code (so the authority scan sees it); this module
// only reads the answer.
//
// Only `true` means the account is gone and only `false` means it lives.
// Everything else throws: an unclear answer binds nothing.
export function readAccountGone(
  caller: string,
  out: { data: unknown; error: { message: string; code?: string } | null },
): boolean {
  if (out.error) {
    if (out.error.code === "PGRST202") {
      console.error(
        `${caller}: account RPC missing (PGRST202): apply migration 20261223180000_store_account_gone first`,
      );
    }
    // The message does not go on: it could name an account.
    throw new Error(`account_lookup_failed: ${out.error.code ?? "no code"}`);
  }
  if (out.data === true) return true;
  if (out.data === false) return false;
  throw new Error("account_lookup_failed: unexpected answer");
}
