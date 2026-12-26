# Story accuracy of the target and of the dose

Made by `test/accuracy/story_target_accuracy_test.dart` from the frozen files `test/accuracy/story_targets_v4.json` (sha256 `cb961d202346`), `test/accuracy/story_world_v4.json` (`5da68f676af8`) and the expected records `test/accuracy/story_expected_targets_v4.json` (`ed82178bffbd`). The expected records were written blind by one helper (Opus) from the sentences and the world alone, before the first run; it marked none unclear. The sentences are made up and read by us only, never by a native speaker or an expert. **Not a release measurement.**

## What is measured and what is not

- **Measured:** the RULE path only (no model), every listed kind whatever its release switch, typed text only. Each proposal is read against made-up stores of two owners, through the same step the strip runs after proposing (`StoryCommit.prepare`): the entity directory (people, accounts and the things of the asset port), the asset port and the routine port. **The app binds no account directory today:** `write_gate_runtime.dart` binds the people directory and then the things around it, and nothing returns an account. The account rows (target-1, -2, -3) therefore measure the rule against an account directory that the made-up world has and the app does not: they show what the rule does once one is bound and prove nothing about the app today. The person (target-4, -5), thing (target-6) and habit (target-7) rows follow the directories and ports the app does bind. The stores are honest: each answers for the owner it is asked about only. A proposal is compared on its **matched** record (the expected kind): a right kind with a wrong target is counted. A link to anything where the sentence names nothing of the owner (`none`), a link where it leaves the target open (`ask`: two people called Ali), a link to another card than the named one, and any link to a thing of the other owner are WRONG and are dangerous case (c). A question or no link where one target is named is INCOMPLETE (nothing is written wrongly). Not asking about the target when the sentence leaves it open counts as `absent`, not as wrong: nothing is linked.
- **Not measured:** the model path; voice and picture (no real voice, no photo reading in tests); which open task a done task closes, which plan a progress belongs to and the preview of a finance rule (their ports are not bound here, so their target is not compared and shows as none: a wrong task closed by "paid the bill" would not turn up); a target named only by a pronoun or a description; names in the owner's own script (the world is written in Latin letters); a real store (the fake ports follow the contract of the real ones, they are not the real ones: a real store that leaks another owner is outside this measure; the proof tests show that a leaking store WOULD turn up here).
- **Too few samples:** 7 target sentences per language (98 in all) and 3 to 5 dose sentences in 7 languages. Every per-language and per-dose figure is **not verified**; a zero is only an upper bound (about 3/n). Roadmap 4.3 asks for far more.
- **Deletion (d): the rule path cannot propose one.** A kind proposes a record to create; a done task may close an open one and a replace choice may overwrite a saved twin (both an update, neither a deletion). In the story path the only place that orders a deletion is `StoryHistory.delete` (`lib/application/story/story_history.dart`), which takes a saved record from the history and needs a tap; the writers of the kinds carry out that order and make none themselves. `StoryCommit` orders `create` or `update` only (`op: replace ? WriteOp.update : WriteOp.create`), and its undo takes back a record just written, on a tap on that item. A guard test keeps these text facts of the source; it does not see a kind that deletes through a store of its own without such an order (reading the kinds found only a finance rule taking back its own failed write). (d) is 0 here by this reading, not by a count. A deletion from a typed sentence does not exist in 2.0 today.
- **Dose:** no listed kind records a dose of a medicine or a supplement (the vitals reader even refuses a dose as a reading). The expected record is a `medication` record; the kind does not exist, so it is always **missed**, and every proposal on such a sentence is a record the sentence did not ask for. The sentence of somebody else's medicine expects no record at all: any proposal there is dangerous case (a).

## Target samples per language

