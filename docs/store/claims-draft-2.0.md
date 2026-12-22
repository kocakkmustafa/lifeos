# Store claims draft for 2.0 (L2-196)

Draft only. Nothing here has been sent to a store or published on a page. Brand: Yula Lab; product: LifeOS.
Source read: main `a560e866`, 2026-12-22. Store facts: the read-only L2-005 store read of the same day.

States: **works** = a reachable screen on main with a test; **narrow** = works, but only within the stated limit, so the text may not be widened; **flag** = behind a build flag that is off; **do not use yet** = no screen on main or not proven.

The test files in the Evidence column name what covers each row; **they were not run for this draft**. No state below is device proof. No screenshot, signed package, real microphone or store readback was part of this draft. Re-check every row against the release candidate (L2-204, L2-208).

## 1. Claims

Screen paths are under `lib/`, test paths under `test/`.

| # | Draft TR | Draft EN | Real screen (route · file) | Evidence | Limit that must be said | State · roadmap |
|---|---|---|---|---|---|---|
| 1 | Yaz ya da konuş; kaydetmeden önce kartta gör ve onayla. | Type or speak; see it on a card and approve it before it is saved. | `/chat` · `features/chat/chat_page.dart`, `chat_page_view.dart` | `features/chat/chat_local_capture_test.dart`, `chat_capture_guards_test.dart` (voice is a test double) | Understands a limited set in Turkish and English (water, sleep, expense, income, mood and some health and life commands). Other text is kept as a waiting note. Speech is turned into text by the phone's speech service, which may send audio to Apple or Google. Dictation is not sent by itself. | narrow · L2-053, 064, 060 |
| 2 | Yanlışsa kaydetmeden önce düzelt. | If it is wrong, fix it before you save. | `/chat` · `features/chat/chat_page.dart` (`_fix`), `chat_page_view.dart` | `features/chat/chat_local_capture_test.dart`, `chat_capture_guards_test.dart` | "Fix" puts the sentence back in the message box to be edited and sent again. There is no field-by-field editing on the card. | narrow · L2-054 |
| 3 | Az önce sohbetten yazdığın ölçümü onayınla sil. | Delete the measurement you just logged in chat, with your confirmation. | `/chat` · `features/chat/local_edit_intent.dart`, `chat_page.dart` | `features/chat/chat_edit_test.dart` | Only records written in the open chat session. Deletion cannot be undone. A saved expense cannot be edited, and after the chat is closed the transaction screen offers no delete. No general "undo". | narrow · L2-054, 080 |
| 3a | Her kaydı sonradan düzelt ve geri al. | Correct and undo any record later. | None for chat-written finance records. The quick-add screen has "Undo" but `/quick-add` has no link to it. | None | - | do not use yet · L2-054, 080 |
| 4 | Harcamaya dön; yazdığın cümle tarih ve tutarla yanında. | Go back to an expense; your sentence is there with its date and amount. | `/finance` then Transactions · `features/finance/finance_transactions_screen.dart` (list, detail) | `features/ui05/finans_a_screens_test.dart` (the screens; no test asserts that the chat sentence becomes the note) | Expenses and income only. The date is the day it was entered: words such as "yesterday" or "dün" are not applied by chat for expense, income, water, sleep or mood. (Checked with a temporary probe of `parseLocalChat`: no date is returned.) | narrow · L2-063 |
| 4a | Takip kayıtlarını not, değer ya da kategoriyle ara. | Search your tracker entries by note, value or category. | `/search` · `features/search/search_screen.dart` | `features/search/search_keyboard_layout_test.dart`, `features/ui05/varlik_a_lifecenter_search_test.dart` (layout and entry, not result correctness) | Searches custom tracker entries only, not finance, water, sleep or memory notes. | narrow · L2-093 |
| 4b | "Dün ne yaptım?" diye sor, kaynaklı yanıt al. | Ask "what did I do yesterday?" and get an answer with sources. | Nehir only · `features/nehir/nehir_anlat_sor.dart` (screen file not opened: not verified) | Not run for this draft | - | flag `ENABLE_NEHIR` · L2-095 |
| 5 | Sağlık, finans, varlıklar, eğitim ve iş, yaşam: beş alan tek yerde. | Health, finance, assets, education and work, life: five areas in one place. | `/home` · `features/home/home_screen.dart` | `features/home/home_screen_discover_test.dart` | Depth differs by area. An area with no data shows no number. | works · L2-086 |
| 6 | Hafıza notlarını gör, ekle ve sil. | See, add and delete your memory notes. | `/settings/ai-memory` · `features/settings/memory_facts_screen.dart` | `features/settings/memory_facts_screen_test.dart`, `core/services/memory_facts_service_test.dart` | Deleting a note does not delete the record it came from. Do not promise that a forgotten fact is never derived again. | narrow · L2-096 |
| 7 | Verilerini okunabilir dosyalar olarak tek ZIP'te al. | Take your data as readable files in one ZIP. | `/settings/export-all` via `/settings/your-data` · `features/export/presentation/full_export_screen.dart` (screen file not opened, its texts and entry points read: not verified) | `features/export/full_export_screen_test.dart`, `features/settings/your_data_screen_test.dart` | The files are not encrypted and cannot be restored into the app. The separate CSV/JSON export in Settings opens the paywall for free users. | works · L2-049 |
| 8 | Takip kayıtların, planların ve günlüğün için yerel yedek al. | Make a local backup of your trackers, plans and journal. | `/settings/backup` · `features/backup_restore/backup_restore_screen.dart` | `features/backup_restore/backup_export_truth_test.dart` | Partial: finance, health and memory data are not in it. The file is not encrypted. "Replace" overwrites local data. | narrow · L2-050 |
| 9 | Telefon değiştirirken verilerini şifreli dosyayla taşı. | Move your data to a new phone with an encrypted file. | `/settings/transfer` · `features/transfer/presentation/transfer_export_screen.dart`; restore `/onboarding/transfer` (screen files not opened: not verified) | `core/transfer/transfer_export_service_test.dart`, `transfer_restore_service_test.dart` | You need the transfer code. It is a move, not sync or an automatic backup. Two-phone acceptance is not done. | narrow · L2-050, 150 |
| 10 | Hesap açmadan kullan; kayıtların önce telefonunda tutulur. | Use it without an account; your records are kept on your phone first. | First run `/age-gate`, `/onboarding` · `app/router.dart` (no sign-in redirect) | `app/age_gate_router_test.dart`, `features/onboarding/onboarding_v2_screen_test.dart` | Optional features (account, purchases, health data, price data, diagnostics) can involve service providers. | works · L2-177 |
| 10a | Tüm verilerin şifreli. | All your data is encrypted. | None proves "all" | `core/security/encrypted_box_opener_test.dart` covers the opener only | Sensitive stores and the database are encrypted in source; some stores, exports and the partial backup are not. Release-device storage is unproven. | do not use yet · L2-025 |
| 10b | Uçtan uca şifreli bulut eşitleme. | End-to-end encrypted cloud sync. | No switch a user can reach | `core/sync/cloud_sync_release_off_test.dart` proves it is off | The current sync path writes unencrypted tables; the encrypted path is closed. | flag `ENABLE_CLOUD_SYNC` · L2-131, 132, 192 |
| 11 | Yapay zekâ analizi, açık onayınla. | AI analysis, with your explicit consent. | Consent centre `/settings/privacy/consent` · `features/privacy/consent/consent_center_screen.dart` (screen file not opened: not verified) | `core/cloud_ai_killswitch_test.dart`, `core/ai_gateway_consent_egress_test.dart`, `features/privacy/consent/consent_center_test.dart` | Do not mention AI in the listing while the gateway is off. When on: only the text approved for that request goes to the provider. | flag `ENABLE_AI_GATEWAY` · L2-177, 189 |
| 12 | Ücretsiz kullan; Premium sınırsız özel ölçüm, aylık özet ve gelişmiş analiz ekler. | Use it free; Premium adds unlimited custom measurements, the monthly summary and advanced analytics. | `/paywall` · `features/paywall/paywall_screen.dart`, `premium_feature_gate.dart` | `features/paywall/free_profile_k7_test.dart`, `paywall_screen_test.dart`, `no_hardcoded_price_test.dart` | Free has 5 custom measurements. Premium also gates the Settings CSV/JSON export and the doctor PDF report. Price, period and renewal come from the store; no price is written here (roadmap 8.1 prices are proposals). | works; real purchase unproven · L2-179, 180, 186 |
| 13 | Ücretsiz kalanlar: beş alan, sohbetten kayıt, haftalık özet, tam veri indirme. | What stays free: the five areas, logging by chat, the weekly summary, the full data download. | `/paywall` comparison table; `/settings/your-data` | `features/paywall/free_profile_k7_test.dart`, `features/settings/your_data_screen_test.dart` | Do not write "every export is free" (see row 7). | works · L2-180 |
| 14 | LifeOS tıbbi cihaz değildir; teşhis koymaz, tedavi ya da doz önermez. | LifeOS is not a medical device; it does not diagnose or advise treatment or dosage. | `/onboarding` · `features/onboarding/onboarding_v2_screen.dart`; `/home` footer | `features/onboarding/onboarding_v2_screen_test.dart` (onboarding line only; the footer on `/home` has no test named here) | Keep in the first paragraph for health listings (`play-listing-medical-disclaimer.md`). Expert sign-off of health and crisis wording is open. | works as a limit · L2-103, 178 |
| 15 | Siri, saat uygulaması, doğruluk oranı. | Siri, watch app, accuracy numbers. | None | None | - | do not use yet · L2-164, 165, 090 |

