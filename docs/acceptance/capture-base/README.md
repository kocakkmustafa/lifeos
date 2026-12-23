# Base measurement of the rule path (Turkish and English)

What the quick entry makes of a typed sentence with rules alone: offline, no
AI request, no key, no cost.

**Goal:** at least 98 % of the records made are right. **State: not reached on
sentences no repair had used when they were measured (96.4 %).** On the
sentences the rules were repaired with it is 100 %, which says little about new ones.

## Words

- **Precision:** of the records made (card ready to approve, nothing asked),
  the share that is right in kind, amount, currency and day.
- **Unclear:** of the records said, the share the app asks about.
- **Missed:** of the records said, the share the app does not see.
- A record that is made but wrong counts against precision only.

## Sentences

`test/fixtures/capture/base_measurement.json`, 1,224 sentences, each with the
records it holds, `ask` or `none`. Clock: Monday 2026-12-14, 12:00.

| part | sentences | what it is |
|---|---|---|
| `first` | 214 | the 217 examples of the Rust corpus (3 are the same text in another mode) |
| `later` | 59 | examples added to that corpus afterwards |
| `fresh1` | 160 | new, unseen until the first repair was frozen |
| `fresh2` | 195 | new, unseen until the second |
| `fresh3` | 300 | new, unseen until the third |
| `fresh4` | 296 | new, unseen until the fourth; **no repair before it was measured used it** |

Every sentence was labelled twice, without sight of the rules or of the other
labels. The readers were our own (AI sessions), no outside person took part.
For `first` and `later` 12 differences were settled by a third reader; for the
fresh parts there were none. Author and readers used the same written label
rules, so the labels agree with each other more than two people would. No
example was changed after the first run. The fresh parts entered the history
together, after the repairs: that they were unseen, and in which order, rests
on this description, not on the history.

"Unseen" is not "unlike": only exact repeats were left out. By the
estimate of our own (AI) review about 59 sentences of `fresh4` share most of
their words with an earlier one, six differ only in numbers or punctuation. Without them precision
could be nearer 95 %.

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
| **`fresh4` before** | 128 | 70 | **54.7 %** | 12.0 % | 41.1 % |
| **`fresh4` after, unseen** | 137 | 132 | **96.4 %** | 20.3 % | 9.9 % |

"Unclear" grew on unseen sentences, from 23 to 39 of 192. Right records grew
from 70 to 132 and missed ones fell from 79 to 19.

Each part when it was still unseen, on the rules frozen at that moment:

| part | right of made | precision | unclear | missed |
|---|---|---|---|---|
| held-back third | 32 of 34 | 94.1 % | 5.6 % | 5.6 % |
| `fresh1` | 80 of 82 | 97.6 % | 10.0 % | 15.5 % |
| `fresh2` | 105 of 110 | 95.5 % | 10.7 % | 7.6 % |
| `fresh3` | 136 of 145 | 93.8 % | 17.1 % | 10.9 % |
| `fresh4` | 134 of 139 | 96.4 % | 20.1 % | 9.8 % |

After each of them its wrong records were used for the next repair, except for
`fresh4`. Four sentences of `fresh4` and five of `fresh2` repeat an earlier
text and are left out of the fixture, so its counts differ slightly.

### `fresh4` by language and kind (before → after)

| group | said | right | precision | unclear | missed |
|---|---|---|---|---|---|
| Turkish | 95 | 39 → 70 | 55.7 → 97.2 % | 8 → 17 | 36 → 7 |
| English | 97 | 31 → 62 | 53.4 → 95.4 % | 15 → 22 | 43 → 12 |
| expense | 56 | 31 → 36 | 41.3 → 90.0 % | 11 → 15 | 12 → 4 |
| income | 18 | 2 → 10 | 66.7 → 100 % | 4 → 7 | 2 → 1 |
| water | 20 | 2 → 15 | 100 → 100 % | 0 → 0 | 18 → 5 |
| sleep | 18 | 4 → 13 | 100 → 100 % | 1 → 3 | 13 → 2 |
| caffeine | 19 | 7 → 14 | 58.3 → 93.3 % | 1 → 3 | 6 → 1 |
| workout | 24 | 0 → 14 | none → 100 % | 0 → 4 | 24 → 6 |
| steps | 13 | 8 → 9 | 66.7 → 100 % | 3 → 4 | 0 → 0 |
| mood | 8 | 6 → 8 | 100 → 100 % | 0 → 0 | 2 → 0 |
| bill | 8 | 4 → 5 | 80.0 → 100 % | 3 → 3 | 0 → 0 |
| appointment | 8 | 6 → 8 | 66.7 → 100 % | 0 → 0 | 2 → 0 |

The groups are small: one sentence moves a kind by several points.

## After the measurement

Our own (AI) review of the rules then found wrong records the sets do not hold:
"1.250 lira 50 kuruş" read as 1.25, "made a payment of $200" as income, "six or seven
hours" as seven, "2 hours ago" as a duration, "drove 30 minutes to the gym" as
a workout; and clear entries that were lost ("içecek 45 TL", "Target $45").
They are repaired and kept in `test/domain/capture/capture_wrong_record_test.dart`.
No total above changed by it, `fresh4` included. It shows that the sets do not
cover everything: the numbers hold for sentences like these, no further.

One of the repaired sentences (an electric bill that "has to be paid") is close
to one in `fresh4`, and while these repairs were made a failing gate showed some
`fresh4` sentences to the author; the 96.4 % was measured before that.
From here on `fresh4` guards against steps back; a new claim about unseen
sentences needs a new set.

## What the numbers leave out

- A record in another currency than the profile's counts as right when it is
  read right; the app does not save it (8 in `fresh4`; without them precision
  is about 96.1 % at worst).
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

Wrong records in `fresh4`:

1. A price said without a verb, followed by a remark, reads as a purchase.
2. A plan in a form the list does not hold ("we need to buy … probably").
3. A vague past ("a while back") is taken as today.
4. "eight dollars fifty": the cents are lost.
5. "pazar kahvaltısında": the day hidden in another word is not seen.

Unclear, about half of it: a past weekday ("cumartesi … harcadım", "on Friday
I paid …") is always asked, by design. Next: a day said
in one part of the sentence and the amount in another.

Missed: pounds sterling (not a currency of the app yet), two records joined
without a separator, sports outside the word list.

Each round found new wordings: lists of words approach the goal but do not
hold it for sentences they have not met.

## The test that keeps the number

`test/domain/capture/base_measurement_test.dart` is red when precision of the
known sentences falls below 98 % (per language and per kind), when `fresh4`
falls below its measured precision, or when any part has fewer right records,
more questions or more missed records than measured. With the rules from before
this work 10 of its 11 tests are red.
