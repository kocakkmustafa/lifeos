# LifeOS — Automation Readiness Report

## 1. Proje Kimliği
- **İsim**: `LifeOS` (klasör: `LifeOS/`) · README başlığı: **LifeOS — A comprehensive personal life operating system**
- **Amaç (1 cümle, README)**: "Track, analyze, and optimize five key life domains — Health, Finance, Education, Life, Vehicle — from a single offline-first mobile app with AI companion guidance."
- **Hedef kullanıcı + pazar**: Quantified-self ilgili 25-45 yaş profesyoneller · **TR öncelikli** (kod ve rakip analizleri Türkçe; TR locale + lifestyle journal Türkçe metinleri), **global ikincil** (10 dil l10n stub'u var ama sadece en/tr doldurulmuş)
- **Para birimi**: UNKNOWN (kodda hardcoded currency symbol görünmüyor; Finance modülü cihaz locale'ine bağımlı `intl.NumberFormat` kullanıyor, abonelik fiyatlaması henüz wire-up değil)
- **Repo**:
  - Local path: `/Users/mustafakaankocak/YULAlabs AI/Projects/Apps/LifeOS`
  - Remote: `git@github.com:kocakkmustafa/lifeos.git` (origin, fetch+push)
  - Default branch: `develop`
  - Visibility: **PRIVATE**
- **Canlı domain**: UNKNOWN (mobil uygulama, yayın öncesi; production URL yok, Play Store/App Store'da henüz değil)

## 2. Dizin Haritası
```
LifeOS/
├── .claude/ (settings.local.json, worktrees/hungry-swartz/)
├── .github/workflows/ (ci.yml, architecture.yml)
├── android/ (app/, gradle/, macos/*, ios/*, windows/*, linux/*, web/*)
├── ios/ (Runner/, Runner.xcodeproj/, Runner.xcworkspace/, RunnerTests/, Flutter/)
├── macos/ (Runner/, Runner.xcodeproj/, Runner.xcworkspace/, Flutter/)
├── linux/ (runner/, flutter/)
├── windows/ (runner/, flutter/)
├── web/ (icons/)
├── assets/ (brand/)
├── design_concepts/ (working tree'de siliniyor — pivot)
├── docs/
│   ├── BATCH1_VERIFICATION.md, BATCH2_DOMAIN_VIOLATIONS.md, BATCH2_REFACTOR_MAP.md
│   ├── DOMAIN_PURIFICATION_REPORT.md, STORE_RELEASE_CHECKLIST.md
│   ├── CLAUDE_DESIGN_PROMPT.md (untracked — UI rebuild brief)
│   ├── VISION_V4_AI_COMPANION.md
│   ├── competitive-analysis-{education,finance,life}-module.md
│   ├── competitive_analysis_health_module.md, competitor_analysis_bevel.md
│   ├── ui_ux_competitive_research.md
│   ├── app_store_metadata.md, google_play_metadata.md
│   ├── privacy_policy.md, terms_of_service.md
│   └── supabase_schema.sql
├── integration_test/ (helpers/)
├── lib/
│   ├── app/ (di/, drawer/, routes/, shell/, router.dart)
│   ├── config/
│   ├── core/ (analytics/, database/, di/, diagnostics/, domain/, entitlement/, errors/, error/, export/, gamification/, health/, integrations/, integrity/, migration/, migrations/, models/, providers/, security/, services/, storage/, sync/, testing/, utils/, validation/, widgets/)
│   ├── data/ (repositories/, database/ tables)
│   ├── domain/ (entities, repositories, compute)
│   ├── features/ (~35 modül: today, home, health, finance, education, life, vehicle, ai_companion, z_raporu, journal, memory, onboarding, settings, backup_restore, calendar, auth, privacy, trackers, routines, analytics, ...)
│   ├── l10n/ (10 dil .arb + generated)
│   └── shared/ widgets
├── scripts/
├── supabase/migrations/ (20260131_mvp_trackers_rls.sql, 20260212_secure_rls.sql)
├── test/ (core/, domain/, features/, app/, helpers/) — 55 .dart test
├── tool/ (architecture_check.sh)
├── analysis_options.yaml
├── l10n.yaml
├── pubspec.yaml (v1.0.0+2)
├── pubspec.lock
├── README.md
└── .env.example, .gitignore, .metadata
```
(tree cmd yok, find-bazlı; 80 satır sınırı içinde)

## 3. Stack Tespiti

| Dosya | Var/Yok |
|---|---|
| `package.json` | no |
| `pubspec.yaml` | **YES** |
| `requirements.txt` | no |
| `Cargo.toml` | no |
| `go.mod` | no |
| `Gemfile` | no |
| `composer.json` | no |
| `next.config.*` | no |
| `astro.config.*` | no |
| `nuxt.config.*` | no |
| `vite.config.*` | no |
| `svelte.config.*` | no |
| `wasp.toml` / `main.wasp` | no |
| `Dockerfile` | no |
| `docker-compose.yml` | no |
| `prisma/schema.prisma` | no |
| `drizzle.config.*` | no |
| `android/` | **YES** |
| `ios/` | **YES** |

**Stack**: Flutter (Dart) + native iOS/Android/macOS/Linux/Windows/Web hedefleri. Saf Flutter, Node/Python yok.

**pubspec.yaml — ana 15 paket:**
| # | Paket | Versiyon | Rol |
|---|---|---|---|
| 1 | `flutter_riverpod` | ^2.5.1 | State management |
| 2 | `go_router` | ^17.0.1 | Navigation |
| 3 | `drift` | ^2.21.0 | SQL ORM |
| 4 | `sqlcipher_flutter_libs` | ^0.6.0+1 | Encrypted SQLite |
| 5 | `hive` + `hive_flutter` | ^2.2.3 / ^1.1.0 | Local KV cache |
| 6 | `supabase_flutter` | ^2.12.0 | Cloud sync + auth |
| 7 | `flutter_secure_storage` | ^10.0.0 | Keychain |
| 8 | `health` | ^13.3.1 | HealthKit/Health Connect |
| 9 | `speech_to_text` | ^7.3.0 | Voice input (Z-Raporu) |
| 10 | `permission_handler` | ^12.0.1 | Runtime perms |
| 11 | `fl_chart` | ^1.1.1 | Grafikler |
| 12 | `table_calendar` | ^3.2.0 | Takvim UI |
| 13 | `connectivity_plus` | ^7.0.0 | Network state |
| 14 | `http` | ^1.2.0 | Gemini REST calls |
| 15 | `google_fonts` | ^6.2.1 | Font loading |

**Dev dependencies (kritik):** `build_runner`, `freezed ^2.3.2`, `json_serializable ^6.6.1`, `hive_generator ^2.0.0`, `drift_dev ^2.21.2`, `flutter_lints ^5.0.0`, `flutter_launcher_icons ^0.14.4`.

## 4. Backend / Veri Katmanı

**Storage / Backend:**
- **Supabase**: **var** — `supabase_flutter ^2.12.0`, `lib/core/services/supabase_service.dart`, `supabase/migrations/` 2 sql dosyası (RLS odaklı)
- **Drift (SQLite + SQLCipher)**: **var** — offline-first yerel DB, `lib/core/database/app_database.dart`
- **Hive (AES-256)**: **var** — encrypted KV, offline source-of-truth
- Firebase / Prisma / Drizzle / Mongo / PlanetScale / PocketBase: **yok**

**REST / GraphQL / tRPC endpoints:**
Backend tek yönlü: Supabase PostgREST + Realtime WebSocket. Custom backend yok. `supabase_service.dart:0` iç REST call'u (grep sonucu 0), tüm çağrılar `supabase_flutter` SDK üzerinden.

**App routes** (lib/app/router.dart'tan ilk 10 — REST değil, in-app GoRouter):
| # | Path |
|---|---|
| 1 | `/` |
| 2 | `/auth` |
| 3 | `/onboarding` |
| 4 | `/onboarding/education` |
| 5 | `/onboarding/finance` |
| 6 | `/onboarding/life` |
| 7 | `/onboarding/health` |
| 8 | `/home` |
| 9 | `/today` |
| 10 | `/journal` |

**3rd party API keyword taraması** (lib içinde):
| Anahtar | Sonuç |
|---|---|
| `openai` | 0 |
| `anthropic` | 0 |
| `gemini` | **10 dosya** (gerçek entegrasyon) |
| `stripe` | 0 |
| `polar` | 1 (false positive: "bipolar" ve benzeri metin) |
| `lemonsqueezy` | 0 |
| `sendgrid` | 0 |
| `mailgun` | 0 |
| `twilio` | 0 |
| `telegram` | 1 (false positive: bloodwork açıklama metni) |
| `sentry` | 8 (hepsi yorum: `error_handler.dart:12` "log to Sentry or Firebase Crashlytics" — entegrasyon **YOK**) |
| `posthog` | 0 |
| `plausible` | 0 |
| `google.*ads` / `facebook.*pixel` | 0 |

**Sonuç**: Tek aktif 3rd party: **Gemini**. Ödeme, analytics, error tracking, email/SMS — hepsi entegre edilmemiş.

## 5. CI/CD ve Deploy

**`.github/workflows/` içindekiler:**
| Workflow | Trigger |
|---|---|
| `ci.yml` (CI) | `push` + `pull_request` (main, develop) |
| `architecture.yml` (Architecture Gate) | `push` + `pull_request` (develop, main) |

Schedule (`on: schedule:`), workflow_dispatch: **YOK** (manuel tetikleme yok).

**Deploy config dosyaları**: `vercel.json`, `netlify.toml`, `fly.toml`, `railway.json`, `app.json`, `render.yaml` — **hiçbiri yok**.

**Deploy hedefi tahmin**:
- **Google Play Store** + **Apple App Store** (mobil app). `docs/google_play_metadata.md`, `docs/app_store_metadata.md`, `docs/STORE_RELEASE_CHECKLIST.md` mevcut.
- macOS build CI'da var ama Mac App Store submission'ı için ayrıca provisioning yok.
- Supabase backend: dashboard-managed, CLI `config.toml` yok.

**Build ve test komutları (pubspec'e dayalı, scripts yok):**
```bash
flutter pub get
dart run build_runner build          # Freezed/Hive/Drift codegen
flutter analyze
flutter test
flutter test integration_test/ --dart-define=E2E=true
flutter build apk
flutter build appbundle
flutter build ios
flutter build macos --release
```

**CI son durumu**: develop branch'te son 3 `CI` run **failure**, `Architecture Gate` **success**. Yerel develop'ta 7 unpushed commit + 32 modifiye + 6 untracked dosya.

## 6. Secret ve Environment

- `.env`: **yok**
- `.env.local`: **yok**
- `.env.example`: **var**

**.env.example'daki key isimleri:**
```
GEMINI_API_KEY
GEMINI_MODEL
SUPABASE_URL
SUPABASE_ANON_KEY
```

**Workflow'larda `secrets.XYZ` referansları**:
`grep -rhE "secrets\.[A-Z_]+" .github/workflows/` → **0 sonuç**.

CI build'i API key'siz çalışıyor (sadece compile doğrulaması); production build için secret gating yok. Play Store signing secret'ları (upload.jks, keystore password), Supabase Service Key, Gemini API Key — hiçbiri GitHub Secrets'ta değil.

## 7. Açık Görevler

**GitHub issues (`gh issue list --limit 20 --state open`):** **0 sonuç**. Issue tracking kullanılmıyor.

**Açık PR'lar (bağlam için, komutu ayrıca çalıştırdım):**
- [#9](https://github.com/kocakkmustafa/lifeos/pull/9) — Palette: Glass scaffold UX (2026-04-14, OPEN)
- [#8](https://github.com/kocakkmustafa/lifeos/pull/8) — v3.3 security hardening (2026-03-27, OPEN)
- [#1](https://github.com/kocakkmustafa/lifeos/pull/1) — Wire Hive listeners (2026-02-01, DRAFT)

**Kod içi TODO/FIXME/HACK taraması** (`grep -rnE '^[[:space:]]*(//|#|/\*).*(TODO|FIXME|HACK)' lib --include="*.dart"`):
**0 satır**. `dart fix --apply 229 fixes` commit'inden sonra kod TODO'dan temiz.

**TODO.md / ROADMAP.md**: yok.

**CLAUDE.md roadmap**: yok (repo kökünde CLAUDE.md yok; parent `~/YULAlabs AI/CLAUDE.md` global, LifeOS/at yarisi meta yönlendirici).

**README roadmap/next**: README "Faz 1-7 all completed (April 2026)" diyor — roadmap kapatılmış.

**docs/ next-action belgeleri**:
- `docs/STORE_RELEASE_CHECKLIST.md` — Store yayını için checklist (en operasyonel next)
- `docs/VISION_V4_AI_COMPANION.md` — v4 ileri vizyonu
- `docs/CLAUDE_DESIGN_PROMPT.md` (untracked) — UI "hybrid rebuild" brief'i, karar verilmemiş pivot

## 8. Son 30 Gün Aktivite

**`git log --oneline --since="30 days ago"` (ilk 25):**
```
dd5efc7 chore(release): l10n stubs (8 locales), iOS export compliance, medical disclaimer
3c22318 feat(screens): add PersonaSelection, GratitudeJournal, MeditationPrograms
ca89045 feat(routes): wire 7 orphaned screens (habits, pomodoro, ai-chat, analytics, lifestyle, quarterly)
3609d55 chore: dart fix --apply (229 fixes) + restore _SaveButton label default
2d64a34 chore: gitignore worktrees + remove unused import in bloodwork_screen
96b1f13 feat(ui): add bloodwork, breathing, universal library + shared glass widgets
471fd49 wip: pre-hybrid-rebuild snapshot — large UI in-progress
592e9de fix(arch): move _impl import to lib/app/di composition root
dc91c78 fix(arch): resolve architecture violations in health integration layer
6465bfc feat(v4.0): complete Faz 1-7 — scientific services, new modules, tests & release prep
42934ff feat(v3.7): comprehensive data entry forms, routine templates, quick-add, user profile
b2d2957 feat(v3.6): dynamic Today screen, floating AI companion, AI micro-tips, production polish
169f5f3 feat(v3.5): complete UI overhaul, AI companion, vehicle module, and competitive analysis
3cf332d docs: update README with v3.3 features, security hardening, and new modules
7aab00d feat(v3.3): complete bug fixes, security hardening, and competitor feature integration
ec36b2b fix: stop treating Hive/Supabase startup errors as fatal
6fa41fc fix: guard all Hive-reading providers against pre-init access
b4670fa feat(v3.3): add UI widgets for competitor-driven features
d4dd618 feat(v3.3): competitor-driven features — finance, education, health, life modules
b24c63d fix: handle Hive not initialized when reading theme mode
a99f8ac fix: guard all Supabase.instance calls for offline mode
739c378 fix: gracefully handle missing Supabase config at startup
f056b32 feat(v3.3): add 8 new features — theme, notifications, AI fallback, insights, gamification, paywall, export, health connect
62944bf fix: resolve architecture violations blocking push
09fd8d2 chore: remove accidentally nested android/android directory
```

**Son commit tarihi**: 2026-04-15 14:18 +0300 (7 gün önce)

**`git branch -a` (ilk 20):**
```
+ claude/hungry-swartz          (aktif worktree)
  claude/jovial-murdock
* develop                       (current)
  feat/mvp-gate-and-sync
  main
  release/v0.2.0
  release/v3.1
  release/v3.2
  release/v3.3
  v3
  remotes/origin/HEAD -> origin/develop
  remotes/origin/claude/hungry-swartz
  remotes/origin/codex/review-lifeos-app-architecture
  remotes/origin/develop
  remotes/origin/feat/mvp-gate-and-sync
  remotes/origin/main
  remotes/origin/release/v0.2.0
  remotes/origin/release/v3.1
  remotes/origin/release/v3.2
  remotes/origin/release/v3.3
```

**`claude/` prefix'li branch**: **VAR** — yerel `claude/hungry-swartz` (+ worktree `.claude/worktrees/hungry-swartz/`), `claude/jovial-murdock`, remote `claude/hungry-swartz`, `codex/review-lifeos-app-architecture`. Claude Code Routines için PR branch prefix convention'ı hali hazırda kullanımda.

## 9. MVP Durumu

| Alan | Durum | Detay |
|---|---|---|
| Canlıda mı | **no** | Mobil uygulama, Play Store/App Store'da yok; production URL yok |
| Ödeme akışı | **no** | `lib/core/entitlement/` + `premium_service.dart` altyapı var, ama RevenueCat/StoreKit/Play Billing wire-up yok |
| Auth akışı | **yes** | Supabase email+password + E2E fake-auth mode; `features/auth/auth_screen.dart` working tree'de küçük iyileştirmede |
| Onboarding | **partial** | Multi-flow (health/finance/education/life) + PersonaSelection çalışıyor; medical_disclaimer_screen.dart yazılmış ama router'a bağlanmamış |
| Analytics | **none** | PostHog/Plausible/GA yok, `lib/core/analytics/` klasörü var ama dışa veri göndermiyor (iç analytics) |
| Error tracking | **none** | `error_handler.dart:12` "would log to Sentry" yorumu var, entegrasyon yok |

**En kritik 3 eksik (önceliklendirilmiş):**
1. **Compile error düzeltmesi** — `lib/features/today/domain/today_controller.dart:195` drift `Expression<bool> & Expression<bool>` tanımsız → build kırık, hiç yayınlanamaz
2. **Monetization wire-up** — RevenueCat veya platform IAP entegrasyonu; entitlement altyapısı hazır, para alamıyor
3. **Release signing + store submission** — Android `upload.jks`/`key.properties` yok, Apple provisioning profile ayrı iş; imzasız store submission mümkün değil

## 10. Otomasyon ROI Skorlama

| # | Kategori | Skor (1-5) | Gerekçe |
|---|---|---|---|
| a | Rakip feature tarama | **5** | Bevel, Whoop, Oura, YNAB, Notion LifeOS aktif geliştiriyor; senin docs/competitive-analysis-*.md dosyaların statik — haftalık web scrape + changelog diff çok değerli |
| b | Dependency güvenlik audit + auto-PR | **5** | Dependabot yok, 20+ paket geride, `sqlcipher_flutter_libs 0.7.0+eol` kritik; şifreleme stack'inde otomasyon zorunlu |
| c | Error log → issue triage | **2** | Sentry/Crashlytics entegrasyonu yok; triage edecek log kaynağı yok. Önce error tracking entegre, sonra otomasyon |
| d | Performance / bundle size regression | **3** | Flutter APK size drift takibi anlamlı (release öncesi 60MB+'a çıkıp Play Store "large app" uyarısı alabilir); dev server metrics yok ama build artifact var |
| e | SEO & metadata audit | **2** | Mobil app, web yok; ama `docs/google_play_metadata.md` + `app_store_metadata.md` store listing'i olarak denetlenebilir (title/keyword karakter limitleri) |
| f | Broken link / 404 check | **2** | Web yok; ama `docs/privacy_policy.md` + `terms_of_service.md` store'da link olarak verilecek, bunlardaki URL'ler kontrol edilmeli |
| g | Analytics günlük snapshot | **1** | Analytics entegrasyonu yok, snapshot alınacak veri kaynağı yok |
| h | Competitor keyword tracking | **3** | App Store / Play Store ASO keyword'leri (LifeOS kategori rakipleri için search ranking) orta değer — TR pazarında az rekabet |
| i | Lint / code quality drift | **5** | Şu an CI kırık, `flutter analyze` 180 issue + 1 error; günlük "drift" raporu (yeni warning sayısı / error sayısı) çok kritik — regresyon önler |
| j | DB backup doğrulama | **4** | Supabase tek backend; 23+ tablo + RLS + event-sourcing karmaşık; dashboard backup schedule'ı dış gözle doğrulanmalı — ama entegrasyon testi gerektirir |

### Önerilen 5 Otomasyon

| # | Kategori | Cadence | Output formatı |
|---|---|---|---|
| 1 | **Lint / code quality drift** (i) | **Günlük 02:30 TRT** | `flutter pub get && flutter analyze --fatal-warnings` → `.claude/reports/analyze-YYYY-MM-DD.md` (lokal markdown) + error count >0 ise `claude/lint-drift-<date>` branch'inde otomatik fix attempt'i içeren PR aç |
| 2 | **Dependency güvenlik audit + auto-PR** (b) | **Haftalık Pazartesi 03:00 TRT** | `flutter pub outdated --json` → değişen paket listesi markdown'a + `sqlcipher`/`supabase_flutter`/`flutter_secure_storage`/`drift` için patch/minor bump'ları `claude/dep-bump-<week>` branch'ine PR olarak aç; major upgrade'leri sadece raporla |
| 3 | **Rakip feature tarama** (a) | **Haftalık Pazar 09:00 TRT** | Bevel, Whoop, Oura, YNAB, Monarch Money, Notion LifeOS public changelog/blog/release notes → son 7 günde ne değişti → `docs/competitive-watch/YYYY-WW.md` olarak commit; büyük değişikliklerde mail (kocakmkaan@gmail.com) |
| 4 | **Store metadata + compliance audit** (e-birleşik) | **Haftalık Cuma 18:00 TRT** | `docs/app_store_metadata.md` + `google_play_metadata.md` + `privacy_policy.md` → karakter limit / zorunlu alan / broken URL pre-flight check → lokal markdown + store submission'a 2 hafta kaldığı sinyali varsa `claude/store-metadata-fix-<date>` PR |
| 5 | **DB backup + RLS smoke test** (j) | **Günlük 04:00 TRT** | Supabase canary user ile bağlan → (a) RLS başka user datasına izin veriyor mu (reddedilmeli), (b) son 24s backup var mı, (c) `supabase/migrations/` dosyaları prod schema ile uyumlu mu → kırmızı ise mail + `.claude/reports/supabase-health-YYYY-MM-DD.md` |

**Ön koşul notları:**
- 1, 2 için: GitHub Actions + `workflow_dispatch` veya Claude Code Cloud Routine yeterli (mevcut CI'da schedule yok, eklenebilir)
- 3, 4 için: Cowork Scheduled Task uygun (external web fetch + markdown commit)
- 5 için: GitHub Secrets'a `SUPABASE_SERVICE_KEY` + canary user credentials eklenmesi şart (şu an secrets.XYZ referansı 0)
- `claude/` branch convention zaten mevcut — 3 claude/* branch tarihli, PR author pattern'i oturmuş
