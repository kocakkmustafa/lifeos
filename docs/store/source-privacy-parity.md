# Privacy copy and source map — 17 October 2026, corrected 22 December 2026

This is a local source reconciliation, not accepted store answers, a published
policy, a legal conclusion or a final signed-binary privacy receipt. The final
privacy gate remains OPEN. The April policy and June form table are explicitly
historical; their blanket statements are not current release inputs.

Draft store claims checked against source: [claims-draft-2.0.md](claims-draft-2.0.md).

| Active surface / fact | Source to verify | Boundary for release |
| --- | --- | --- |
| About your data and settings subtitle: optional sync, online AI, external data and diagnostics can involve service providers | `lib/features/privacy/privacy_data_screen.dart`; `lib/features/settings/settings_screen.dart`; EN/TR `privacyYourDataBody3`, `settingsRowPrivacySub` | No universal no-sharing statement. Each connection/approval has its own scope. |
| Crash reporting starts off and needs the switch **and** the separate crash report consent, which needs an account; user/email fields are stripped, technical error context can remain | `lib/core/privacy/crash_reporting_gate.dart`; `lib/core/services/crash_reporting_runtime.dart`; `lib/core/services/diagnostics_settings_provider.dart`; `lib/core/services/sentry_privacy_gate.dart`; `HiveService.readCrashReportingEnabled`; `test/core/privacy/sentry_network_gate_test.dart` | `privacyCrashReportsBody` and toggle must not promise anonymity, zero personal data or an opt-out default. Verbosity is a separate local setting. |
| Cloud sync sends nothing in this version: it needs a build switch, and the readable upload path is closed in code (`_PlainPathClosed`). If it opens, it covers supported trackers/entries, not all areas | `lib/core/services/sync_service.dart` (`isEnabled`, pull/push and deletion conflict paths); `lib/core/services/scope_service.dart`; EN/TR `privacySyncBody1/2` | No loss-free merge or full-backup promise. Real account/tenant/network acceptance is still required. |
| Storage protection depends on platform/store, and current storage status is shown to the user | `lib/core/security/hive_encryption_service.dart`; `lib/core/database/db_factory.dart`; `lib/features/brain/presentation/brain_settings_screen.dart`; EN/TR `legalPrivacyS2P1` | A debug fallback, mock cipher or simulator success does not prove release Keychain/Keystore or every store's encryption. |
| Supabase handles auth; selected sync content, device UUID and timestamps only if sync opens | `lib/core/services/sync_service.dart`; `lib/core/services/supabase_dtos.dart`; EN/TR `legalPrivacyS2P2`, `legalPrivacyS3P1` | Live metadata access is denied. Region is unverified, so active copy does not claim EU residency. Confirm actual deployed region before public-policy/form acceptance. |
| Backup UI exposes the supported format's scope and saved file location | `lib/features/backup_restore/backup_restore_screen.dart`; `lib/features/backup_restore/presentation/backup_restore_provider.dart`; EN/TR `privacyBackupBody1/2` | No always-available, all-data, permanently private or all-files-under-app-control promise. Exported files are separate from sync and can contain sensitive content. |
| Online AI requires the stored AI consent (with health consent for journal, chat entry and Z-Report), exact-text approval for each request and separate account/session controls; source configuration remains off | `lib/core/config/ai_config.dart`; `lib/app/di/ai_gateway_providers.dart`; `lib/core/services/ai_gateway.dart`; `supabase/functions/ai-gateway/transport.ts`; [AI_GATEWAY.md](../AI_GATEWAY.md) | Without the server key the provider registry stays empty. No production request, server secret, activation or quality acceptance is established. Retired local inference is not an offline-AI promise. |
| Gateway ledger holds identifiers, a SHA-256 digest of the text and policy/usage/charge/timestamp metadata, not raw text or replies; when a settlement fails or the result is uncertain also the provider's request and message ids and a SHA-256 digest of the reply | `supabase/functions/ai-gateway/index.ts`; the AI gateway migrations in `supabase/migrations/` (`*_ai_gateway_*.sql`) | Provider retention/processing, infrastructure logs and account deletion must be reconciled against actual deployment; a quota-ledger statement is not a universal no-retention claim. |
| Deleted entry restore, backup import, IAP Restore and permanent/account deletion differ | `lib/core/services/category_providers.dart`; `lib/features/trackers/deleted_tracker_entries_screen.dart`; backup and paywall paths; EN/TR `legalPrivacyS5P4` | Restore implementation/acceptance at cb607c4 stays closed. A restored local row does not prove remote account deletion or purchase entitlement. |

The 17 October reconciliation updates 13 keys in each locale plus generated Dart:
`settingsRowPrivacySub`, `privacyYourDataBody3`, `privacySyncBody1/2`,
`privacyBackupBody1/2`, `privacyLogsBody2`, `privacyCrashReportsBody/Toggle`,
`legalPrivacyS2P1/2`, `legalPrivacyS3P1/2`. Existing parity tests cover the active
surface against reintroducing blanket anonymity, cipher, no-sharing, residency or
loss-free claims. Existing Sentry and repository logging tests supply synthetic
behavior evidence; they do not establish real service traffic or physical devices.

Before accepting final privacy parity, bind the clean source/tree and enabled
configuration to both exact unsigned artifacts and their scan inventory. Review
actual region/provider processing, optional sync/diagnostics, OS speech/media/health
permissions, retention/deletion, secure store behavior and public privacy/support/
terms/deletion content. Resolve historical provider evidence and independent R2
through the existing gate; do not manufacture accepted receipts. Store forms and
public-policy publication need the account holder's final decision.
