# Base measurement of the rule path (Turkish and English)

What the quick entry makes of a typed sentence with rules alone: offline, no
AI request, no key, no cost.

**Goal:** at least 98 % of the records made are right. **State: not reached.
On sentences the rules were not made with it is 96.2 %** (before: 68.6 %). On
the sentences the rules were repaired with it is 99.8 % (614 of 615), which says
little about new ones.

## Words

- **Precision:** of the records made (card ready to approve, nothing asked),
  the share that is right in kind, amount, currency and day.
- **Unclear:** of the records said, the share the app asks about.
- **Missed:** of the records said, the share the app does not see.
- A record that is made but wrong counts against precision only.

## Sentences

`test/fixtures/capture/base_measurement.json`, 1,617 sentences, each with the
records it holds, `ask` or `none`. Clock: Monday 2026-12-14, 12:00.

| part | sentences | what it is |
|---|---|---|
| `first` | 214 | the 217 examples of the Rust corpus (3 are the same text in another mode) |
| `later` | 59 | examples added to that corpus afterwards |
| `fresh1` | 160 | new, unseen until the first repair was frozen |
| `fresh2` | 195 | new, unseen until the second |
| `fresh3` | 300 | new, unseen until the third |
| `fresh4` | 296 | new, unseen until the fourth |
| `fresh5` | 393 | new, unseen until the fifth; **no repair used it** |

Every sentence was labelled twice, without sight of the rules or of the other
labels. The readers were our own (AI sessions), no outside person took part.
For `first` and `later` 12 differences were settled by a third reader; for the
fresh parts there were none. Author and readers used the same written label
rules, so the labels agree with each other more than two people would. No
example was changed after the first run. `fresh1` to `fresh4` entered the history
together, after the repairs, `fresh5` after the rules it was measured on. That
they were unseen rests on this description, not on the history.

"Unseen" is not "unlike": only exact repeats were left out. By the count of our
own (AI) review 15 sentences of `fresh5` differ from an earlier one only in
numbers or punctuation and 62 share most of their words with one. Without them
precision could be nearer 95 %.

A third of `first` and `later` (91 sentences) was held back during the first
repair. Its totals, not its sentences, were seen once before the rules were
frozen.

## Before and after

| part | made | right | precision | unclear | missed |
|---|---|---|---|---|---|
| `first` before | 61 | 34 | 55.7 % | 4.1 % | 35.6 % |
| `first` after | 66 | 66 | 100 % | 5.5 % | 4.1 % |
| `later` before | 23 | 5 | 21.7 % | 0 % | 48.1 % |
| `later` after | 27 | 27 | 100 % | 0 % | 0 % |
| **`fresh5` before** | 226 | 155 | **68.6 %** | 14.0 % | 33.2 % |
| **`fresh5` after, unread** | 239 | 230 | **96.2 %** | 24.5 % | 11.9 % |

On unseen sentences right records grew from 155 to 230 of 371, wrong ones fell
from 71 to 9 and missed ones from 123 to 44. "Unclear" grew from 52 to 91: the
app asks more often than before.

Each part when it was still unseen, on the rules frozen at that moment:

| part | right of made | precision | unclear | missed |
|---|---|---|---|---|
| held-back third | 32 of 34 | 94.1 % | 5.6 % | 5.6 % |
| `fresh1` | 80 of 82 | 97.6 % | 10.0 % | 15.5 % |
| `fresh2` | 105 of 110 | 95.5 % | 10.7 % | 7.6 % |
| `fresh3` | 136 of 145 | 93.8 % | 17.1 % | 10.9 % |
| `fresh4` | 134 of 139 | 96.4 % | 20.1 % | 9.8 % |
| `fresh5` | 229 of 238 | 96.2 % | 24.5 % | 12.1 % |

After each of them its wrong records were used for the next repair, except for
`fresh5`. Sentences that repeat an earlier text word for word (five in `fresh2`,
four in `fresh4`, seven in `fresh5`) are left out of the fixture. Five rounds
stayed between 93.8 and 97.6 %: repairs with new sentences do not lift the next
unseen part to the goal.

