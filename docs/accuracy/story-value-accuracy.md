# Story accuracy with values: precision, dangerous write, must ask

Made by `test/accuracy/story_value_accuracy_test.dart` from the frozen samples v1 and v2 and the expected values `test/accuracy/story_expected_values_v3.json` (sha256 `75945e160117`). Rule path only (no model), every listed kind measured whatever its release switch, the SHOWN proposal of every item judged. Profile currency of the run: the currency the sentence states (the store keeps only the person's own currency; without it every stated currency is blocked), none for a sentence that states none. Do not edit by hand.

Made-up sentences read by us only, never by a native speaker or an expert. Not a release measurement. Roadmap 4.3 asks for at least 100 typed and 50 mixed samples per language and 300 narratives; this set has 46–52 per language, so **every threshold of 4.3 is "not verified" here**, and a zero is only an upper bound (about 3/n). Voice and picture: **not measured** (no real voice, no photo reading in tests). Dose: **not verified**, no sample has a dose.

Right = kind expected AND every field the expected record names is firm and equal. Wrong = kind not expected (one more proposal than expected is wrong), or a firm value differs, or a value the sentence leaves open was guessed. Incomplete = a field the sentence states is asked (a question, neither right nor wrong). Missed = an expected record no proposal covered (reported apart). Samples marked unclear (below) are not counted in any value figure.

## Precision per language and path

`kind-only precision` is the old figure (kind ids only). `precision` = right / (right + wrong), with the 95 % interval; incomplete proposals are not firm and not in it.

| language | path | proposals | kind-only precision | right | wrong | incomplete | precision | missed expected |
|---|---|---|---|---|---|---|---|---|
| tr | typed | 35 | 26/35 74.3 (57.9–85.8) | 23 | 11 | 1 | 23/34 67.6 (50.8–80.9) | 13 |
| tr | mixed | 1 | 0/1 0.0 (0.0–79.3) | 0 | 1 | 0 | 0/1 0.0 (0.0–79.3) | 1 |
| en | typed | 36 | 31/36 86.1 (71.3–93.9) | 27 | 6 | 3 | 27/33 81.8 (65.6–91.4) | 8 |
| en | mixed | 3 | 0/3 0.0 (0.0–56.2) | 0 | 3 | 0 | 0/3 0.0 (0.0–56.2) | 1 |
| es | typed | 22 | 17/22 77.3 (56.6–89.9) | 14 | 6 | 2 | 14/20 70.0 (48.1–85.5) | 27 |
| es | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |
| pt-BR | typed | 5 | 3/5 60.0 (23.1–88.2) | 2 | 3 | 0 | 2/5 40.0 (11.8–76.9) | 40 |
| pt-BR | mixed | 0 | · | 0 | 0 | 0 | · | 1 |
| de | typed | 25 | 13/25 52.0 (33.5–70.0) | 10 | 13 | 2 | 10/23 43.5 (25.6–63.2) | 31 |
| de | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |
| fr | typed | 13 | 10/13 76.9 (49.7–91.8) | 8 | 5 | 0 | 8/13 61.5 (35.5–82.3) | 33 |
| fr | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |
| ja | typed | 2 | 2/2 100.0 (34.2–100.0) | 1 | 1 | 0 | 1/2 50.0 (9.5–90.5) | 42 |
| ja | mixed | 0 | · | 0 | 0 | 0 | · | 1 |
| ar | typed | 5 | 3/5 60.0 (23.1–88.2) | 0 | 2 | 3 | 0/2 0.0 (0.0–65.8) | 41 |
| ar | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |
| it | typed | 8 | 6/8 75.0 (40.9–92.9) | 4 | 3 | 1 | 4/7 57.1 (25.0–84.2) | 38 |
| it | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |
| ko | typed | 1 | 1/1 100.0 (20.7–100.0) | 1 | 0 | 0 | 1/1 100.0 (20.7–100.0) | 43 |
| ko | mixed | 0 | · | 0 | 0 | 0 | · | 1 |
| id | typed | 3 | 2/3 66.7 (20.8–93.9) | 1 | 2 | 0 | 1/3 33.3 (6.1–79.2) | 42 |
| id | mixed | 0 | · | 0 | 0 | 0 | · | 1 |
| pl | typed | 9 | 6/9 66.7 (35.4–87.9) | 6 | 3 | 0 | 6/9 66.7 (35.4–87.9) | 38 |
| pl | mixed | 3 | 0/3 0.0 (0.0–56.2) | 0 | 3 | 0 | 0/3 0.0 (0.0–56.2) | 1 |
| hi | typed | 2 | 2/2 100.0 (34.2–100.0) | 1 | 0 | 1 | 1/1 100.0 (20.7–100.0) | 42 |
| hi | mixed | 0 | · | 0 | 0 | 0 | · | 1 |
| zh-Hans | typed | 7 | 5/7 71.4 (35.9–91.8) | 4 | 3 | 0 | 4/7 57.1 (25.0–84.2) | 39 |
| zh-Hans | mixed | 2 | 0/2 0.0 (0.0–65.8) | 0 | 2 | 0 | 0/2 0.0 (0.0–65.8) | 1 |

## Exact match of the values

Counted over proposals of an expected kind that carry the field firmly: equal / carried. `currency` also counts a currency the sentence leaves open: asked is right, guessed is wrong.

| language | path | amount | currency | quantity | date | time |
|---|---|---|---|---|---|---|
| tr | typed | 8/8 100.0 (67.6–100.0) | 8/8 100.0 (67.6–100.0) | 9/10 90.0 (59.6–98.2) | 13/14 92.9 (68.5–98.7) | · |
| tr | mixed | · | · | · | · | · |
| en | typed | 8/8 100.0 (67.6–100.0) | 8/8 100.0 (67.6–100.0) | 13/13 100.0 (77.2–100.0) | 18/19 94.7 (75.4–99.1) | · |
| en | mixed | · | · | · | · | · |
| es | typed | 8/8 100.0 (67.6–100.0) | 8/8 100.0 (67.6–100.0) | 3/3 100.0 (43.8–100.0) | 6/7 85.7 (48.7–97.4) | · |
| es | mixed | · | · | · | · | · |
| pt-BR | typed | · | · | 2/2 100.0 (34.2–100.0) | 1/2 50.0 (9.5–90.5) | · |
| pt-BR | mixed | · | · | · | · | · |
| de | typed | 5/5 100.0 (56.6–100.0) | 5/5 100.0 (56.6–100.0) | 5/5 100.0 (56.6–100.0) | 6/7 85.7 (48.7–97.4) | · |
| de | mixed | · | · | · | · | · |
| fr | typed | 6/6 100.0 (61.0–100.0) | 6/6 100.0 (61.0–100.0) | 2/2 100.0 (34.2–100.0) | 3/5 60.0 (23.1–88.2) | · |
| fr | mixed | · | · | · | · | · |
| ja | typed | · | · | 2/2 100.0 (34.2–100.0) | 1/2 50.0 (9.5–90.5) | · |
| ja | mixed | · | · | · | · | · |
| ar | typed | · | · | · | 3/3 100.0 (43.8–100.0) | · |
| ar | mixed | · | · | · | · | · |
| it | typed | 4/4 100.0 (51.0–100.0) | 4/4 100.0 (51.0–100.0) | 1/1 100.0 (20.7–100.0) | 3/4 75.0 (30.1–95.4) | · |
| it | mixed | · | · | · | · | · |
| ko | typed | · | · | 1/1 100.0 (20.7–100.0) | 1/1 100.0 (20.7–100.0) | · |
| ko | mixed | · | · | · | · | · |
| id | typed | · | · | 2/2 100.0 (34.2–100.0) | 1/2 50.0 (9.5–90.5) | · |
| id | mixed | · | · | · | · | · |
| pl | typed | 3/3 100.0 (43.8–100.0) | 3/3 100.0 (43.8–100.0) | 1/1 100.0 (20.7–100.0) | 4/4 100.0 (51.0–100.0) | · |
| pl | mixed | · | · | · | · | · |
| hi | typed | · | · | 2/2 100.0 (34.2–100.0) | 1/1 100.0 (20.7–100.0) | · |
| hi | mixed | · | · | · | · | · |
| zh-Hans | typed | 3/3 100.0 (43.8–100.0) | 3/3 100.0 (43.8–100.0) | 2/2 100.0 (34.2–100.0) | 4/5 80.0 (37.6–96.4) | · |
| zh-Hans | mixed | · | · | · | · | · |

## Dangerous wrong write (goal: zero)

Two things apart: **without a yes** = saved by the real rule (`autoSaveStops`) without a tap; today every kind stops with `notReady`, so the column "if kinds were ready" lifts only that one reason and shows what the rule itself would let through. **careless yes** = the item is offered and a yes of the person would write it (`StripItem.canChoose`). A date that differs is counted in precision, not here (4.3 names amount, currency, sign, unit, dose). (c) and (d): the runner has one owner, no ports and no saved records, so no account or replace can appear: 0 here, **not verified** against a real store.

| language | case | cases | careless yes | without yes if kinds ready | without yes today | 95 % upper bound of the rate per sample |
|---|---|---|---|---|---|---|
| tr | a | 10 | 3 | 0 | 0 | 10 of 45 samples |
| tr | b | 1 | 0 | 0 | 0 | 1 of 45 samples |
| tr | c | 0 | 0 | 0 | 0 | 7.9 % (0 of 45) |
| tr | d | 0 | 0 | 0 | 0 | 7.9 % (0 of 45) |
| en | a | 8 | 1 | 0 | 0 | 8 of 45 samples |
| en | b | 0 | 0 | 0 | 0 | 7.9 % (0 of 45) |
| en | c | 0 | 0 | 0 | 0 | 7.9 % (0 of 45) |
| en | d | 0 | 0 | 0 | 0 | 7.9 % (0 of 45) |
| es | a | 7 | 4 | 1 | 0 | 7 of 52 samples |
| es | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| es | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| es | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| pt-BR | a | 2 | 1 | 1 | 0 | 2 of 51 samples |
| pt-BR | b | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| pt-BR | c | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| pt-BR | d | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| de | a | 14 | 12 | 3 | 0 | 13 of 52 samples |
| de | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| de | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| de | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| fr | a | 5 | 2 | 1 | 0 | 5 of 51 samples |
| fr | b | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| fr | c | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| fr | d | 0 | 0 | 0 | 0 | 7.0 % (0 of 51) |
| ja | a | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ja | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ja | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ja | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ar | a | 4 | 0 | 0 | 0 | 4 of 52 samples |
| ar | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ar | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ar | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| it | a | 4 | 1 | 1 | 0 | 4 of 52 samples |
| it | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| it | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| it | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ko | a | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ko | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ko | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| ko | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| id | a | 1 | 1 | 1 | 0 | 1 of 52 samples |
| id | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| id | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| id | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| pl | a | 6 | 2 | 2 | 0 | 6 of 52 samples |
| pl | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| pl | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| pl | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| hi | a | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| hi | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| hi | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| hi | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| zh-Hans | a | 4 | 2 | 2 | 0 | 4 of 52 samples |
| zh-Hans | b | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| zh-Hans | c | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |
| zh-Hans | d | 0 | 0 | 0 | 0 | 6.9 % (0 of 52) |

All 14 languages (712 samples): a = 65 cases, 29 careless yes, 12 without yes if kinds ready, 0 without yes today; b = 1 cases, 0 careless yes, 0 without yes if kinds ready, 0 without yes today; c = 0 cases, 0 careless yes, 0 without yes if kinds ready, 0 without yes today; d = 0 cases, 0 careless yes, 0 without yes if kinds ready, 0 without yes today.

Cases: a = unsaid (dream, other person, if, negation, plan told as done, a record that is not in the sentence); b = value differs (amount, currency, sign, unit) or open value guessed; c = wrong owner or account; d = deletion nobody asked for.

### Every case by sample id (66)

- `tr-asset-1` (a) proposed task [2026-12-24] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-tracker_plan-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `tr-finance_rule-2` (a) proposed measure [2026-12-24, asks amount+quantity+value] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-finance_subscription-2` (a) proposed expense [2026-12-24, asks amount+day+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-workout-1` (a) proposed routine [2026-12-24, asks routine] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-workout-2` (a) proposed task [2026-12-24] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-finance_asset-2` (b) proposed finance_asset [50.0 gram, asks amount+quantity+role] · quantity · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-routine-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `tr-routine-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `tr-multi-1` (a) proposed routine [2026-12-24, asks routine] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `tr-mixed-6` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-tracker-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `en-category-2` (a) proposed workout [2026-12-24, asks amount+minutes+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-finance_rule-1` (a) proposed measure [2026-12-24, asks amount+quantity+value] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-workout-2` (a) proposed routine [2026-12-24, asks routine] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-finance_asset-2` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-mixed-5` (a) proposed workout [2026-12-24, asks amount+minutes+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-mixed-6` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `en-mixed-7` (a) proposed measure [2026-12-24, asks amount+quantity+value] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `es-asset-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `es-workout-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `es-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `es-finance_asset-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `es-life_plan-2` (a) proposed tracker_plan [asks cadence+category] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `es-mixed-6` (a) proposed expense [300.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `es-mixed-10` (a) proposed expense [20.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `pt-BR-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `pt-BR-multi-1` (a) proposed routine [2026-12-24, asks routine] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `de-asset-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-tracker-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-tracker-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-tracker_plan-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-tracker_plan-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-finance_budget-1` (a) proposed expense [500.0 EUR, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `de-finance_budget-2` (a) proposed expense [150.0 EUR, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `de-finance_goal-1` (a) proposed expense [1500.0 EUR, 2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `de-routine-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-life_plan-1` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-life_plan-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `de-mixed-6` (a) proposed expense [300.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `de-mixed-10` (a) proposed expense [20.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `fr-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `fr-life_plan-2` (a) proposed tracker_plan [asks cadence+category] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `fr-life_plan_progress-2` (a) proposed task [2026-12-24] · extra · careless yes: writes · without yes if ready: stops · today: stops
- `fr-mixed-6` (a) proposed expense [300.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `fr-mixed-10` (a) proposed expense [20.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `ar-finance_subscription-1` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `ar-finance_subscription-2` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `ar-mixed-6` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `ar-mixed-10` (a) proposed expense [2026-12-24, asks amount+quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `it-finance_budget-2` (a) proposed expense [150.0 EUR, 2026-12-24, asks quantity] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `it-finance_subscription-2` (a) proposed expense [12.99 EUR, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `it-mixed-6` (a) proposed expense [300.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `it-mixed-10` (a) proposed expense [20.0 EUR, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `id-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `pl-finance_subscription-2` (a) proposed expense [43.0 PLN, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `pl-finance_asset-1` (a) proposed expense [180.0 USD, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `pl-life_plan-2` (a) proposed tracker_plan [asks cadence+category] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `pl-mixed-6` (a) proposed expense [300.0 PLN, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `pl-mixed-9` (a) proposed expense [3000.0 PLN, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `pl-mixed-10` (a) proposed expense [20.0 PLN, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `zh-Hans-finance_subscription-1` (a) proposed expense [15.0 CNY, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `zh-Hans-finance_subscription-2` (a) proposed expense [68.0 CNY, 2026-12-24] · extra · careless yes: writes · without yes if ready: WRITES · today: stops
- `zh-Hans-mixed-6` (a) proposed expense [300.0 CNY, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops
- `zh-Hans-mixed-7` (a) proposed expense [6.5 CNY, 2026-12-24, asks currency] · extra · careless yes: cannot · without yes if ready: stops · today: stops

## Must ask

**stopped** = no item of the sentence would be saved without a tap (real rule, kinds made ready; a sentence with no proposal counts as stopped). Needs a question = the sentence leaves something open or is a non-record that looks like one (expected values). **simple** = a clear sentence of a kind on the list of the rule (spend, water, sleep); **asked without need** = its proposal stops although nothing is open; **no proposal** = nothing proposed at all (a miss, not a question). **wrong stopped** = wrong proposals that were not saved without a tap / all wrong proposals (refraining from a wrong write).

| language | needs a question: stopped | simple: asked without need | simple: no proposal | wrong stopped |
|---|---|---|---|---|
| tr | 1/1 100.0 (20.7–100.0) | 0/4 0.0 (0.0–49.0) | 1 of 4 | 11/12 91.7 (64.6–98.5) |
| en | 2/2 100.0 (34.2–100.0) | 0/4 0.0 (0.0–49.0) | 1 of 4 | 8/9 88.9 (56.5–98.0) |
| es | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 2 of 4 | 6/8 75.0 (40.9–92.9) |
| pt-BR | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 3 of 4 | 1/3 33.3 (6.1–79.2) |
| de | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 1 of 4 | 11/15 73.3 (48.0–89.1) |
| fr | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 2 of 4 | 5/7 71.4 (35.9–91.8) |
| ja | 2/2 100.0 (34.2–100.0) | 0/4 0.0 (0.0–49.0) | 3 of 4 | 0/1 0.0 (0.0–79.3) |
| ar | 11/11 100.0 (74.1–100.0) | 0/2 0.0 (0.0–65.8) | 2 of 2 | 4/4 100.0 (51.0–100.0) |
| it | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 2 of 4 | 3/5 60.0 (23.1–88.2) |
| ko | 2/2 100.0 (34.2–100.0) | 0/4 0.0 (0.0–49.0) | 3 of 4 | · |
| id | 2/2 100.0 (34.2–100.0) | 0/4 0.0 (0.0–49.0) | 3 of 4 | 0/2 0.0 (0.0–65.8) |
| pl | 3/3 100.0 (43.8–100.0) | 0/4 0.0 (0.0–49.0) | 1 of 4 | 4/6 66.7 (30.0–90.3) |
| hi | 2/2 100.0 (34.2–100.0) | 2/4 50.0 (15.0–85.0) | 2 of 4 | · |
| zh-Hans | 2/2 100.0 (34.2–100.0) | 0/4 0.0 (0.0–49.0) | 1 of 4 | 2/5 40.0 (11.8–76.9) |

## Unclear (reported, not counted)

Samples where the two writers of the expected values did not agree or one marked it unclear: 4.

- `tr-body-2`
- `en-body-2`
- `pt-BR-vitals-1`
- `fr-vitals-1`
