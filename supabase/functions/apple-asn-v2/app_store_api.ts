// LIFE-182: App Store Server API client (subscription status by transaction).
//
// The network call is a dependency (`fetchFn`) so tests run without a network.
// The ES256 API key is read by the CALLER from an environment variable and
// passed in; this file never logs or stores it. Responses are returned as-is:
// the signed JWS inside them is verified by verify.ts, not trusted here.
import * as jose from "https://deno.land/x/jose@v5.9.6/index.ts";
import { storeTimeout } from "../_shared/store_http.ts";

export type AppleApiEnvironment = "Sandbox" | "Production";

export interface AppleApiCredentials {
  keyId: string;
  issuerId: string;
  /** PKCS#8 PEM text of the App Store Connect API key. */
  privateKeyPem: string;
  bundleId: string;
}

export interface AppleLastTransaction {
  originalTransactionId?: string;
  /** 1 active, 2 expired, 3 billing retry, 4 grace period, 5 revoked. */
  status?: number;
  signedTransactionInfo?: string;
  signedRenewalInfo?: string;
}

export interface AppleStatusResult {
  environment: AppleApiEnvironment;
  lastTransactions: AppleLastTransaction[];
}

export class AppleApiNotFound extends Error {
  constructor() {
    super("apple_transaction_not_found");
  }
}

const HOSTS: Record<AppleApiEnvironment, string> = {
  Production: "https://api.storekit.itunes.apple.com",
  Sandbox: "https://api.storekit-sandbox.itunes.apple.com",
};

export async function signApiToken(
  creds: AppleApiCredentials,
  nowSeconds = Math.floor(Date.now() / 1000),
): Promise<string> {
  const key = await jose.importPKCS8(creds.privateKeyPem, "ES256");
  return await new jose.SignJWT({ bid: creds.bundleId })
    .setProtectedHeader({ alg: "ES256", kid: creds.keyId, typ: "JWT" })
    .setIssuer(creds.issuerId)
    .setIssuedAt(nowSeconds)
    .setExpirationTime(nowSeconds + 300)
    .setAudience("appstoreconnect-v1")
    .sign(key);
}

/**
 * GET /inApps/v1/subscriptions/{transactionId}. The environment of a
 * transaction is not known up front: Production is asked first and a 404 falls
 * through to Sandbox, but only for environments the deployment allows.
 * Throws AppleApiNotFound when no allowed environment knows the transaction.
 */
export async function fetchAppleSubscriptionStatus(
  transactionId: string,
  creds: AppleApiCredentials,
  allowed: AppleApiEnvironment[],
  fetchFn: typeof fetch = fetch,
): Promise<AppleStatusResult> {
  const token = await signApiToken(creds);
  for (const environment of ["Production", "Sandbox"] as const) {
    if (!allowed.includes(environment)) continue;
    const res = await fetchFn(
      `${HOSTS[environment]}/inApps/v1/subscriptions/${
        encodeURIComponent(transactionId)
      }`,
      {
        headers: { authorization: `Bearer ${token}` },
        signal: storeTimeout(),
      },
    );
    if (res.status === 404) {
      await res.body?.cancel();
      continue;
    }
    if (!res.ok) {
      await res.body?.cancel();
      throw new Error(`apple_api_failed: ${res.status}`);
    }
    const body = await res.json() as {
      data?: Array<{ lastTransactions?: AppleLastTransaction[] }>;
    };
    const lastTransactions = (body.data ?? []).flatMap((g) =>
      g.lastTransactions ?? []
    );
    return { environment, lastTransactions };
  }
  throw new AppleApiNotFound();
}

/**
 * GET /inApps/v1/transactions/{transactionId} (Get Transaction Info) in a KNOWN
 * environment. Used when the transaction the user names is an older renewal:
 * the signed answer carries its originalTransactionId. Returns the signed JWS
 * (verified by the caller). 404 is AppleApiNotFound.
 */
export async function fetchAppleTransactionInfo(
  transactionId: string,
  environment: AppleApiEnvironment,
  creds: AppleApiCredentials,
  fetchFn: typeof fetch = fetch,
): Promise<string> {
  const token = await signApiToken(creds);
  const res = await fetchFn(
    `${HOSTS[environment]}/inApps/v1/transactions/${
      encodeURIComponent(transactionId)
    }`,
    {
      headers: { authorization: `Bearer ${token}` },
      signal: storeTimeout(),
    },
  );
  if (res.status === 404) {
    await res.body?.cancel();
    throw new AppleApiNotFound();
  }
  if (!res.ok) {
    await res.body?.cancel();
    throw new Error(`apple_api_failed: ${res.status}`);
  }
  const body = await res.json() as { signedTransactionInfo?: string };
  if (!body.signedTransactionInfo) throw new Error("apple_api_bad_response");
  return body.signedTransactionInfo;
}
