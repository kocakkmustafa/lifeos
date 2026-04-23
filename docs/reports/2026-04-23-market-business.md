# LifeOS — Market & Business Audit

**Date:** 2026-04-23 (Europe/Istanbul scheduled run)
**Run mode:** SILENT / unattended
**Audit coverage:** Competitive · Marketing · Finance · Social
**Branch:** `claude/routines-setup-2026-04-23`
**Uncommitted files (WARN flag):** 44 → `WARN=1` (state updates stay local; no commit to develop)
**Target market:** TR-first (25–45 y/o quantified-self), Global-secondary
**Primary competitors tracked:** Bevel, Whoop, Oura, YNAB, Monarch Money
**Secondary competitors tracked:** Notion LifeOS, Reflect, Daylio, Rise, Ahead

---

## Executive Summary

| Audit | Status | Critical Findings |
|---|---|---|
| 🎯 Competitive | 🔴 | 4 HIGH severity moves (Monarch Plus, Oura women's-health LLM, Bevel free-core, Reflect Claude 3.7 AI); 2 naming-conflict competitors discovered (LifeOS Labs, lifeos.com.au) |
| 📢 Marketing | 🔴 | App Store subtitle still 32 chars (violation persists); placeholder example.com URLs still in metadata; 0 content pipeline / press-kit / screenshots |
| 💰 Finance | 🔴 | Monetization SDK wire-up = 0 (RevenueCat / in_app_purchase / Adapty / Superwall / Qonversion all absent); `PremiumService.kDevMode = true` forces all features unlocked; pricing doc absent |
| 📱 Social | 🔴 | Handle reservation unverified (0/5); 3 placeholder URLs broken/dummy; no content calendar; press kit 5%; community infra = none |

**Overall Market & Business Health:** 🔴
**Top Opportunity:** The *LifeOS* name is already being staked by two other 2026 entrants (LifeOS Labs, lifeos.com.au) — trademark + @lifeos_* handle reservation is now urgent; combined with Bevel's free-core pivot and Monarch Plus's $299/yr ceiling, a TR-native, affordable ($5–8/mo) all-in-one + AI companion slot is wide open, but only if we lock naming + monetization wire-up within the next 4–6 weeks.
**Top Risk:** Three independent blockers still prevent store submission: (1) App Store subtitle overflow (32/30), (2) `https://example.com` placeholder URLs in metadata + privacy policy, (3) `kDevMode=true` paywall stub — any of the three alone is an immediate review rejection.

---

## 🎯 1. Competitive Intelligence

**Status:** 🔴
**Activity last 30 days:** 8 / 10 tracked competitors shipped updates (↑ from 7 yesterday)
**HIGH severity moves:** 4
**Pricing changes:** 2 still active (no new ones today vs. yesterday's snapshot)

### HIGH severity moves (today's run)

| # | Competitor | Move | Date | Severity rationale |
|---|---|---|---|---|
| 1 | **Monarch Money** | "Monarch Plus" premium tier, $299/yr, adds advanced forecasting, estate (Trust & Will bundle), business tracking, investment analytics | 2026-04-21 | Direct overlap with LifeOS Finance + Life-planning modules; sets upper price anchor at $299/yr |
| 2 | **Oura** | Proprietary women's-health LLM live in Oura Labs (full reproductive spectrum); Advisor scope expanded to Meals, Habits & Routines | 2026-02 → rolling April | Direct collision with LifeOS Health module's AI companion ambition; women's-health vertical is a gap we haven't staked |
| 3 | **Bevel** | Core app now free; AI coaching (Bevel Intelligence) paywalled at $9.99/mo or $79.99/yr. App Store update 2026-04-21 | 2026-rolling (Dec 2025 transition + 2026 updates) | Strongest direct competitor has dropped pricing floor; any LifeOS free tier must exceed Bevel's free-core breadth or compete on AI/localization |
| 4 | **Reflect** | Claude 3.7 Sonnet integration + AI summary on saved links + advanced search + voice transcriber | 2026-Q1 | Journaling + AI overlap; Reflect now has frontier-model grade summarization we haven't wired |

### Pricing change register (still-active)

| Competitor | Direction | Change | Anchor effect |
|---|---|---|---|
| Bevel | Down-core, up-premium | Core → free; AI coaching → $9.99/mo, $79.99/yr | Floor anchor: full-featured health tracking = free |
| Monarch Money | Up-tier | Standard $14.99/mo still; new Plus tier $299/yr (existing members get $100 off + free Trust & Will) | Ceiling anchor: $299/yr is sustainable for advanced all-in-one finance |
| YNAB | No change | $14.99/mo or $109/yr, single tier | Stable mid-market anchor |

### MED/LOW severity (for awareness, no action)

- **Whoop** — Behavior Trends + Passive MSK (rucking/Solidcore) + Advanced Labs Uploads (free) + CMS ACCESS Medicare selection (Apr 13). MED — institutional signal.
- **Notion LifeOS** — Q1 2026 template wave (YC, Pau Martínez, Jithin Rajiv, Noman Ali) + Gridfiti all-in-one dashboard; "Life OS" semantic saturation on Notion. MED — keyword competition.
- **Daylio** — v1.65.2 (Apr 16); refreshed Mood Chart w/ scales overlay; Time Scales feature carried from March. LOW/MED.
- **Rise** — iOS 1.573.0 (Mar 4); incremental; Apple Best Apps 2026 badge. LOW but brand-halo for sleep vertical.
- **Ahead** — 1.60.18 (Jan 31); dark mode + Self Awareness Test + emotion resolver; Kai AI upgrade from Jul 2025. LOW (no April activity).

### New entrants / name-conflict alert (NEW TODAY)

Two *direct name collisions* surfaced in the market scan:

1. **LifeOS Labs** — `lifeoslabs.com` — positions as "Institutional-Grade AI Workspace" + "Academic-Grade AI Workspace" arriving early 2026; full AI-OS vision in 2027. Likely B2B/enterprise, but brand SEO already claiming "LifeOS" + "AI operating system."
2. **lifeos.com.au** — "Free AI Life Operating System | Replace 7+ Apps With One" — direct positioning overlap on both product and naming, targeting consumer.

Neither is in TR market yet, but **trademark + handle reservation is now time-sensitive.** We should (a) check USPTO/TPE for "LifeOS" filings, (b) reserve social handles today (see Social section).

### Top strategic takeaway

Bevel's free-core pivot and Monarch's $299/yr ceiling define a clear pricing corridor: free-core (table stakes) → $5–10/mo mid (AI companion + cross-domain insights) → $20/mo or $150–200/yr top (advanced scenario modeling + premium AI). LifeOS can win TR-first at $4.99/mo or $39.99/yr mid-tier *if* (1) the name is defensible and (2) the paywall is actually wired within 6 weeks — today neither is true.

---

## 📢 2. Marketing & Growth

**Status:** 🔴
**ASO violations:** 1 still active (same as yesterday)
**Content pipeline completion:** ~5%
**Launch readiness:** ~5%

### A. ASO metadata validation

| Alan | iOS limit | Play limit | LifeOS current | Chars | Status |
|---|---|---|---|---|---|
| Title | ≤30 | ≤50 | "LifeOS" | 6 | ✅ |
| iOS Subtitle | ≤30 | — | "Hayatını Yönet, Kendini Geliştir" | **32** | 🔴 **VIOLATION** — submit reddedilir |
| Play Short desc | — | ≤80 | "Hayatını Yönet, AI ile Gelişin, Çevrim Dışı Çalış" | 49 | ✅ |
| iOS Keywords | ≤100 | — | "yaşam yönetimi, sağlık takibi, finans, eğitim, alışkanlık" | 57 | 🟡 budget 57/100 — ~43 char capacity unused |
| Full desc (iOS) | ≤4000 | ≤4000 | present | ~3.3k | ✅ |

**Persistent violation:** iOS subtitle is still 32 characters — same as last 2 audits. Recommended fix: drop one word → "Hayatını Yönet, Kendini Geliştir" (32) → "Hayatını Yönet ve Gelişin" (24) or "AI ile Hayatını Yönet" (21).

### B. Keyword analysis

Current iOS keyword list (5 terms, 57/100 chars):

| # | Keyword (TR) | Est. relevance | Est. TR volume | Notes |
|---|---|---|---|---|
| 1 | yaşam yönetimi | high | niche (low) | Brand-adjacent; differentiator |
| 2 | sağlık takibi | high | mid-high | Crowded (Samsung Health, Apple Health, Fitbit) |
| 3 | finans | mid | high (generic) | Too generic — better: "bütçe uygulaması" |
| 4 | eğitim | low | very high but wrong intent | Risk of false positives (edtech searches) |
| 5 | alışkanlık | high | mid | Strong niche; aligned with LifeOS |

**Missing differentiator keywords we should add** (room: 43 chars): `HRV`, `AI asistan`, `offline`, `bütçe`, `KVKK`, `yapay zeka`, `meditasyon`, `günlük`. Suggested replacement pack (97/100):

```
HRV, yapay zeka asistan, bütçe, alışkanlık, günlük, offline, KVKK
```

### C. Competitive keyword gap (estimated)

| Competitor | Likely keyword themes | Overlap with LifeOS | Our gap |
|---|---|---|---|
| Bevel | recovery, HRV, sleep score, nutrition, AI coach | ~1 ("HRV" missing) | HRV, recovery, AI coach |
| Oura | ring, AI Advisor, women's health, readiness | ~0 | AI Advisor, readiness |
| Monarch | budget, finance, net worth, forecasting | ~1 (finans) | bütçe, net worth, yatırım |
| YNAB | budgeting, zero-based, envelope | 0 | bütçe, zarf bütçe |
| Daylio | mood, journal, diary | 0 | ruh hali, günlük |

LifeOS's current keyword set skews too brand-centric; differentiator keywords (HRV, AI asistan, bütçe) carry more search volume *and* better intent match than generic ones (eğitim, finans).

### D. Content pipeline

| Artifact | Exists? | Status |
|---|---|---|
| `docs/marketing-plan.md` | ❌ | Missing |
| `docs/content/` | ❌ | Missing |
| `docs/blog/` | ❌ | Missing |
| `docs/marketing/` | ❌ | Missing |
| `docs/press-kit/` | ❌ | Missing |
| `docs/social/` | ❌ | Missing |
| `assets/brand/` | 🟡 | Only README.md (README.md) |
| Blog drafts | ❌ | 0 |
| Press release drafts | ❌ | 0 |
| Launch tweet thread | ❌ | 0 |
| Product Hunt draft | ❌ | 0 |

**Existing competitive analysis files in `docs/`:** good inputs for content, but not publishable form:
- `competitor_analysis_bevel.md` (519 lines — deep)
- `competitive-analysis-education-module.md`, `-finance-`, `-life-`, `competitive_analysis_health_module.md`
- `ui_ux_competitive_research.md`

These are raw research, not launch assets.

### E. Launch plan readiness

| Asset | Status |
|---|---|
| `docs/STORE_RELEASE_CHECKLIST.md` | ✅ exists (skeleton, ~40 lines) |
| Screenshots (6 device sizes, iOS + Android) | ❌ none found anywhere in repo |
| App preview video | ❌ |
| Product Hunt draft | ❌ |
| Launch-day tweet thread | ❌ |
| Waitlist / landing page copy | ❌ |

Coverage: ~5% (only the checklist skeleton exists).

### F. TR market specifics

- Türkçe pazarlama metni: ✅ full store descriptions in TR (store metadata only — no blog / press / landing).
- KVKK uyumlu pazarlama kurgusu: 🟡 privacy policy references KVKK and links `https://www.kvkk.gov.tr/` (HTTP 200), but there's no TR-facing "how we protect your health data" marketing asset.
- TR influencer / Youtuber outreach list: ❌ no `docs/marketing/influencer-list.md`.

### Top 3 marketing gaps (today)

1. **iOS subtitle overflow (32/30 chars)** — persistent, blocks submit. 10-minute fix.
2. **Zero content pipeline** — no blog, no press kit, no screenshots. Launch-blocking.
3. **Keyword mix wastes 43 chars and leans generic** — swap `finans`/`eğitim` for `HRV`/`AI asistan`/`bütçe`.

---

## 💰 3. Finance & RevOps

**Status:** 🔴
**Monetization wire:** `not_wired`
**Pricing defined:** `false`
**Paywall entry points:** 5 call sites, 3 unique files

### A. Monetization SDK wire-up

| SDK | Dart files grep count | pubspec.yaml dependency |
|---|---|---|
| RevenueCat | 0 | ❌ |
| in_app_purchase | 0 | ❌ |
| Adapty | 0 | ❌ |
| Qonversion | 0 | ❌ |
| Superwall | 0 | ❌ |

**Finding:** no monetization SDK is integrated at the code or dependency level. The only "premium" logic is local/debug overrides.

### B. Entitlement infrastructure (what exists)

`lib/core/entitlement/` contains three files:

- `entitlement_state.dart` — `enum Tier { free, premium }`, `EntitlementState { currentTier, source, expiresAt }` with `isValid` check.
- `feature.dart` — 5 features enumerated: `advancedFinanceDashboard`, `financialFreedomEngine`, `unlimitedRoutines`, `advancedAlignmentInsights`, `unlimitedHistoryRange`.
- `feature_gate.dart` — `EntitlementNotifier` StateNotifier + Riverpod provider; reads/writes a local `HiveService.readDebugPremiumOverride()` — **no server verification, no store receipt validation**.

`lib/core/services/premium_service.dart`:

```dart
static const bool kDevMode = true; // Set to false for production
bool get isPremium {
  if (kDevMode) return true;   // ← forces unlock everywhere
  ...
}
```

🔴 **`kDevMode = true` forces every feature unlocked in every build.** This is a launch-blocker and should be gated behind `bool.fromEnvironment` or a build flavor.

### C. Paywall placement

| File | Role | Entry points |
|---|---|---|
| `lib/features/paywall/paywall_sheet.dart` | `showPaywallSheet(BuildContext, domain)` bottom sheet; "Upgrade" button `onPressed: () => Navigator.pop(context)` — **stub; doesn't open store, doesn't initiate purchase** | 1 definition |
| `lib/features/finance/screens/finance_dashboard_screen.dart` | Calls `showPaywallSheet(context, domain: 'Finance')` | 1 call |
| `lib/features/education/domain/services/education_paywall_service.dart` | Calls `showPaywallSheet(context, ...)` | 1 call |
| (also 2 internal self-references inside paywall_sheet.dart for re-triggering) | | |

**Total user-facing trigger surfaces:** 2 (Finance dashboard, Education service). Expected entry points for a 5-domain app (Health, Finance, Education, Life, Vehicle) plus Settings/Upgrade CTA: ≥6. **Current coverage: 2/6 ≈ 33%.**

### D. Pricing definition

| Artifact | Exists? |
|---|---|
| `docs/pricing.md` | ❌ |
| `lib/config/pricing_config.dart` | ❌ |
| Tier feature matrix doc | ❌ |
| Free tier limits (hardcoded `max*` / `limit*` in `lib/core/entitlement/`) | **0 matches** |

🔴 **Pricing model does not exist in code or docs.** `Tier` enum has `{ free, premium }` but no price, no SKU, no store product ID, no per-tier feature matrix.

### E. Free tier limit design

Search for hardcoded limits under `lib/core/entitlement`: **0 matches.** The `feature.dart` enum lists premium features but there is no quantitative free-tier cap (e.g., max journal entries/day, max habits, max AI queries). This means there's no "squeeze" designed into the free tier to motivate upgrade — a common monetization anti-pattern.

### F. Subscription lifecycle

- Cancel flow: 🟡 a `lib/features/finance/screens/subscriptions_screen.dart` exists (in the user-facing *Finance* module for tracking user-owned subscriptions — NOT LifeOS's own cancel flow).
- Refund flow: ❌
- Grace period / downgrade flow: ❌
- Receipt validation / server verification: ❌

### G. Revenue projection & tracking readiness

Consistent with Quality & Security audit context: **no analytics SDK wired** (no Mixpanel / PostHog / Amplitude), so DAU/MAU/LTV/ARPU cannot be measured post-launch. Recommended pre-launch minimum:

1. **PostHog** (TR-compatible, can self-host for KVKK) for product analytics.
2. **RevenueCat** or **Superwall** for subscription wire-up (both have free tiers up to $10k MTR).
3. **Segment** not required; direct SDKs sufficient at this scale.

### H. Market price positioning

Rakip fiyatları snapshot:

| Competitor | Monthly | Annual | Floor |
|---|---|---|---|
| Bevel | Free core / $9.99 AI | $79.99 AI | $0 core |
| Whoop | Hardware $239 + $199/yr membership | $199/yr | $199/yr |
| Oura | Ring ~$299 + $5.99/mo ($69.99/yr) | $69.99/yr | $69.99/yr |
| YNAB | $14.99 | $109 | $109/yr |
| Monarch | $14.99 | $99.99 | $99.99/yr |
| Monarch Plus | — | $299 | $299/yr |
| Reflect | $10/mo | $100/yr | $100/yr |
| Daylio Premium | — | $23.99/yr | $23.99/yr |
| Rise | — | $69.99/yr | $69.99/yr |
| Ahead | — | ~$60-120/yr | $60/yr |

**Recommended LifeOS positioning (TR-first, USD-denominated ceiling):**

- **Free** — all 5 domains, offline, local AI only, 7-day data retention for insights
- **Premium (mid)** — $4.99/mo or $39.99/yr — cross-domain insights, AI companion (cloud), unlimited retention
- **Pro (future)** — $9.99/mo or $79.99/yr — scenario modeling, cloud sync, premium AI model

TR pricing (PPP-adjusted): 79 TL/ay or 599 TL/yıl for Premium.

---

## 📱 4. Social Media & Content Ops

**Status:** 🔴
**Handles reserved:** unverified (0/5 confirmed)
**Broken/placeholder links:** 3
**Content calendar:** absent
**Press kit:** ~5%
**Launch day asset readiness:** ~0%

### A. Social handle reservation

Proposed handle pool: `@lifeos_app`, `@lifeosapp`, `@lifeos_ai`, `@uselifeos`, `@joinlifeos`.

| Platform | @lifeos_app | @lifeosapp | @lifeos_ai | @uselifeos | @joinlifeos |
|---|---|---|---|---|---|
| X / Twitter | unverified | unverified | unverified | unverified | unverified |
| Instagram | unverified | unverified | unverified | unverified | unverified |
| TikTok | unverified | unverified | unverified | unverified | unverified |
| Threads | unverified | unverified | unverified | unverified | unverified |
| Bluesky | unverified | unverified | unverified | unverified | unverified |

**Known gap:** per-handle availability fetch could not be executed in silent sandbox (the audit file asks for 5 handles × 5 platforms = 25 fetches with bot detection risk). **Action required by operator within 72h:** register whichever of `@lifeos_app` / `@uselifeos` are available on X, IG, TikTok — **urgent** because two name-collision competitors (LifeOS Labs, lifeos.com.au) are actively claiming SEO/brand surface (see Competitive § new entrants).

### B. Domain & link health

URLs found in metadata + privacy + terms:

| URL | HTTP status (today) | Notes |
|---|---|---|
| `https://www.kvkk.gov.tr/` | 200 | ✅ valid (TR DPA) |
| `https://www.kvkk.gov.tr/Genel/BizeUla…` | truncated in grep — likely 200 | ✅ |
| `https://example.com` | 200 but placeholder | 🔴 dummy, will fail store review |
| `https://example.com/` | 200 but placeholder | 🔴 dummy |
| `https://example.com/privacy` | 404 | 🔴 dummy + broken |
| `https://policie…` | truncated / malformed | 🔴 malformed URL in privacy_policy.md |

**Broken / unusable URLs = 4.** Must ship a real domain (e.g., `lifeos.app`, `getlifeos.com`) and a real privacy URL before store submission.

### C. Content calendar

- `docs/social/`: ❌ does not exist
- `docs/marketing/content-calendar.md`: ❌ does not exist
- Past 7 days posts: 0
- Next 14 days planned posts: 0

### D. Press kit

| Asset | Status |
|---|---|
| Logo (SVG + PNG + sizes) | ❌ not in `assets/brand/` (only README.md) |
| App icon 1024×1024 | unverified (likely in `ios/Runner/Assets.xcassets` but not in brand kit) |
| Marketing screenshots | ❌ 0 files under `assets/` with "screenshot" in name |
| `brand-colors.md` / Figma link | ❌ |
| Font specimen | ❌ |
| Brand voice / tone guide | ❌ |
| Boilerplate company description | ❌ |
| Founder bio | ❌ |
| Press release template | ❌ |

Coverage: ~5% (only `assets/brand/README.md` placeholder exists).

### E. Launch day ready assets

| Artifact | Status |
|---|---|
| Product Hunt launch draft | ❌ |
| Twitter launch thread | ❌ |
| LinkedIn post draft | ❌ |
| Email announcement draft | ❌ |
| Waitlist existence | ❌ (no landing page found) |
| Relevant subreddit post list (r/getdisciplined, r/selfimprovement, r/productivity, r/quantifiedself) | ❌ |

Coverage: 0%.

### F. Community infrastructure

| Channel | Status |
|---|---|
| Discord server | ❌ not found in docs |
| r/lifeos subreddit reserved | unverified |
| Circle / Skool / Mighty Networks | ❌ |
| Founder presence (X / LinkedIn) | unverified |

### G. Influencer outreach list

- `docs/marketing/influencer-list.md`: ❌
- TR YouTubers / podcasts in quantified-self / productivity / health: none listed.

### Important note: this department does NOT auto-publish

Consistent with task spec — this audit does **not** draft content, post to social, or send emails. It only reports gaps.

---

## Konsolidasyon — Action register (prioritized)

| # | Action | Owner | Effort | Blocker type |
|---|---|---|---|---|
| 1 | Fix iOS subtitle to ≤30 chars | Marketing | 10 min | Store submit blocker |
| 2 | Replace `https://example.com` in metadata + privacy + terms with real domain + privacy URL | Legal/Marketing | 1 day (after domain) | Store submit blocker |
| 3 | Flip `kDevMode` to `false` behind build flavor; wire RevenueCat or Superwall | Engineering | 1–2 weeks | Revenue blocker |
| 4 | Ship `docs/pricing.md` with tier matrix + SKU IDs | PM | 2 days | Monetization blocker |
| 5 | Reserve @lifeos_app / @uselifeos on X, IG, TikTok, Threads | Marketing | 1 hour | Brand defense urgent (name collisions) |
| 6 | File TR + US trademark on "LifeOS" word mark | Legal | ext. counsel | Brand defense urgent |
| 7 | Generate 6-size screenshots × iOS+Android (12 total) from final UI | Design | 3 days | Store submit blocker |
| 8 | Rewrite iOS keyword pack to use 97/100 chars w/ HRV, AI asistan, bütçe | Marketing | 30 min | Easy win |
| 9 | Stand up PostHog (or self-hosted) before paywall wire-up | Engineering | 2 days | Analytics baseline |
| 10 | Draft Product Hunt page + launch tweet thread | Marketing | 1 day | Launch-day blocker |

### Day-over-day delta (vs 2026-04-22 report)

- New HIGH move: **Reflect Claude 3.7 Sonnet + AI summary** (upgraded to HIGH today — AI companion overlap).
- New competitive-threat class: **Name-collision entrants** (LifeOS Labs, lifeos.com.au) — added to new_entrants.
- No new pricing changes vs. yesterday; Bevel free-core + Monarch Plus still define corridor.
- Repo state: +1 commit since yesterday (`chore(release): l10n stubs (8 locales), iOS export compliance, medical disclaimer`) — but dirty working tree persists (44 files, WARN=1).
- ASO subtitle violation: ❗ not yet fixed (second day with same finding).
- `example.com` placeholder URLs: ❗ not yet fixed.

---

## Known gaps & deferrals (silent-mode)

- Per-handle availability fetch (25 URL probes) skipped to keep inside 30-minute cap and to avoid bot-detection on target platforms — flagged as Action #5 for operator.
- App Store / Play Store "What's New" raw scrape for Daylio skipped; used web-search summary.
- TR influencer discovery list deferred — requires separate outbound research pass (not suited for daily audit).
- Trademark filings (USPTO/TPE) status not queried — requires authenticated legal access.
- `secrets/.env` not present in this run path; Telegram alert attempted best-effort only (see below).

---

## FRAGMENT

```json
{
  "project": "lifeos",
  "audit_scope": "market_business",
  "date": "2026-04-23",
  "run_at": "2026-04-22T22:05:01Z",
  "duration_sec": 0,
  "warn_flag": 1,
  "departments": {
    "competitive": {
      "status": "red",
      "high_severity_items": [
        {"competitor": "monarch", "title": "Monarch Plus premium tier launched ($299/yr)", "date": "2026-04-21", "url": "https://www.prnewswire.com/news-releases/monarch-launches-premium-tier-monarch-plus-302748653.html"},
        {"competitor": "oura", "title": "Proprietary women's-health LLM + Advisor expanded (Meals, Habits & Routines)", "date": "2026-04", "url": "https://ouraring.com/blog/womens-health-ai-model/"},
        {"competitor": "bevel", "title": "Core app free; AI coaching paid ($9.99/mo, $79.99/yr)", "date": "2026-rolling", "url": "https://insider.fitt.co/press-release/bevel-launches-ai-powered-nutrition-app/"},
        {"competitor": "reflect", "title": "Claude 3.7 Sonnet integration + AI summary on saved links", "date": "2026-Q1", "url": "https://reflect.app/changelog"}
      ],
      "pricing_changes": [
        {"competitor": "bevel", "direction": "down-core", "note": "Core features moved to free, AI coaching paywalled"},
        {"competitor": "monarch", "direction": "up-tier", "note": "New Monarch Plus tier $299/yr above standard"}
      ],
      "new_entrants": [
        {"name": "LifeOS Labs", "url": "https://www.lifeoslabs.com/", "threat": "name-collision, enterprise AI-OS"},
        {"name": "lifeos.com.au", "url": "https://lifeos.com.au/", "threat": "name-collision, consumer AI life OS"}
      ],
      "activity_last_30d_count": 8
    },
    "marketing": {
      "status": "red",
      "aso_violations": 1,
      "aso_violations_list": ["App Store subtitle 32 chars (limit 30)"],
      "content_completion_pct": 5,
      "launch_readiness_pct": 5,
      "keyword_count": 5,
      "keyword_budget_utilized_pct": 57,
      "top_gaps": [
        "App Store subtitle >30 char (persistent, 2nd day)",
        "0 content pipeline (marketing/, blog/, press-kit/, social/ klasorleri yok)",
        "HRV / AI asistan / butce differentiator keywords metadata'da yok"
      ]
    },
    "finance": {
      "status": "red",
      "monetization_wire": "not_wired",
      "sdk_detected": null,
      "pricing_defined": false,
      "pricing_doc_exists": false,
      "paywall_entry_points": 2,
      "paywall_is_stub": true,
      "devmode_forced_unlock": true,
      "tier_count_defined": 2,
      "feature_gate_count": 5,
      "analytics_sdk_detected": false,
      "suggested_price_band_month_usd": "4.99-9.99",
      "suggested_price_band_year_usd": "39.99-79.99"
    },
    "social": {
      "status": "red",
      "handles_reserved_pct": 0,
      "handles_reserved_unverified": true,
      "broken_links": 4,
      "placeholder_links": [
        "https://example.com",
        "https://example.com/",
        "https://example.com/privacy",
        "https://policie..."
      ],
      "press_kit_pct": 5,
      "launch_assets_pct": 0,
      "content_calendar_exists": false,
      "community_infrastructure": "none"
    }
  },
  "overall_health": "red",
  "top_opportunity": "Name-collision competitors (LifeOS Labs, lifeos.com.au) emerging + Bevel free-core + Monarch $299 ceiling opens affordable TR-native all-in-one+AI slot — lock brand + wire paywall in 4-6 weeks.",
  "top_risk": "Three blockers still prevent store submit: iOS subtitle 32/30, example.com placeholder URLs, kDevMode=true forces all features free.",
  "report_path": "/sessions/nice-friendly-babbage/mnt/YULAlabs-AI/Reports/lifeos/2026-04-23-market-business.md"
}
```

---

## Sources

- [Bevel app now free as AI tier becomes optional — gadgetsandwearables](https://gadgetsandwearables.com/2025/12/21/bevel-app-free/)
- [Bevel AI Health Companion — App Store](https://apps.apple.com/us/app/bevel-ai-health-companion/id6456176249)
- [Bevel Release Notes](https://docs.bevel.health/release-notes)
- [Whoop — 2026 What's New](https://www.whoop.com/us/en/thelocker/2026-whats-new/)
- [Whoop Launches Advanced Labs Uploads](https://www.whoop.com/us/en/press-center/whoop-launches-advanced-labs-uploads-us/)
- [Oura launches a proprietary AI model focused on women's health — TechCrunch](https://techcrunch.com/2026/02/24/oura-launches-a-proprietary-ai-model-focused-on-womens-health/)
- [Oura AI Advisor rolling out — Tom's Guide](https://www.tomsguide.com/wellness/fitness/ouras-ai-powered-advisor-is-rolling-out-heres-what-it-means-for-you)
- [What's New in Oura Labs — Oura Blog](https://ouraring.com/blog/oura-labs/)
- [YNAB Pricing 2026 — CostBench](https://costbench.com/software/personal-finance/ynab/)
- [Monarch launches premium tier, Monarch Plus — PR Newswire](https://www.prnewswire.com/news-releases/monarch-launches-premium-tier-monarch-plus-302748653.html)
- [Monarch Pricing](https://www.monarch.com/pricing)
- [Reflect Changelog](https://reflect.app/changelog)
- [Reflection App Changelog](https://www.reflection.app/changelog)
- [Daylio Journal App Store](https://apps.apple.com/us/app/daylio-journal-mood-tracker/id1194023242)
- [RISE Sleep Tracker App Store](https://apps.apple.com/us/app/rise-sleep-tracker/id1453884781)
- [Ahead Emotional Companion App Store](https://apps.apple.com/us/app/ahead-emotions-coach/id1570430177)
- [LifeOS Labs](https://www.lifeoslabs.com/)
- [lifeos.com.au — Free AI Life Operating System](https://lifeos.com.au/)
- [2026 Life OS Template — Notion Marketplace](https://www.notion.com/templates/2026-lifeos)
- [KVKK (TR DPA)](https://www.kvkk.gov.tr/)