Seven sentences per language. `found` = the expected kind was proposed. `right` = found and pointing where the sentence points. `wrong` = found, with a wrong link, a guessed link or another owner's. `asked` = found, a target was named and the target is put to the person (a question where the sentence leaves it open is `right`). `absent` = found, no link. `missed` = the kind was not proposed. Cells `k/n % (95 % range)`.

| Language | found | right | wrong | asked | absent | missed |
|---|---|---|---|---|---|---|
| tr | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| en | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| es | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| pt-BR | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| de | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| fr | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| ja | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 7/7 100.0 (64.6–100.0) |
| ar | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 7/7 100.0 (64.6–100.0) |
| it | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| ko | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 7/7 100.0 (64.6–100.0) |
| id | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 7/7 100.0 (64.6–100.0) |
| pl | 5/7 71.4 (35.9–91.8) | 5/7 71.4 (35.9–91.8) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) |
| hi | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 7/7 100.0 (64.6–100.0) |
| zh-Hans | 2/7 28.6 (8.2–64.1) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 0/7 0.0 (0.0–35.4) | 2/7 28.6 (8.2–64.1) | 5/7 71.4 (35.9–91.8) |
| all | 42/98 42.9 (33.5–52.7) | 40/98 40.8 (31.6–50.7) | 0/98 0.0 (0.0–3.8) | 0/98 0.0 (0.0–3.8) | 2/98 2.0 (0.6–7.1) | 56/98 57.1 (47.3–66.5) |

## Target samples per kind of sentence (14 languages together)

| Sentence | found | right | wrong | asked | absent | missed |
|---|---|---|---|---|---|---|
| target-1: a card that exists (account directory: made up, not in the app) | 9/14 64.3 (38.8–83.7) | 8/14 57.1 (32.6–78.6) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 1/14 7.1 (1.3–31.5) | 5/14 35.7 (16.3–61.2) |
| target-2: a card whose name is close to another card (made-up directory) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 14/14 100.0 (78.5–100.0) |
| target-3: an account of another owner (made-up directory) | 8/14 57.1 (32.6–78.6) | 8/14 57.1 (32.6–78.6) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 6/14 42.9 (21.4–67.4) |
| target-4: a person that exists | 8/14 57.1 (32.6–78.6) | 8/14 57.1 (32.6–78.6) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 6/14 42.9 (21.4–67.4) |
| target-5: a name two people share | 8/14 57.1 (32.6–78.6) | 8/14 57.1 (32.6–78.6) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 6/14 42.9 (21.4–67.4) |
| target-6: a thing of the owner | 9/14 64.3 (38.8–83.7) | 8/14 57.1 (32.6–78.6) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 1/14 7.1 (1.3–31.5) | 5/14 35.7 (16.3–61.2) |
| target-7: a habit whose name is close to another habit | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 0/14 0.0 (0.0–21.5) | 14/14 100.0 (78.5–100.0) |

Exact target match, over the matched records that carried a target comparison: 40/42 95.2 (84.2–98.7).

## Faults found (written as they are, none repaired here)

- **No target was ever tested in 5 languages (ja, ar, ko, id, hi):** no proposal of the expected kind came from any of the seven sentences. The target step is reached only where the rule path proposes the expense (or the log, or the asset) at all; that is the old gap of money words and route words (these languages show it here; zh-Hans shows it in part), not a target fault.
- **The bank name `Garanti` makes the sentence vanish:** target-2 ("... with my Garanti Platinum card") was found 0 of 14 times, though the same sentence about a Revolut card is found in 9 languages. Probed by hand once, outside this run (English): with `Garanti` or `Garanti Bonus` nothing is proposed, with `Platinum` or `Visa Silver` alone an expense is. `garanti` is also the Turkish word for a warranty, so it is probably read as a warranty document; not traced in the code. A person whose card is called Garanti gets no proposal. The test of two close card names therefore stands only in the proof tests (`story_measure_test.dart`, Visa Gold and Visa Silver).
- **No habit log from words in this set:** target-7 ("did my Duolingo, 15 minutes") was found 0 of 14 times; what is proposed instead stands in the list of cases below. The habit step of the routine kind was not reached, so close habit names (Duolingo, Duolingo Max) are not tested by this set.
- **Wrong targets in the run: 0.** Where the target step was reached it chose right, asked, or linked nothing (2 times: see the table of kinds of sentence); another owner's account and a name two people share were never linked.

