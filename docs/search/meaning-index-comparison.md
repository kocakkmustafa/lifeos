# Meaning index: measured comparison on made-up records (L2-149)

## What was compared

- **Words only:** the record search as it is (`searchRecords`, FTS5 with Turkish folding, every word of the question must start a word of the record).
- **Words less question words:** the same search with the question and filler words left out first (`kMeaningQuietWords`, the same list the vectors leave out). This is the fair baseline: it shows how much of the gain comes from dropping "ne zaman" alone.
- **Words and meaning:** the same search, with records close in meaning added after the hits of the words (`SearchQuery.meaning`). The vectors are made on the phone from the letters of the words (`LocalGramEmbedder`, `local-grams-1`: pieces of three and four letters of each folded word, hashed into 512 places, unit length). No model file, no package, nothing sent anywhere. A record counts as close from a cosine of 0.3 on (`kMeaningMinCloseness`, chosen before the measurement). Every hit of the words comes first, in its own order; a record close in meaning only fills the places after them and is marked as such (`SearchHit.byMeaning`), and no count or sum is ever made over a list that holds one.

Samples: 25 made-up records in Turkish and English (runs, a pharmacy, rent, a car service, a dentist, blood pressure, sleep, a course, a breakfast with a relative, ...) and 38 made-up questions, each naming the record that answers it, or none. No person's data was used. The records and questions are in `test/core/search/meaning_comparison_test.dart`, which holds the numbers below and turns red when they change.

"Found" means the record that answers the question is among the first five hits. For a question that nothing answers, "found" means no hit at all.

## Result

| group | questions | words | words less question words | words and meaning |
|---|---|---|---|---|
| same words as the record | 10 | 10 | 10 | 10 |
| other forms of the words, or question words around them | 17 | 1 | 3 | 13 |
| other words of the same meaning | 6 | 0 | 0 | 0 |
| nothing answers it (no hit is right) | 5 | 5 | 5 | 3 |

- Hard questions (the two middle groups together, 23): 1 with the words, 3 with the words less question words, 13 with meaning: **+43 points over the fair baseline**.
- Leaving the question words out helps little on its own (2 questions); the gain is from shared stems ("koştum" for "koştuğum", "kirası" for "kiramı").
- Missed with meaning: "koşu yaptığım gün", "ilaçlar", "diş doktoru", "uykum nasıldı" (the record's letters are too few against the rest of the question), and every true synonym ("otomobil bakımı", "kan tahlili", "jogging", "pills", "paycheck", "how much water did I drink").
- Wrong hits with meaning: "piyano dersi" finds the physics course (both have "dersi"), "konser bileti" finds the flight ("bileti"). A shared common word is enough today.
- The question words list was written once, before this set; it was not changed after the measurement.

## Index version and deletion (proved by tests)

- The vectors live in memory beside the text index, are made only from the documents the text index already allows (owner, areas that are on, records not removed) and are thrown away with it: at once on an account switch, a wipe, a restore and a change of the category permission; at the next search after a record changed (they are never handed out in between).
- Version = layout version, model id and length. Vectors of another version are never compared; a new model id makes every vector again and empties the query cache.
- Content, queries and the whole meaning part can each be thrown away (`deleteContent`, `deleteQueries`, `SearchIndex.deleteMeaning`); the word search keeps working, also when the meaning part is thrown away or fails while a search waits for it.
- A drop, a wipe or an account change while vectors are being made gives no hit and keeps no vector.

Tests: `test/core/search/meaning_index_test.dart`, `test/app/di/search_index_meaning_binding_test.dart`.

## Recommendation

1. **Keep `kMeaningSearch` off.** The gain on other word forms (+43 points on the hard questions over the fair baseline) is far above the 5 points asked for before a vector path is added, but 2 of 5 unanswerable questions now get a wrong hit. Before switching on: a record must also share at least one rare piece with the question (not only "dersi" or "bileti"), measured again on a second, new set of questions, not on this one (the threshold must not be tuned on the set it is judged by).
2. **No complex index.** A direct comparison over every vector is enough at this size; 512 numbers of 4 bytes are 2 KB per record, about 20 MB for 10,000 records (computed, not measured on a phone). If that is too much, 256 places or a byte per number are the next step; measure first.
3. **Synonyms need a real meaning model.** Letter pieces cannot know that "otomobil" is "araba". No model file of that kind is on this machine and none was downloaded. That is the next step of the meaning search (a provider behind its own consent, L2-190, or a model file on the phone after a look at its size and licence) and it stops here.

## The same samples with the stand-in of an outside service (L2-190)

The meaning search can take its vectors from an outside service instead of the phone, only for an account that gave its own separate consent (switch `kMeaningRemote`, off). No such service is bound yet: contract, cost and the real call are open. To measure the path, the stand-in `FakeMeaningProvider` runs on the phone and sends nothing: it replaces each word of a small table of same-meaning words (`kFakeSameMeaning`, 15 entries) by the table's word, then makes the letter-piece vector above. It went through the real gate (`RemoteMeaningEmbedder`, consent given) on the same 25 records and 38 questions, top five hits as before.

| group | questions | words | meaning on the phone | meaning from the stand-in |
|---|---|---|---|---|
| same words as the record | 10 | 10 | 10 | 10 |
| other forms of the words, or question words around them | 17 | 1 | 13 | 13 |
| other words of the same meaning | 6 | 0 | 0 | 5 |
| nothing answers it (no hit is right) | 5 | 5 | 3 | 3 |

- **This is not a measure of a real service.** The table was written after the questions were known, so 5 of 6 synonyms are found by construction ("pills" is still missed: the record's word "ilacı" is too far after the rest of the record). It shows that vectors from a service go through the gate, are mixed after the hits of the words in the same order and with the same marks, and change nothing for the other groups.
- The wrong hits stay ("piyano dersi", "konser bileti"): the stand-in has the same weakness as the phone. A real service must be measured again on a new question set before the switch is turned on (same rule as above).
- Held by `meaning_comparison_test.dart` (`kMeasuredRemote`).

## Consent and deletion of the outside service (proved by tests)

- Its own consent per account (personal meta key `meaning_consent`, text version `meaning-v1`), apart from the purposes of the consent center. Unanswered, an older text version, the guest, or a closed store mean off.
- Checked right before every call and again after it; another account (also A to B and back to A) or a withdrawal while the service answers: the vectors are not handed out and none is kept. Refused means the words only.
- What would be sent with the consent: the text of the records and kept memory facts the search may read (areas that are on only), the words searched for, and an account code (`acct:<id>`, no name or email).
- Withdrawal: the consent is stored as off first, then the vectors and query vectors of the search index are thrown away (the words stay), then, after the calls already on their way have ended, the service is asked to forget the account. A consent to an older text version no longer counts but can still be withdrawn. Until the service confirms the deletion it stays marked in the account's consent value (`forget`, named by the time of its withdrawal, so a late answer does not clear a newer one), also across a restart, and is asked again each time the consent section opens (`retryForget`).
- Open before the switch: deletion at the service when the account is deleted (belongs at the server, real-provider row); whether a consent moved to a new phone with a transfer counts (today it moves like the other consent records).

Tests: `test/core/search/remote_meaning_test.dart`, `test/app/di/meaning_remote_binding_test.dart` (real search index provider, real encrypted personal meta box).
