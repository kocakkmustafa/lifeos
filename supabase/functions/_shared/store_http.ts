// LIFE-182: one time limit for every outbound call to a store API
// (App Store Server API, Google token endpoint, Play Developer API). A hung
// store must not hold an Edge Function request open until the platform kills
// it: on timeout fetch rejects and the caller takes its normal error branch
// (502 on /verify, a retryable failure on the webhook, which the store redelivers).
export const STORE_API_TIMEOUT_MS = 8000;

export function storeTimeout(): AbortSignal {
  return AbortSignal.timeout(STORE_API_TIMEOUT_MS);
}
