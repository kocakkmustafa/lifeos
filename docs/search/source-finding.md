# Finding the source of an answer: measured in every language (L2-105)

## What was measured

Does the record search bring the record that answers a question? Through `searchRecords`, as the search screen calls it, over the record table and the older money and sleep/water stores, words only (the meaning part is off), first five hits. All 17 language files of the app (14 languages and three variants).

Two made-up sets, 20 questions per language each, no person's data:

- **v1** (`test/core/search/source_finding_set_v1.json`): written and committed before the first measurement. It was known when the causes were repaired, so its later numbers flatter the search.
- **v2** (`source_finding_set_v2.json`): written by a separate AI session that was told not to open the search, its results or v1, and committed before it was measured. **Its first run is the fair number.** The set is in the history before any result of it; that the result kept is the first one is our word, since it was committed together with the code it measures. Ten languages have the same question about a piano lesson (nothing answers it) in both sets.

Neither set was changed after a run. Both were written by us with an AI; nobody whose mother tongue it is has checked them.

An outcome is *found* (the source is among the first five and no record named as wrong is; for a question without an answer: no hit), *wrong* (something came, but not the source, or anything at all where nothing answers) or *silent* (nothing came though a record answers).

Records that come *beside* the source count against a question only where the set names them as wrong, which only questions with a day do. So "0 wrong" does not mean a clean list: Turkish "su" (water) also brings a book and the groceries, because the search takes the beginning of a word. In every found answer the source stands first.

## Result

Found, of the questions asked (wrong answers in brackets):

| group | asked | v1 first run | v1 now | v2 first run | v2 now |
|---|---|---|---|---|---|
| words as written | 68 | 63 | 68 | 68 | 68 |
| typed in haste | 34 | 23 | 34 | 28 | 29 |
| whole question or other form | 102 | 0 | 101 | 83 | 93 |
| with a day or a month | 34 | 3 | 34 | 22 | 32 |
| older money, water or sleep entry | 34 | 18 (3) | 34 | 33 | 34 |
| nothing answers it | 68 | 68 | 68 | 65 (3) | 65 (3) |
| **all** | **340** | **175 (3)** | **339** | **299 (3)** | **321 (3)** |

- **The number to quote is 299 of 340 (88 %), with 3 wrong answers.** It mixes easy and hard questions: whole questions and questions with a day alone are 105 of 136 (77 %).
- The same run per language, of 20: Indonesian 20; Turkish, Spanish, Portuguese (both), Chinese (traditional or unmarked) 19; Spanish (Latin America), Italian, Polish, Japanese, Chinese (simplified) 18; French, Hindi 17; English, German 16; **Korean and Arabic 14**.
- "Now" of both sets was reached after their misses had been read, and some of the quiet words were added because of them: not a fair number.
- A source that changes: right in 17 of 17 languages in every run (found by its new words, not by the old ones, the opened record shows the new words, a removed record is not found).
- Raw results: `source-finding-run1.tsv` (v1, first), `source-finding-v2-first.tsv` (v2, first), `source-finding-v1.tsv` and `source-finding-v2.tsv` (now). Per language, now: `test/core/search/source_finding_measured.json`; the test turns red when a number changes, `UPDATE_ACCURACY=1` writes them again.

## Causes found and repaired in the code

1. Every word of a question had to stand in the record. Now, only when that finds nothing, the words that ask for nothing are left out and a record must hold **more than half** of the rest, in any form of the word (`search_question.dart`, `search_language.dart`).
2. Days and months were read in Turkish and English only. Now yesterday, today, the day before, this and last week and month, and month names, in every language. A month said by its name alone counts only when the words as written find nothing. Week days in the other languages are not read. Korean particles written onto the day are read with it.
3. Chinese and Japanese have no spaces, so only the start of a run was found. The index holds pairs of neighbours (`search_letters.dart`).
4. Hindi words were cut at their vowel signs, which also gave a wrong hit.
5. Letters typed one for the other: ł, ß, alef with and without hamza, katakana and hiragana, full-width letters, the dot of a Hindi letter, the Arabic article, two words typed as one.
6. Stored values such as `water_ml` are found by the word the screens show, in the language of the app.
7. When the words as written find nothing, water, sleep, weight, training and money that went out are also found by what a person says of them ("drank", "slept", "how much do I weigh", "worked out", "spent"), a list per language (`SearchLanguage.water`, `.sleep`, `.weight`, `.training`, `.spent`). Beside such a word the words that only say how it is counted ("hours", "glasses", "on average") are left out; without one they are asked for ("how many hours did I work" finds nothing). "Last night" is yesterday and today, asked only when the words as written find nothing. Written by us with an AI; nobody whose mother tongue it is has checked it.

## Measured again after the other-languages change (2027-01-02)

The same question sets, asked on `main` (`1fb33128`) and on the commit before the change that added whole questions about money, drink and things taken in every language (`02c5fd57`).

| set | asked | before | on `main` |
|---|---|---|---|
| v1, words only | 357 | 356 found, 0 wrong | 356 found, 0 wrong |
| v2, words only | 357 | 335 found, 3 wrong | 338 found, 3 wrong |
| everyday questions | 658 | 245 right, 24 wrong | 658 right, 0 wrong |

No group of any language is worse on `main`. The 357 are the 340 of the table above and one changed source per language. The everyday set was written together with the word lists, so its number on `main` is not a fair measure; the set written without sight of the code is not kept here and was not asked again.

## Everyday questions

How a person asks about water, sleep, spending, training and weight, in the 14 languages of the app, over one made-up person's records with others beside them (`test/core/search/search_question_test.dart`). A question is right when only records of what was asked for come, or nothing where nothing answers.

| set | asked | before | after |
|---|---|---|---|
| ours (`everyday_questions.json`), written together with the lists | 658 | 245 | 658 |
| written by an AI session that saw neither the code nor the lists, first run | 504 | 204 (21 wrong) | **420 (1 wrong)** |

The number to quote is 420 of 504 (83 %). Its misses were read afterwards and common words added, so no later run of it is fair; the set is not kept here. What still finds nothing: a glass or a kilo without a word of the measure ("how many glasses today"), pictures ("where did my money go" in some forms), rare verbs.

## Limits

- A hit of a whole question is marked (`SearchHit.near`), and no sum or count is made over a list that holds one.
- The three wrong answers of v2 are a gift for a brother (the record: a gift for a sister) twice, and a Chinese fee found by a shared part of a word. Two of three words agree there; the search cannot know that the third is the one that matters.
- Still missed (16 of v2): other words of the same meaning; verb forms in Korean, Arabic, Polish and Turkish; "hair cut" for "haircut"; words joined or split in a way that leaves a part of two letters or an ending between ("detrabajo", "vorstellungs gesprach"); a wrong letter inside a word.
- A loose hit can be a neighbour in spelling ("plan" and "plant"). It is marked as loose.
- A month name typed alone, when no record holds the word, lists that month, also where the word means something else ("march").
- The words the screens show for stored values are in the index for every search, not only for questions.
- Months and days are matched against the day of the record, not against what its text says.
- Made-up short notes of 15 or 16 records per language: a person with thousands of records gets more hits that share words. Not measured. The time a question takes on a phone was not measured either.
- The record search stays behind `kRecordSearch`, off.