After the first measurement of `fresh5` a review narrowed one rule that had
deleted clear purchases. `fresh5` was measured a second time, totals only: 230
of 239. No repair was drawn from it.

### `fresh5` by language and kind (before → after)

| group | said | right | precision | unclear | missed |
|---|---|---|---|---|---|
| Turkish | 184 | 77 → 106 | 68.8 → 97.2 % | 29 → 48 | 58 → 28 |
| English | 187 | 78 → 124 | 68.4 → 95.4 % | 23 → 43 | 65 → 16 |
| expense | 128 | 88 → 89 | 64.2 → 96.7 % | 21 → 29 | 14 → 9 |
| income | 33 | 1 → 11 | 50.0 → 100 % | 8 → 19 | 2 → 1 |
| water | 33 | 8 → 22 | 100 → 100 % | 3 → 3 | 22 → 8 |
| sleep | 37 | 8 → 27 | 100 → 100 % | 4 → 7 | 25 → 3 |
| caffeine | 32 | 16 → 16 | 61.5 → 84.2 % | 1 → 9 | 10 → 5 |
| workout | 39 | 0 → 21 | none → 95.5 % | 2 → 7 | 37 → 10 |
| steps | 22 | 9 → 15 | 52.9 → 88.2 % | 5 → 6 | 3 → 1 |
| mood | 13 | 10 → 12 | 100 → 100 % | 0 → 0 | 3 → 1 |
| bill | 17 | 5 → 6 | 71.4 → 100 % | 8 → 10 | 0 → 1 |
| appointment | 17 | 10 → 11 | 90.9 → 100 % | 0 → 1 | 7 → 5 |

The groups are small: one sentence moves a kind by several points. Caffeine and
steps stay well below the goal; caffeine has no more right records than before,
only fewer wrong ones, and is asked more often.

## Wrong records the sets do not hold

Between the fourth and the fifth part our own (AI) review of the rules found
wrong records in no set: "1.250 lira 50 kuruş" read as 1.25, "made a payment of
$200" as income, "six or seven hours" as seven, "2 hours ago" as a duration,
"drove 30 minutes to the gym" as a workout; and clear entries that were lost
("içecek 45 TL", "Target $45"). They are repaired and kept in
`test/domain/capture/capture_wrong_record_test.dart`. It shows that the sets do
not cover everything: the numbers hold for sentences like these, no further.

## What the numbers leave out

- A record in another currency than the profile's counts as right when it is
  read right; the app does not save it (5 such labels in `fresh5`).
- A sentence labelled `ask` that the app does not understand at all is counted
  nowhere. It is no wrong record, but no question either.
- In a sentence with several records a wrong one can stand in for a missed one,
  so "missed" and "unclear" can be slightly too low. Precision is not touched.

## The Rust parser

`rust/crate/src/rule_parser` is a second set of rules that the app does not use.
On its own corpus (276 examples, fields instead of records) it reads 196 of 196
fields right and misses 1 of 197. It was developed on that corpus, so this is
no measurement of unseen sentences. It was not changed.

## Open causes

`fresh5` stays unread, so its causes are not listed; its wrong records are three
expenses, three cups, two step counts and one workout. Known from the other
parts and the reviews:

1. A past weekday ("cumartesi … harcadım", "on Friday I paid …") is always
   asked, by design. It is about half of the unclear ones in `fresh4`.
2. A day said in one part of the sentence and the amount in another is asked,
   unless the second part is a bare amount or the day stands alone.
3. A travel or talk word outside the list next to a gym and a duration can
   still read as a workout.
4. Pounds sterling is not a currency of the app yet; two records without a
   separator and sports outside the word list are missed.
5. A question word of Turkish ("mi") in another language is still taken as a
   question before these rules are asked.

Each round found new wordings: lists of words approach the goal but do not
hold it for sentences they have not met.

## The test that keeps the number

`test/domain/capture/base_measurement_test.dart` is red when precision of the
known sentences falls below 98 % (per language and per kind), when `fresh5`
falls below its measured precision, or when any part has fewer right records,
more questions or more missed records than measured. With the rules from before
this work 11 of its 12 tests are red. For `fresh5` it prints totals only, so that
the part stays unread.
