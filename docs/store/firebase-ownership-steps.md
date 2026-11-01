# Firebase Hosting ownership verification — steps, 22 October 2026

For lifeos-21. The app binary does not use Firebase; only the marketing and
support site uses Firebase Hosting. Verify ownership before any deploy. These
steps are read-only until the final, separately approved deploy.

## What the repository knows

| Item | Value | Evidence |
|---|---|---|
| Hosting site ID | `lifeos-production-363a5` | `ventures/lifeos/site/firebase.json` (`hosting.site`) |
| Firebase project ID | **UNKNOWN**: no `.firebaserc` in `ventures/lifeos/site` | — |
| Pages | `/`, `/destek`, `404.html`, `robots.txt`, `sitemap.xml` | `ventures/lifeos/site/` |
| Local verifier | `node ventures/lifeos/site/verify-site.mjs` | site repo |
| Earlier readback | console: "project missing or no permission"; `lifeos.app` serves another shell; default host root and `/destek` 404 | REMAINING-TASKS lifeos-21 |
| Store URLs in the 1.6.1 draft | `yulalab.com/projects/lifeos`, `yulalab.com/support`, `yulalab.com/privacy/lifeos`, `yulalab.com/delete-account/lifeos` | `tool/store_claims.json` `_draftVersionUrlReadback` |

## Owner verification steps (read only)

1. Sign in to the Google account that should own LifeOS at
   <https://console.firebase.google.com> and list the projects. Record the
   project whose Hosting tab lists site `lifeos-production-363a5`.
   - Missing → the site belongs to another account, or was deleted. Stop and
     decide: recover access, or create a new site under the company account and
     change the site ID in `firebase.json`.
2. In that project, go to *Project settings → Users and permissions*. Confirm
   the company account is **Owner**. Record the project ID (a public value).
3. *Hosting → Domains*: record whether `lifeos.app` is connected to this site
   and its status (connected or pending). If `lifeos.app` points elsewhere,
   record the DNS owner and registrar. DNS changes are out of scope until
   approved.
4. CLI cross-check (read only), from the logged-in owner machine:
   `firebase projects:list` and `firebase hosting:sites:list --project <projectId>`.
5. Decide the canonical support/privacy URLs. Since the 1.6.1 draft, the store
   URLs point to `yulalab.com`. If `lifeos.app` is kept, it must serve `/` and
   `/destek` with HTTP 200 and a canonical link that matches the store URLs.

## Deploy (only after explicit approval)

1. Add `.firebaserc` with `{"projects":{"default":"<projectId>"}}` to the site
   repo.
2. Run `node verify-site.mjs` and require a local PASS.
3. Run `firebase deploy --only hosting:lifeos-production-363a5 --project <projectId>`.
4. Read back: `curl -sI https://<site>.web.app/` and `/destek` return 200; the
   canonical URLs match; the security headers from `firebase.json` are present.
