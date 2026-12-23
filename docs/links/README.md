# Site files for app links

The two files here are the app's side of the agreement with
`https://links.yulalab.com`. They are published from the site's own repository,
not from this one.

| File | Address on the site |
|---|---|
| `apple-app-site-association` | `/.well-known/apple-app-site-association` (no file extension) |
| `assetlinks.json` | `/.well-known/assetlinks.json` |

Both have to answer with status 200, without a redirect, as
`Content-Type: application/json`.

The fingerprint in `assetlinks.json` is the SHA-256 of the **app signing
certificate** (Play Console, App integrity). The upload certificate is not the
right one: Play signs the package again.

The address in the mails is `https://links.yulalab.com/lifeos/auth/confirm`
with `token_hash` and `type=signup` or `type=recovery`, without a slash at the
end; `lang` may follow.

`test/platform/auth_link_site_files_test.dart` compares team, bundle, package
and path in these files with the Xcode project, the Gradle file and
`lib/core/auth/auth_link.dart`. When one of them changes, change the site too.