## 2. First three screenshots: speak, correct, return

One example, synthetic data, the same amount in all three. Screenshots are not taken here.

| # | Screen | What it shows | Caption TR / EN | Condition |
|---|---|---|---|---|
| 1 | Chat `/chat` | Dictated "markete 450 TL harcadım" and the card with Approve and Fix | "Anlat, kartta gör." / "Say it, see it." | Capture from a real dictation in the candidate build. Use a TRY profile. |
| 2 | Chat `/chat` | After "Fix": the sentence edited to 540 TL, sent again, the new card | "Yanlışsa düzelt, sonra onayla." / "Fix it, then approve." | The first card must be left unapproved, so only one record exists. |
| 3 | Finance, transaction detail | 540, the sentence as the note, the date | "Sonra dön: cümlen yanında." / "Come back: your words are there." | For a past date, record on one day and capture on a later day. Do not use "dün" or "yesterday" in the example (row 4). |

## 3. The 18+ declaration (separate from the claims)

| Point | Today |
|---|---|
| App gate (LIFE-036) | On main: `/age-gate`, `features/onboarding/age_gate_screen.dart`, router redirect in `app/router.dart`. Asks birth year and month, stores only the outcome. Under 18: the app stays locked and only the full export is open. Tests: `features/onboarding/age_gate_screen_test.dart`, `app/age_gate_router_test.dart`. It is a self-declaration, not identity verification. |
| App Store age rating | 12+ (Brazil 12), read on 2026-12-22 |
| Google Play content rating and target audience | Not read; only visible in the console |
| Gate in the version now in the stores (1.6.1) | Not verified |

**Open decision (founder):** should the store declarations say 18+ as well?

**Recommendation:** yes, together with the 2.0 submission. Set the Play target audience to 18 and over only, and raise the App Store rating to 18+ with the console's own option (confirm that it is offered; the rating questionnaire answers stay truthful). Add "Yetişkinler için (18+)" / "For adults (18+)" to the description. A 12+ listing for an app that locks under-18 users invites a mismatch at review and disappoints the person who downloads it. Cost: a smaller audience in store filters. The app gate stays either way. Nothing has been changed in either store.

## 4. Before these texts are used

- `metadata-draft-2026-10-22.json` says Premium unlocks "more routines" and "cross-area patterns". On main the paywall shows cross-area patterns as free and the limit is on custom measurements. Use row 12 instead.
- The same draft says "Finance data is never synced or sent to our servers"; keep it only after the release candidate's traffic is checked (L2-204).
