# Base measurement of the rule path (Turkish and English)

What the quick entry makes of a typed sentence with rules alone: offline, no
AI request, no key, no cost.

**Goal:** at least 98 % of the records made are right. **State: met on
`fresh9` (98.6 %, 204 of 207), measured once on the frozen rules of
`142de8d5b`.** That figure belongs to those rules, not to today's: they were
changed afterwards (see "Amounts read to their end") and `fresh9` has been read.
The set before it (`fresh8`) had 97.4 % (223 of 229), the one
before that (`fresh7`) 93.7 % (209 of 223).

How sure that is: one set of about 210 to 230 records says the share only within
a range. With 95 % confidence the true share lies between 95.8 and 99.5 % after
`fresh9`, between 94.4 and 98.8 % after `fresh8`. A single set of this size does
not prove "never below 98 %"; it shows that the goal is reached on it.

## Words

- **Precision:** of the records made (card ready to approve, nothing asked),
  the share that is right in kind, amount, currency and day.
- **Unclear:** of the records said, the share the app asks about.
- **Missed:** of the records said, the share the app does not see.
- A record that is made but wrong counts against precision only.

## Sentences

`test/fixtures/capture/base_measurement.json`, 2,911 sentences, each with the
records it holds, `ask` or `none`. Clock: Monday 2026-12-14, 12:00.

| part | sentences | what it is |
|---|---|---|
| `first` | 214 | the 217 examples of the Rust corpus (3 are the same text in another mode) |
| `later` | 59 | examples added to that corpus afterwards |
| `fresh1` | 160 | new, unseen until the first repair was frozen |
| `fresh2` | 195 | new, unseen until the second |
| `fresh3` | 300 | new, unseen until the third |
| `fresh4` | 296 | new, unseen until the fourth |
| `fresh5` | 393 | new, unseen until the fifth; measured again afterwards (229 of 238, 230 of 239, now 249 of 258; its floor test measures it on every run) and three of its causes read once, so no longer unread |
| `fresh6` | 385 | new, written and labelled apart; **unread, no repair used it** |
| `fresh7` | 335 | new, unseen until its one measurement; then read and used for a repair |
| `fresh8` | 294 | new, unseen until its one measurement; then read and used for a repair |
| `fresh9` | 280 | new, unseen until its one measurement; its three wrong records were then read and used for a repair |

Every sentence was labelled twice, without sight of the rules or of the other
labels. The readers were our own (AI sessions), no outside person took part.
For `first` and `later` 12 differences were settled by a third reader; for
`fresh1` to `fresh5` there were none, for `fresh6` one, settled by the written
rule (in doubt: ask). `fresh6` was written by a helper that saw no rule and no
cause; 15 near repeats were dropped and the 385 sentences were frozen before
the one measurement. Author and readers used the same written label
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

`fresh7` to `fresh9` were made the same way: a helper that knew only the label
rules wrote 420 sentences for `fresh8` and `fresh9` each, near repeats of any
earlier sentence were dropped (three of four words the same, numbers aside),
a second reader labelled the rest blind (no difference in `fresh8`, one in
`fresh9`, settled by "in doubt: ask"), and the part entered the history alone,
before its one measurement.

## The last three unseen sets, side by side

| set | records made | right | precision | range (95 %) | unclear | missed | needless questions |
|---|---|---|---|---|---|---|---|
| `fresh7` | 223 | 209 | 93.7 % | 89.7 to 96.2 % | 12.5 % | 12.5 % | 3 |
| `fresh8` | 229 | 223 | 97.4 % | 94.4 to 98.8 % | 7.8 % | 3.9 % | 1 |
| `fresh9` | 207 | 204 | **98.6 %** | 95.8 to 99.5 % | 8.1 % | 4.7 % | 1 |

`fresh9` by language: Turkish 95 of 96, English 109 of 111. By kind: expense 79
of 80, caffeine 14 of 15, steps 13 of 14, all others without a wrong record.

What was wrong in `fresh9` and offered as ready with those rules (today asked):

- a habit of another person ("a neighbour's child walks so many steps a day"): 1
- a number of cups said apart from the drink: 1
- money paid out to the person by a shop, without "me": 1

