# Route set (L2-053)

`route_set_unseen.json`: 560 short messages, 40 in each of the 14 languages
(tr, en, de, es, fr, it, pt, pl, id, ar, hi, ja, ko, zh), each labelled with the
ordered list of what its clauses are: `record`, `question`, `plan`, `negation`,
`change`.

Written and labelled by one of our own AI sessions that had not seen the app's
code; no outside person took part. The file was committed unchanged before the
router was measured on it, and no rule was repaired with it before that one
measurement. Per language: 7 record, 6 question, 6 plan, 6 negation, 6 change
and 9 mixed messages, with words that mean a question, negation or plan in
another language.

## The one measurement (2026-12-23)

Router of branch `claude/l2-053` after its chat step, with the newest rule
path of L2-058 merged in; run once with
`test/domain/routing/route_set_measure_test.dart`. Right: the same results as
the labels. Asked: the record decision is right, another non-saving answer
for a non-record part. Wrong: a record part let through where the labels
have none, or a record lost.

| App language | right | asked | wrong |
|---|---|---|---|
| same as the message | 467 | 32 | 61 |
| foreign (tr, for tr messages en) | 430 | 36 | 94 |

Of the 61 wrong with the same language, 37 let a part on as a record where
the labels have none (the capture parser still reads it and drops what is not
a record; it is never saved without approval) and 24 lose a record. Weakest
languages: ar (11), ko (10), hi (9). These numbers are the floors of the test.
The set is now seen: a repair of the router needs a new unseen set.
