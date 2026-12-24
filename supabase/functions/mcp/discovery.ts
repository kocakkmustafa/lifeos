// L2-167: the discovery data a client reads before it asks for access
// (OAuth 2.0 Protected Resource Metadata, RFC 9728, and Authorization Server
// Metadata, RFC 8414). Both are fixed text made from the one target of this
// function; nothing of the request goes into them and nothing is read.
//
// The approval itself happens in the app: the authorization endpoint is an
// address of our link domain that opens the app's approval screen, which
// names client, areas, period, a sample of the output and the end of use.

/** Where the app's approval screen is reached (same host and prefix as the
 * app's verified links; `lib/core/auth/auth_link.dart`). */
export const AUTHORIZATION_ENDPOINT =
  "https://links.yulalab.com/lifeos/auth/mcp/authorize";

/** The areas a client may ask for, one scope each, read only. */
export const SCOPES = [
  "read:health",
  "read:finance",
  "read:relationships",
  "read:education",
  "read:life",
] as const;

export const PROTECTED_RESOURCE_PATH = "/.well-known/oauth-protected-resource";
export const AUTHORIZATION_SERVER_PATH =
  "/.well-known/oauth-authorization-server";

/** The address of this function's resource metadata, for WWW-Authenticate. */
export const resourceMetadataUrl = (resource: string) =>
  resource + PROTECTED_RESOURCE_PATH;

const fixed = (body: unknown) =>
  new Response(JSON.stringify(body), {
    status: 200,
    headers: {
      "Content-Type": "application/json",
      // Public, the same for everybody, changes only with a deployment.
      "Cache-Control": "public, max-age=300",
    },
  });

/** The answer for a discovery path, or null when [req] is no discovery call. */
export function discoveryResponse(
  req: Request,
  resource: string,
): Response | null {
  const path = new URL(req.url).pathname;
  const which = path.endsWith(PROTECTED_RESOURCE_PATH)
    ? "resource"
    : path.endsWith(AUTHORIZATION_SERVER_PATH)
    ? "server"
    : null;
  if (which === null) return null;
  if (req.method !== "GET") return new Response(null, { status: 405 });
  if (which === "resource") {
    return fixed({
      resource,
      authorization_servers: [resource],
      scopes_supported: SCOPES,
      bearer_methods_supported: ["header"],
    });
  }
  return fixed({
    issuer: resource,
    authorization_endpoint: AUTHORIZATION_ENDPOINT,
    token_endpoint: `${resource}/token`,
    response_types_supported: ["code"],
    grant_types_supported: ["authorization_code"],
    code_challenge_methods_supported: ["S256"],
    token_endpoint_auth_methods_supported: ["none"],
    scopes_supported: SCOPES,
  });
}
