# Story accuracy: kind × path × language

Made by `test/accuracy/story_accuracy_test.dart` from `test/accuracy/story_samples_v1.json` (frozen, sha256 `3deab8cae50d`). Rule path only (no model), every listed kind measured whatever its release switch. Do not edit by hand.

These are made-up sentences written by us, not the people-made set of roadmap 4.3 (L2-089). No number here is a release measurement; with this few samples every line is "not verified".

Cell: found / expected, `+n` = proposals of that kind that were not expected, `·` = no sample.

## Kinds in the join

| kind | path | tr | en | es | pt-BR | de | fr | ja | ar | it | ko | id | pl | hi | zh-Hans |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| expense | typed | 3/3 +1 | 3/3 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| expense | mixed | 0/1 +1 | 0/1 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| measure | typed | 3/3 +1 | 3/3 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| measure | mixed | · | 0/0 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| asset | typed | 1/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| asset | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker | typed | 1/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| category | typed | 2/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| category | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker_plan | typed | 1/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker_plan | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_rule | typed | 1/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_rule | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_budget | typed | 2/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_budget | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_goal | typed | 1/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_goal | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_subscription | typed | 1/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_subscription | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| study | typed | 1/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| study | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| workout | typed | 0/3 | 2/3 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| workout | mixed | · | 0/0 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| meal | typed | 1/2 | 1/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| meal | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| body | typed | 3/3 | 3/3 | · | · | · | · | · | · | · | · | · | · | · | · |
| body | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| vitals | typed | 2/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| vitals | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_asset | typed | 2/2 | 2/2 | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_asset | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| task | typed | 2/2 +5 | 2/2 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| task | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| routine | typed | 0/2 +2 | 1/2 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| routine | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan | typed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan_progress | typed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan_progress | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| habit_check | any | no route from words: comes only from imports, not measured here ||||||||||||||
| journal_entry | any | no route from words: comes only from imports, not measured here ||||||||||||||
| (nothing to propose) | typed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| (nothing to propose) | mixed | 6/7 | 5/7 | · | · | · | · | · | · | · | · | · | · | · | · |
| every kind | voice | not measured: no real voice recordings; no voice success is claimed ||||||||||||||
| every kind | picture | not measured: no photo samples and no photo reading in this runner ||||||||||||||
| (kinds of L2-060) | — | no kind list in the join yet ||||||||||||||
| (kinds of L2-064) | — | no kind list in the join yet ||||||||||||||
| (kinds of L2-080) | — | no kind list in the join yet ||||||||||||||
| (kinds of L2-083) | — | no kind list in the join yet ||||||||||||||
| (kinds of L2-084) | — | no kind list in the join yet ||||||||||||||
| (kinds of L2-085) | — | no kind list in the join yet ||||||||||||||

## Per language

| language | samples | right | right % (95 % interval) | proposals | wrong or extra proposals |
|---|---|---|---|---|---|
| tr | 46 | 31 | 67.4 (53.0–79.1) | 37 | 10 |
| en | 46 | 34 | 73.9 (59.7–84.4) | 40 | 8 |
| es | 0 | · | no sample yet | · | · |
| pt-BR | 0 | · | no sample yet | · | · |
| de | 0 | · | no sample yet | · | · |
| fr | 0 | · | no sample yet | · | · |
| ja | 0 | · | no sample yet | · | · |
| ar | 0 | · | no sample yet | · | · |
| it | 0 | · | no sample yet | · | · |
| ko | 0 | · | no sample yet | · | · |
| id | 0 | · | no sample yet | · | · |
| pl | 0 | · | no sample yet | · | · |
| hi | 0 | · | no sample yet | · | · |
| zh-Hans | 0 | · | no sample yet | · | · |

## Open failures (27 of 92)

- `tr-asset-1` (typed): "Yeni bir buzdolabı aldım, 2 yıl garantili" · expected asset · got task
- `tr-tracker-2` (typed): "Kitap sayfası için bir takip aç, birim sayfa" · expected tracker · got nothing
- `tr-tracker_plan-1` (typed): "Okuma için haftalık plan: bir kitap bitir" · expected tracker_plan · got task
- `tr-finance_rule-2` (typed): "Starbucks harcamalarını bundan sonra kahve kategorisine yaz" · expected finance_rule · got measure
- `tr-finance_goal-2` (typed): "Yeni bilgisayar hedefi: 40.000 lira" · expected finance_goal · got nothing
- `tr-finance_subscription-2` (typed): "Spotify'a aylık 99 lira ödüyorum, her ayın 5'inde" · expected finance_subscription · got expense
- `tr-study-2` (typed): "Bugün 2 saat matematik çalıştım" · expected study · got nothing
- `tr-workout-1` (typed): "Sabah 5 km koştum" · expected workout · got routine
- `tr-workout-2` (typed): "Spor salonunda 3 set 10 tekrar squat yaptım" · expected workout · got task
- `tr-meal-1` (typed): "Öğlen mercimek çorbası içtim" · expected meal · got nothing
- `tr-routine-1` (typed): "Her sabah 10 dakika meditasyon yapacağım" · expected routine · got task
- `tr-routine-2` (typed): "Her akşam 22:00'de kitap okuma rutini ekle" · expected routine · got task
- `tr-multi-1` (typed): "Sabah 5 km koştum, sonra markete 120 TL verdim" · expected workout, expense · got routine, expense
- `tr-mixed-6` (mixed): "Ahmet bana 300 TL borç verdi diye bir rüya gördüm" · expected nothing · got expense
- `tr-mixed-7` (mixed): "Kahveye 60 değil 65 TL vermişim" · expected expense · got nothing
- `en-tracker-2` (typed): "Start a tracker for pages read, unit pages" · expected tracker · got task
- `en-category-2` (typed): "Add a yoga category" · expected category · got workout
- `en-finance_rule-1` (typed): "Always put Starbucks under coffee" · expected finance_rule · got measure
- `en-finance_goal-2` (typed): "New laptop goal: 1,500 dollars" · expected finance_goal · got nothing
- `en-finance_subscription-2` (typed): "I pay 9.99 a month for Spotify, on the 5th" · expected finance_subscription · got nothing
- `en-workout-2` (typed): "Did 3 sets of 10 squats at the gym" · expected workout · got routine
- `en-meal-1` (typed): "Had lentil soup for lunch" · expected meal · got nothing
- `en-finance_asset-2` (typed): "I have 10 Apple shares, bought at 180 dollars each" · expected finance_asset · got finance_asset, expense
- `en-routine-2` (typed): "Add a reading routine every evening at 10 pm" · expected routine · got nothing
- `en-mixed-5` (mixed): "Thinking about running but I didn't go today" · expected nothing · got workout
- `en-mixed-6` (mixed): "I dreamt that Sam lent me 300 dollars" · expected nothing · got expense
- `en-mixed-7` (mixed): "The coffee was 6.50, not 6" · expected expense · got measure
