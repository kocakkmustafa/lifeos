# UI Migration Plan — V1 (eski) → V2 (Claude Design handoff)

**Trigger:** Claude Design 7 teslim + 4 modal + onboarding + tweaks + Flutter Handoff paketi alındı (`/.tmp-design-handoff/lifeos2/`).

**Hedef:** Mevcut Flutter UI (279 dosya, 80+ feature klasörü, GlassTheme) tamamen kaldırılıp, Flutter Handoff paketindeki sade-kâğıt-temalı yeni UI ile değiştirilecek. **Eserden eser kalmayacak.**

---

## Felsefe

- **Domain + data + core korunur** — UI-bağımsız scientific service'ler, repository'ler, DAO'lar, encryption, Hive/Drift altyapısı dokunulmaz.
- **Provider'lar yeniden bağlanır** — eski UI'a özel provider'lar (örn. paywall callback'leri) silinir; domain provider'ları yeni UI'a bağlanır.
- **Atomik geçiş** — yeni UI tamamen ayağa kalkmadan eski silinmez. Aksi halde uygulama derlenmez, deploy edilemez.

---

## Faz 1 — Yeni UI inşası (paralel)

Yeni UI `lib/ui/` altına kurulur. Eski `lib/features/*/{presentation,widgets,screens}` dokunulmaz, route'larında bekler.

### 1.1 Klasör yapısı (Flutter Handoff'a göre)

```
lib/ui/
├─ theme/
│  ├─ tokens.dart           (renkler, spacing, radius — Flutter Handoff §3'ten)
│  ├─ typography.dart       (Fraunces + Inter + JetBrains Mono)
│  └─ app_theme.dart        (ThemeData light + dark + ThemeExtension)
├─ widgets/
│  ├─ atoms/                (12 atom — Design System §6)
│  │  ├─ pill_nav.dart
│  │  ├─ sync_badge.dart
│  │  ├─ metric_row.dart
│  │  ├─ progress_line.dart
│  │  ├─ ritual_checkbox.dart
│  │  ├─ ai_line_card.dart
│  │  ├─ sparkline.dart
│  │  ├─ empty_state.dart
│  │  ├─ chip.dart
│  │  ├─ section_header.dart
│  │  ├─ domain_dot.dart
│  │  └─ timeline_row.dart
│  ├─ nav/
│  │  ├─ bottom_tab_bar.dart
│  │  └─ top_bar.dart
│  ├─ charts/
│  │  └─ spark_line.dart    (fl_chart wrapper)
│  ├─ health/
│  │  └─ readiness_ring.dart (CustomPainter)
│  ├─ home/
│  │  └─ domain_card.dart
│  ├─ vehicle/
│  │  ├─ vehicle_hero_card.dart
│  │  └─ obd_gauge.dart
│  ├─ modal/
│  │  └─ bottom_sheet_modal.dart
│  └─ input/
│     └─ numeric_keypad.dart
├─ shell/
│  └─ app_shell.dart         (StatefulShellRoute scaffold)
├─ screens/
│  ├─ today/today_screen.dart
│  ├─ home/home_screen.dart
│  ├─ analytics/analytics_screen.dart
│  ├─ settings/settings_screen.dart
│  ├─ health/                (ana + 6 detay)
│  ├─ finance/               (ana + 4 detay)
│  ├─ education/             (ana + 4 detay)
│  ├─ life/                  (ana + 4 detay)
│  ├─ vehicle/               (ana + 4 detay)
│  ├─ ai_companion/
│  ├─ z_raporu/
│  ├─ journal/
│  └─ onboarding/             (5+1 step wizard)
└─ router.dart                (yeni go_router config)
```

### 1.2 Sırayla teslimler

