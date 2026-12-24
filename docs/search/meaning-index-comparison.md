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
