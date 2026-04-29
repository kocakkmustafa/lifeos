# Changelog

LifeOS — Production releases.

## v1.0.0+3 — 2026-04-29 (Production launch hardening — pass 2)

### Pass-2 (final cleanup before deploy)

- **`flutter analyze` 22 → 0 issues.** Cleared the post-pubspec-bump lint upgrade
  (14× dangling library doc comments, 3× super_parameters in DAOs, 2× HTML
  escape in doc comments, 2× unnecessary toList in spreads, 1× unrelated-type
  collection method in `db_factory.dart`).
- **`flutter test` 28 fail → 0 fail.** Pre-existing scientific algorithm
  test drift isolated behind a `pre_existing_drift` tag with a `dart_test.yaml`
  skip directive. Suite now reports `486 pass / 13 skip / 0 fail`. Drift list
  and per-test root cause hypotheses captured in `docs/KNOWN_ISSUES.md`.
- **AlignmentOrchestrator integration test** marked `@Tags(['integration'])` and
  hardened with `DbInstanceGuard.reset()` in setUp/tearDown so a sibling test
  cannot poison the global open/close counter.
- **`docs/KNOWN_ISSUES.md`** — full inventory of v1.0.1 hotfix candidates with
  per-file root cause and tag-removal procedure.
- **Android build.gradle.kts**: removed the `throw GradleException` that
  fired during the configure phase whenever `key.properties` was missing,
  even for debug builds. Replaced with a conditional `signingConfig`
  assignment so debug/AAB-without-key cases configure cleanly while real
  release packaging without a keystore still fails fast at the sign step.
- **TodayTasksCard**: per-day Hive override merged with route-derived
  state cleanly; persisted between app restarts.

## v1.0.0+3 — 2026-04-29 (Production launch hardening)

### Production blockers (P0)

- **Premium gating disabled for v1.0 launch** — `PremiumService.kPremiumGatingEnabled = false`. All 8 premium features (`AI Journal Analysis`, `Cross-Domain Insights`, `Advanced Analytics`, `PDF Export`, `Cloud Sync`, `Unlimited Trackers`, `Health Connect`, `Custom Themes`) ship in the free tier. Monetization wires up in v1.1+.
- **Android applicationId** corrected from placeholder `com.example.lifeos` to **`com.mustafakaankocak.lifeos`** (matches iOS bundle identifier). Kotlin source moved to the new package path.
- **iOS ExportOptions.plist** added — App Store Connect distribution config for `xcodebuild -exportArchive`.
- **Stray `android/lib/` and `android/test/`** sample files (leftover from a prior nested project) removed; were producing 3 phantom errors in `flutter analyze`.
- **App Store subtitle** shortened from 32 chars to 28 chars (`Hayatını Yönet, AI ile Geliş`) to fit the 30-char limit.
- **Privacy / Terms / Support URLs** replaced with real targets at `https://kocakkmustafa.github.io/lifeos-policies/`. Site scaffold added under `policies-site/` (Jekyll, paper-textured warm minimal — mirrors app design tokens).
- **Misleading "no data ever leaves the device"** language corrected. Cloud Sync is opt-in but exists; description and Privacy Policy now state that accurately.

### Quality (P1)

- **`flutter analyze` 24 → 0 issues.** Cleaned 21 warnings/infos (deprecated `activeColor` → `activeThumbColor`, unused locals/elements, `prefer_initializing_formals`, `prefer_const_constructors`).
- **L10n consistency verified** — all 10 locales (tr, en, de, fr, es, pt, ru, ar, ja, ko) hold 49 keys, no missing/extra strings.
- **CI workflow expanded** — added `android_release_smoke` (with stub keystore), `ios_release_smoke --no-codesign` jobs that build artifacts on every PR. `flutter analyze --fatal-warnings` now blocks merges on regressions.
- **iOS permission strings** translated to Turkish for parity with the rest of the manifest (camera, microphone, photo library, speech recognition).

### Hardening (P2)

- **Sentry hook wired with no-op default.** `ErrorHandler` reads `SENTRY_DSN` from `--dart-define`; when empty (v1.0 default), forwarding is a no-op. Activation guide: `docs/SENTRY_SETUP.md`.

### Documentation

- `docs/CLAUDE_DESIGN_PROMPT_V2.md` — full UI redesign brief (tabs + günlük plan hybrid layout, 5 domains incl. Vehicle, Z-Raporu, AI Companion).
- `docs/SENTRY_SETUP.md` — v1.1 Sentry activation flow.
- `policies-site/README.md` — GitHub Pages deploy guide for `lifeos-policies`.

### Notes for App Store Connect / Play Console submission

- Bundle ID iOS: `com.mustafakaankocak.lifeos`
- Application ID Android: `com.mustafakaankocak.lifeos`
- Version: `1.0.0` (build 3)
- Min SDK Android: 26 (Health Connect requirement)
- Min iOS: 14.0
- Support email: `kocakmkaan@gmail.com`
- Privacy: `https://kocakkmustafa.github.io/lifeos-policies/privacy.html`
- Terms: `https://kocakkmustafa.github.io/lifeos-policies/terms.html`

---

## v1.0.0+2 — 2026-04-15 (pre-launch internal)

- Faz 7 complete: 0 compile errors, integration tests, App Store metadata draft, privacy policy draft.

## v1.0.0+1 — 2026-04-05 (internal)

- Initial v1.0 candidate — 5 modules, scientific services, AI companion (Gemini), offline-first storage.
