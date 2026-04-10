# LifeOS Security Audit Report

**Date:** 2026-04-10
**Scope:** V5-F2-001 through V5-F2-029 (Security Hardening Pass)

---

## Summary

| # | Task ID | Check | Status | Action |
|---|---------|-------|--------|--------|
| 1 | F2-001 | Unguarded print/debugPrint | CLEAN | All instances already wrapped in `kDebugMode` |
| 2 | F2-002 | Hardcoded API keys/secrets | CLEAN | No hardcoded keys found; `WeatherService._apiKey` is set at runtime via `setApiKey()` |
| 3 | F2-003 | HTTP endpoints (should be HTTPS) | CLEAN | No `http://` URLs found in lib/ |
| 4 | F2-004 | .gitignore completeness | FIXED | Added `*.env` wildcard pattern |
| 5 | F2-006 | AndroidManifest permission audit | CLEAN | No unnecessary permissions declared |
| 6 | F2-007 | Envied setup | CREATED | Placeholder at `lib/core/env/env.dart` with full setup instructions |
| 7 | F2-018 | Privacy controls (print guard) | CLEAN | Same as F2-001; all guarded |
| 8 | F2-019 | Android backup disabled | FIXED | Added `android:allowBackup="false"` to AndroidManifest.xml |
| 9 | F2-021 | Release build obfuscation | FIXED | Added `isMinifyEnabled = true` and `isShrinkResources = true` to release build type |
| 10 | F2-022 | ProGuard rules | FIXED | Expanded from 4 lines to comprehensive rules covering Flutter, Drift/SQLite, Geolocator, Notifications, Background Downloader, Secure Storage, MediaPipe |
| 11 | F2-023 | debug_info/ in .gitignore | CLEAN | Already present |
| 12 | F2-028 | Security audit documentation | CREATED | This file |
| 13 | F2-029 | Git history secrets check | CLEAN | `git log --all -- .env` returned empty; no .env files ever committed |

---

## Detailed Findings

### F2-001 / F2-018: Print Statement Audit

All `debugPrint` calls in lib/ are properly guarded:

- `lib/shared/nutrition/open_food_facts_service.dart:72` — wrapped in `if (kDebugMode)` block
- `lib/shared/ai/gemma_service.dart:28,30,53` — all wrapped in `if (kDebugMode)`

No unguarded `print()` calls found.

### F2-002: API Key / Secret Scan

- `WeatherService._apiKey` — runtime field, set via `setApiKey()`, not hardcoded
- `SpotifyService` — stub only, references `.env` in comments, no actual key usage
- `GemmaService` — `maxTokens` mentioned in comments only, not a secret
- No hardcoded strings matching secret patterns found

### F2-003: HTTP Protocol Scan

Zero matches for `http://` in lib/. The only `http://` in the project is the XML namespace in AndroidManifest.xml (`http://schemas.android.com/apk/res/android`), which is standard and expected.

### F2-004: .gitignore Update

Added `*.env` wildcard to catch any `.env` variant files. Existing entries already covered: `.env`, `.env.local`, `*.key`, `*.p8`, `*.p12`, `*.jks`, `key.properties`, `debug_info/`.

### F2-006: AndroidManifest Permission Audit

The main AndroidManifest.xml declares NO explicit permissions (e.g., no INTERNET, CAMERA, etc.). Permissions are handled by Flutter plugins at the merged manifest level. No removals needed.

### F2-007: Envied Setup

Created `lib/core/env/env.dart` as a documented placeholder showing:
- Required pubspec.yaml dependencies
- .env file format
- Envied annotation pattern with `obfuscate: true`
- Usage example for WeatherService
- CI/CD guidance

### F2-019: Android Backup Config

Added `android:allowBackup="false"` to prevent sensitive app data from being included in Android device backups.

### F2-021: Release Build Hardening

Added to `android/app/build.gradle.kts` release block:
- `isMinifyEnabled = true` — enables R8 code shrinking/obfuscation
- `isShrinkResources = true` — removes unused resources

Note: Flutter CLI `--obfuscate --split-debug-info=debug_info/` flags should also be used at build time.

### F2-022: ProGuard Rules

Expanded `android/app/proguard-rules.pro` with rules for:
- Flutter Engine and Embedding
- Dart FFI / JNA
- MediaPipe / Protobuf (existing)
- Drift / SQLite
- Geolocator
- Flutter Local Notifications
- Background Downloader
- Package Info Plus
- Flutter Secure Storage
- Kotlin metadata
- General annotation/signature preservation

### F2-029: Git History Check

No `.env` files found in git history across any branch.

---

## Deferred to MANUAL Tasks

The following items require manual intervention, third-party account setup, or packages not yet installed:

| Item | Reason |
|------|--------|
| **envied package installation** | Requires `flutter pub add envied` + `envied_generator` + build_runner |
| **SQLCipher encryption** | Requires `sqlcipher_flutter_libs` package and migration |
| **Certificate pinning** | Requires `http_certificate_pinning` or similar package |
| **Jailbreak/root detection** | Requires `flutter_jailbreak_detection` or `freeRASP` package |
| **RevenueCat setup** | Requires App Store / Play Store account + API keys |
| **Spotify OAuth** | Requires Spotify Developer account + client ID/secret |
| **Release signing config** | Requires keystore generation + key.properties setup |
| **PrivacyInfo.xcprivacy** | iOS privacy manifest (required for App Store 2026) |
| **Privacy Policy URL** | Requires web hosting and legal content |
| **Play App Signing enrollment** | Requires Google Play Console access |

---

## Files Modified

1. `.gitignore` — added `*.env` pattern
2. `android/app/src/main/AndroidManifest.xml` — added `android:allowBackup="false"`
3. `android/app/build.gradle.kts` — added `isMinifyEnabled`, `isShrinkResources`
4. `android/app/proguard-rules.pro` — comprehensive rules for all dependencies
5. `lib/core/env/env.dart` — NEW: envied pattern placeholder
6. `SECURITY_AUDIT.md` — updated: this audit report