Not wrong, but asked (19) or not seen (11): a day of the week with little else
said, two records in one sentence, a duration in an unusual form ("hour and a
half", "1h 10m", "7 and a quarter hours"), a clock time beside a count.

## Before and after

| part | made | right | precision | unclear | missed |
|---|---|---|---|---|---|
| `first` before | 61 | 34 | 55.7 % | 4.1 % | 35.6 % |
| `first` after | 66 | 66 | 100 % | 5.5 % | 4.1 % |
| `later` before | 23 | 5 | 21.7 % | 0 % | 48.1 % |
| `later` after | 27 | 27 | 100 % | 0 % | 0 % |
| **`fresh5` before** | 226 | 155 | **68.6 %** | 14.0 % | 33.2 % |
| **`fresh5` after, unread** | 239 | 230 | **96.2 %** | 24.5 % | 11.9 % |
| `fresh5` now | 258 | 249 | 96.5 % | 19.4 % | 11.9 % |
| **`fresh6`, measured once** | 263 | 250 | **95.1 %** | 13.8 % | 6.3 % |

The "after" rows are the state after the first repair. The counts of today
(`first`: 68 right, 2 unclear) stand in the test.

`fresh6` by language: Turkish 93.1 %, English 97.0 %. Weakest kind: caffeine,
72.7 % (16 of 22); expense 94.8 %. Its wrong records are not read.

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
`fresh5`: its wrong records were not used, only three of its causes were read
once. Sentences that repeat an earlier text word for word (five in `fresh2`,
four in `fresh4`, seven in `fresh5`) are left out of the fixture. Five rounds
stayed between 93.8 and 97.6 %: repairs with new sentences do not lift the next
unseen part to the goal.

After the first measurement of `fresh5` a review narrowed one rule that had
deleted clear purchases. `fresh5` was measured a second time, totals only: 230
of 239. No repair was drawn from that second measurement.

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

The sentences of every part are Turkish and English. The rules of the other
twelve languages are held by unit tests, not by this measurement.

`fresh6` stays unread, so its causes are not listed. Repaired after `fresh5` was measured:
a weekday said in the past form ("salı günü 300 lira harcadım", "spent 40 on
Friday", 14 languages) is the last such day and stands on the card before it is
saved; "hem … hem de" with a number on both sides is two records; an
appointment's open day no longer opens the other records; a day before a bare
amount carries; a price right after a plan to buy is asked. Still open:

1. A day said in one part of the sentence and the amount in another is asked,
   unless the second part is a bare amount or the day stands alone.
2. A travel or talk word outside the list next to a gym and a duration is
   asked, not read; sports outside the word list are missed.
3. Pounds sterling is not a currency of the app yet; two records without a
   separator are missed.
4. A question word of Turkish ("mi") in another language is still taken as a
   question before these rules are asked.

Each round found new wordings: lists of words reached the goal on the ninth set,
but each new set still holds a few sentences they have not met.

## Amounts read to their end

A number that is read only in part must not become an amount. When digits, a
smaller unit, a fraction word, a second number, a price per piece, a discount or
a correction stands beside the value and is not understood, the app asks. This
holds for every kind of record, on the story card and in the quick entry
(`lib/domain/compute/quick_capture_whole.dart`; examples in
`test/application/story/whole_amount_test.dart`).

On the sets known by now no record became wrong by it, and the few that were
wrong in `later`, `fresh2` and `fresh9` are asked or right. The price: `fresh5`
and `fresh6` have one right record less, `fresh9` two questions more.

### A new unseen set of amounts, measured once

`test/fixtures/capture/amount_measurement_1.json`: 220 sentences (113 Turkish,
107 English; 188 records, 25 to ask, 15 with nothing to log) with amounts in the
ways people write and say them. A helper that saw neither the rules nor their
tests wrote 280; a script dropped 60 near repeats; a second reader labelled the
rest blind, without a difference. Both are AI sessions of ours working with the
same label rules, so the labels agree more than two people's would. The set
entered the history before its one measurement, on the frozen rules `581738061`.
Kind, amount and unit count, the day does not. An amount shown on a card counts
as made even when the card still asks for something else, so these figures are
stricter than those of the older sets and not comparable with them. Minutes on a
routine card count as the activity's; that was settled before the measurement.

| | right of made | wrong and offered | clear ones asked | missed | sentences with a question |
|---|---|---|---|---|---|
| story card | 102 of 121 (84.3 %) | 19 | 34 of 188 (18.1 %) | 37 of 188 (19.7 %) | 55 of 220 |
| quick entry | 111 of 128 (86.7 %) | 17 | 28 of 188 (14.9 %) | 36 of 188 (19.1 %) | 47 of 220 |

**The goal of 98 % is not reached on this set.** What was wrong, card / quick
entry:

- another number than the one meant: 5 / 3 (a correction with two words, a
  fraction in front of its unit, a thousand written with a space, a plan beside
  what was done)
- should have been asked: 2 / 2
- nothing to log, a price only seen: 1 / 1
- pounds of weight read as money: 2 / 2
- the right number as another kind: 9 / 9 (a subscription as an expense 6 / 8,
  minutes without the activity 3 / 0, income as an expense 0 / 1)

The rules were not changed after this measurement. The sentences that went wrong
have been read, so the set is a known one for every later change.

### A second unseen set, after the repairs

The causes above were repaired in three steps: what is corrected, planned, only
seen or read in part is asked; a payment that comes back is shown as a
subscription first, with the one payment behind "Other reading" (the quick
entry, which has no subscription, asks); the time of a workout is read in words
and behind its comma. On the first set, now a known one, the card then has 127
of 127 made right (26 asked, 35 missed) and the quick entry 115 of 116 (36
asked, 36 missed).

`test/fixtures/capture/amount_measurement_2.json`: 220 new sentences (110
Turkish, 110 English; 200 records, 20 to ask, 20 with nothing to log), written
and labelled by a helper that was told to open no file of the project. It is an
AI session of ours, and this time **no second reader labelled the set**. It
entered the history before its one measurement, on the frozen rules
`fe5b9d76d`, and is counted the same way as the first.

| | right of made | wrong and offered | clear ones asked | missed | sentences with a question |
|---|---|---|---|---|---|
| story card | 151 of 154 (98.1 %) | 3 | 24 of 200 (12.0 %) | 23 of 200 (11.5 %) | 36 of 220 |
| quick entry | 129 of 133 (97.0 %) | 4 | 33 of 200 (16.5 %) | 34 of 200 (17.0 %) | 44 of 220 |

The goal (98 % right, at most 12 % of the clear ones asked) is just reached on
the story card and **not reached in the quick entry**. Seven of the 220
sentences turned out to be word for word in an older known set; without them the
card has 146 of 149 (98.0 %) and asks about 24 of 195 (12.3 %). One set of this
size says the share only within a range: 94.4 to 99.3 % for the card.

What was wrong:

- card: a price that others name for a subscription not yet taken, an invoice
  that was paid to the person read as an expense, an hour of lifting without its
  activity
- quick entry: the same invoice, and three subscriptions as an expense ("renewed"
  without the word subscription, and two paid into a named one)

The rules were not changed for these sentences. An independent reading of the
change found three other cases afterwards, which were repaired without looking at
the set: an amount of the next sentence given to a subscription, the day before
the comma lost, a payment that comes back offered as one expense where no
subscription is read. The figures above are those of the one measurement; the
floor test runs on the repaired rules.

### A third unseen set: the goal for the quick entry is not reached

`test/fixtures/capture/amount_measurement_3.json`: 214 sentences (191 records,
23 to ask, 17 with nothing to log). A helper that was told to open no file wrote
280; a script dropped 66 near repeats of older sets (three of four words the
same, numbers aside). Two further helpers labelled the texts alone and differed
from the writer on no sentence. All are AI sessions of ours; so full an
agreement says that they share one habit of labelling, not that the labels are
proven. The set was saved before the rules were changed and measured once
after the change, totals only; its sentences were not read.

| set 3 | right of made | wrong and offered | clear ones asked | missed |
|---|---|---|---|---|
| quick entry, before | 79 of 83 (95.2 %) | 4 | 25 of 191 (13.1 %) | 85 (44.5 %) |
| quick entry, after | 80 of 84 (95.2 %) | 4 | 25 of 191 (13.1 %) | 84 (44.0 %) |
| story card, before | 97 of 101 (96.0 %) | 4 | 22 of 191 (11.5 %) | 70 (36.6 %) |
| story card, after | 98 of 102 (96.1 %) | 4 | 22 of 191 (11.5 %) | 69 (36.1 %) |

**At least 98 % right and at most 12 % asked is not reached in the quick
entry.** The repairs did not carry over to new sentences. Much is missed on this
set: the quick entry has no body weight (weight is said often here), and many
wordings are unknown to the rules.

One cause of the questions is not a matter of words: the quick entry has no
subscription, so a payment that comes back is asked. Without the sentences that
hold a subscription it asks about 14 of 168 (8.3 %). To reach 12 % with them,
the quick entry needs a subscription it can offer.

What was repaired, on the known sets: "had two coffees at 3pm" (the clock time
is no second count), "took a 2 hour nap", "bi bardak su", "the car repair ended
up costing me 300 dollars", "arabaya 500 lira benzin koydum", "3 elbise sattım,
toplam 720 lira". Each is read only as a whole sentence of a closed shape
(`quick_capture_clear.dart`); with one word more ("komisyon toplam 30 lira",
"nearly ended up costing me") or another clause beside it no shape counts and
the text is read as if there were none (`captureReadWhole`, once for the whole
text, in quick entry and on the story card). A renewed membership and money on
an invoice, written alone, are asked, no longer offered as one expense. On the known sets 1 and 2 the quick
entry now has 118 of 118 and 134 of 135 right and asks about 36 of 188 and 32
of 200. "Üyeliğimi yeniledim, 480 lira ödedim" stays one expense: the base set
labels such a sentence as an expense, set 2 as a subscription.

### A subscription in the quick entry, and a fourth set in 14 languages

The quick entry now offers a subscription when a sentence tells its name, one
sum with its currency and its rhythm, and it asks about money that came in
instead of booking it as spent. Measured on the frozen rules `0048fe133`:

| quick entry | right of made | wrong and offered | clear ones asked | missed |
|---|---|---|---|---|
| set 1, before | 118 of 118 | 0 | 36 of 188 (19.1 %) | 34 |
| set 1, after | 126 of 126 | 0 | 28 of 188 (14.9 %) | 34 |
| set 2, before | 134 of 135 | 1 | 32 of 200 (16.0 %) | 33 |
| set 2, after | 140 of 141 (99.3 %) | 1 | 26 of 200 (13.0 %) | 33 |
| set 3, before | 80 of 84 | 4 | 25 of 191 (13.1 %) | 84 |
| set 3, after, unread | 84 of 88 (95.5 %) | 4 | 21 of 191 (11.0 %) | 84 |
| set 4, before | 47 of 69 (68.1 %) | 22 | 12 of 206 (5.8 %) | 129 |
| **set 4, after, unread** | **52 of 70 (74.3 %)** | 18 | 11 of 206 (5.3 %) | 129 (62.6 %) |

The story card did not change on any set; set 4 there: 53 of 68 right (77.9 %),
18 of 206 asked, 123 missed.

`test/fixtures/capture/amount_measurement_4.json`: 232 sentences (Turkish and
English 20 each, the other twelve languages 16 each; 206 records), written and
labelled by a helper that opened no file of the project, an AI session of ours.
No second reader and no native speaker checked the labels. It was saved before
the rules were changed and run once after it.

**The goal (98 % right, at most 12 % asked) is not reached**: on set 3 the
questions are low enough, the right ones are not; set 4 is far from it. Set 4 by
language, quick entry, right of made / missed of said: tr 13 of 13 / 3 of 19,
en 9 of 10 / 8 of 19, de 5 of 8 / 7, fr 3 of 4 / 9, es 3 of 6 / 7, it 4 of 6 / 8,
pt 3 of 3 / 11, pl 4 of 4 / 8, id 2 of 2 / 12, ja 1 of 1 / 13, ko 1 of 1 / 13,
zh 4 of 6 / 7, hi 0 of 0 / 14, ar 0 of 6 / 9 (each of 14).

Causes on set 4, by size:

1. Missed, 72 records: sport, coffee, weight, sleep, water and steps outside
   Turkish and English; the rules hold words for money there and little else.
2. Missed, 54 records: money, 26 spent, 16 received, 12 subscriptions, mostly
   in Japanese, Korean, Hindi and Indonesian (the sign or the word of the sum
   is known, the word beside it or the grouping of digits is not).
3. Wrong, 7: a payment that comes back offered as one expense. Repaired after
   the measurement: a named month or year is asked in every language.
4. Wrong, 5: the currency of a sum left open (Saudi riyal, Emirati dirham,
   Mexican peso).
5. Wrong, 6: an open "who paid whom", another person's purchase, a sale, a
   price taken for a number of cups.

With repair 3 the set, now a known one, has 52 of 63 right and 18 of 206 asked.

## A sum in words and the same sum in digits

"Paid my invoice six hundred dollars" and "paid my invoice 600 dollars" are the
same record. Sentences were written twice, once with every sum in digits and
once in words, and read by the quick entry and the story card
(`quick_capture_in_words.dart`, `capture_sum_in_words_test.dart`).

- Read as in digits: whole sentences from closed lists only (a paid bill, a
  dash before the sum, a visit that cost, a subscription with its period or
  its renewal). One word more, and the sentence is read as before.
- Everything else is never surer in words than in digits; where the two differ
  it is asked.

Numbers and what still differs: see the pull request of the change. The
labelled sets read the same before and after.

## The test that keeps the number

`test/domain/capture/base_measurement_test.dart` is red when precision of the
known sentences falls below 98 % (per language and per kind), when `fresh6`
falls below 271 of 280, `fresh5` below 283 of 285 or `fresh9` below 100 %,
when the app asks about more than 20 % of the records said in any part or in all of them together, or
when any part has fewer right records, more questions or more missed records
than measured. With the rules from before
the first repair 11 of its then 12 tests were red; that run was not repeated
for the tests of today. For `fresh6` it prints totals only, so that
the part stays unread.