1. **Tokens + Theme + Typography** — atomları yazmadan önce gerekli (1 saat)
2. **12 atom widget** — Design System §6'dan birebir (3 saat)
3. **Shell + BottomTabBar + TopBar + SyncBadge** — tüm ekranların iskeleti (1 saat)
4. **Yeni router** — eski `app/router.dart`'ı replace et, route adları korunur (`/today`, `/home`, vs.) (1 saat)
5. **7 ana tab ekranı** — today, home, health, finance, education, life, vehicle (Main Flow.html birebir) (4 saat)
6. **5 domain detail ekranlar** (20 alt-ekran) (8 saat)
7. **Yardımcı ekranlar** — ai_companion, z_raporu, journal, analytics, settings, archive (3 saat)
8. **Onboarding wizard** — 5+1 step (Onboarding Wizard.html'den) (2 saat)
9. **Detail flow modallar** — workout, expense, pomodoro, mood (Detail Flows.html'den) (3 saat)

**Toplam yeni UI: ~26 saat efor.**

---

## Faz 2 — Provider rewiring

Domain provider'lar UI'dan bağımsız. Eski UI'a özel bağlama:

- ❌ `lib/features/*/widgets/` paylaşan provider'lar (örn. health_viewmodels_provider) — UI'a sıkı bağlı, yeniden yazılır
- ✅ `lib/features/*/domain/` saf domain — korunur
- ✅ `lib/features/*/data/` repository impl — korunur
- ⚠️ `lib/features/*/providers/` — vakaya göre incelenir; çoğu domain wrapper, UI ref'i yoksa korunur

**Provider eşleme:** `docs/CLAUDE_DESIGN_PROMPT_V2.md §9` rehber. Yeni ekranlar şu provider'lara bağlanır:

```
/today                → today_models, streak_provider, cross_domain_insights_provider, weeklyReportProvider
/home                 → home_dashboard_provider (yeni — 5 alan summary aggregate)
/health/*             → health_engine_provider, readiness_provider, workout_sessions_provider, ...
/finance/*            → finance_management_provider, budget_dao_provider, portfolio_dao_provider, ...
/education/*          → education_management_provider, pomodoro_provider, courses_provider, ...
/life-dashboard/*     → life_management_provider, goal_dao_provider, habits_provider, ...
/vehicle/*            → vehicle_management_provider, fuel_logs_provider, vehicle_service_provider, ...
/ai-companion         → gemini_service_provider, ai_orchestrator_provider
/z-raporu             → z_raporu_provider, weekly_digest_provider
/journal              → journal_provider
/analytics            → correlation_engine_provider, cross_domain_insights_provider
/settings/*           → identity_provider, entitlement_provider, premium_service_provider, ...
```

---

## Faz 3 — Eski UI silme (atomik commit)

Yeni UI tüm route'ları işliyorsa:

```bash
# Önce route'ları yeniye bağla (lib/main.dart + lib/app/router.dart yenisini import etsin)
# Sonra eski feature'ların presentation/widgets/screens dosyalarını sil:

cd lib/features
rm -rf */presentation/ */widgets/ */screens/
rm -f */*_screen.dart   # ana ekran root dosyaları

cd ../shared
rm -rf widgets/         # eski paylaşılan widget'lar
rm -f theme/glass_theme.dart  # GlassTheme

cd ../app
rm -rf shell/ drawer/
rm -f router.dart routes/*.dart  # eski router

# Provider klasörleri vakaya göre — her dosyayı tek tek incelemek gerekir
# Genelde: presentation/widget reference yoksa korunur
```

**Beklenen silinecek dosya sayısı:** ~280 (UI dosyaları) + ~15 (shared widgets) + ~10 (app shell/drawer/router/routes) ≈ **300 dosya**

### Güvenlik kontrolleri

Silmeden önce:
- [ ] `flutter analyze` 0 issue
- [ ] `flutter test` 0 fail
- [ ] Tüm route'lar yeni UI'a yönlendiriliyor
- [ ] AppShell yeni `lib/ui/shell/app_shell.dart`
- [ ] main.dart yeni router'a bağlı
- [ ] Smoke test (lokal Mac veya emulator)

Sildikten sonra:
- [ ] `flutter analyze` 0 issue (silmeyi takiben re-analyze)
- [ ] `flutter test` geçiyor
- [ ] `flutter build apk --debug` ✓ Built
- [ ] Tek commit: `refactor(ui): remove legacy V1 UI — V2 launch`

---

## Faz 4 — Tema temizliği & l10n

- `GlassTheme` kullanımı kalmaz (silindi)
- Tüm renkler `AppColors.X` (yeni tokens)
- Tüm tipografiler `Theme.of(context).textTheme.X` (Fraunces + Inter + JetBrainsMono)
- L10n string'ler korunur (49 anahtar × 10 dil) — yeni UI bunları kullanır

---

## Faz 5 — Test ve commit

```bash
flutter clean
flutter pub get
flutter analyze --fatal-warnings
flutter test
flutter build apk --debug

git add -A
git commit -m "feat(ui): V2 redesign — new theme, shell, atoms, screens (replaces legacy)"
git commit -m "refactor(ui): drop legacy lib/features/*/{presentation,widgets,screens}"
git push origin claude/gallant-chaum-497b15
```

---

## Riskler ve azaltıcılar

| Risk | Azaltıcı |
|------|----------|
| Provider referansları kırılır | Faz 2'de tek tek incele, gerekiyorsa yeni adapter wrap |
| Domain entity'ler değişmiş | UI Handoff'tan domain modeline 1:1 uyum şart, fark varsa domain genişlet |
| L10n key'i eksik | Faz 4'te `flutter gen-l10n` re-run, `app_*.arb` dosyalarını gözden geçir |
| Build kırılırsa rollback | Worktree branch'inde, commit öncesi smoke; gerekirse `git reset --hard HEAD~N` |
| Mustafa'nın WIP commit'iyle conflict | Worktree'de çalışıyoruz — Mustafa kendi review'ında karar verir |

---

**Başlangıç:** 2026-04-29 13:00
**Hedef tamamlanma:** Aynı session içinde Faz 1-3, Faz 4-5 gerekli ek session.
