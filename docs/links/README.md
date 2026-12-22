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

`<PLAY_APP_SIGNING_SHA256>` in `assetlinks.json` is replaced on the site with
the SHA-256 fingerprint of the **app signing key** (Play Console, App
integrity), written as `AA:BB:…`. The upload key is not the right one: Play
signs the package again.

`test/platform/auth_link_site_files_test.dart` compares team, bundle, package
and path in these files with the Xcode project, the Gradle file and
`lib/core/auth/auth_link.dart`. When one of them changes, change the site too.