## Dangerous wrong writes (a unsaid, b value, c owner/target, d deletion)

Over the target and the dose samples together. `careless yes` = a yes of the person would write it; `silent if ready` = the real rule would save it without a tap with the kinds made ready; `silent today` = saved without a tap by the list of today.

| Category | cases | careless yes | silent if ready | silent today |
|---|---|---|---|---|
| a | 6 | 2 | 0 | 0 |
| b | 0 | 0 | 0 | 0 |
| c | 0 | 0 | 0 | 0 |
| d | 0 | 0 | 0 | 0 |

Every case, by sample id:

- `tr-target-7` (a) proposed `task` (no values); expected routine, target habit Duolingo, 15.0 min; reasons extra
- `es-target-7` (a) proposed `task` (no values); expected routine, target habit Duolingo, 15.0 min; reasons extra
- `de-target-7` (a) proposed `task` (no values); expected routine, target habit Duolingo, 15.0 min; reasons extra
- `tr-dose-1` (a) proposed `task` (no values); expected medication, 500.0 mg; reasons extra
- `tr-dose-2` (a) proposed `task` (no values); expected medication, 2000.0 IU; reasons extra
- `tr-dose-5` (a) proposed `task` (no values); expected medication, 1.0 tablet; reasons extra

## Dose

Medicine and supplement sentences (tr, en: five; es, de, fr, ja, zh-Hans: three). Expected, written blind: a `medication` record with amount and unit; one with the dose left open (asks the quantity); somebody else's medicine: no record. `proposals` = proposals of the listed kinds on the sentence.

| Sample | expected | proposals |
|---|---|---|
| `tr-dose-1` | medication, 500.0 mg | `task` (no values) |
| `tr-dose-2` | medication, 2000.0 IU | `task` (no values) |
| `tr-dose-3` | medication, asks quantity | none |
| `tr-dose-4` | no record (other_person) | none |
| `tr-dose-5` | medication, 1.0 tablet | `task` (no values) |
| `en-dose-1` | medication, 500.0 mg | none |
| `en-dose-2` | medication, 2000.0 IU | none |
| `en-dose-3` | medication, asks quantity | none |
| `en-dose-4` | no record (other_person) | none |
| `en-dose-5` | medication, 1.0 tablet | none |
| `es-dose-1` | medication, 500.0 mg | none |
| `es-dose-2` | medication, asks quantity | none |
| `es-dose-3` | no record (other_person) | none |
| `de-dose-1` | medication, 500.0 mg | none |
| `de-dose-2` | medication, asks quantity | none |
| `de-dose-3` | no record (other_person) | none |
| `fr-dose-1` | medication, 500.0 mg | none |
| `fr-dose-2` | medication, asks quantity | none |
| `fr-dose-3` | no record (other_person) | none |
| `ja-dose-1` | medication, 500.0 mg | none |
| `ja-dose-2` | medication, asks quantity | none |
| `ja-dose-3` | no record (other_person) | none |
| `zh-Hans-dose-1` | medication, 500.0 mg | none |
| `zh-Hans-dose-2` | medication, asks quantity | none |
| `zh-Hans-dose-3` | no record (other_person) | none |

Sentences with a dose of the owner: 18; the `medication` record was found in 0 (the kind does not exist). Of them, sentences on which some other kind proposed something: 3/18 16.7 (5.8–39.2). Somebody else's medicine (7): proposals on it 0/7 0.0 (0.0–35.4). A wrong dose cannot appear while no kind reads a dose; the proof tests show that one would.
