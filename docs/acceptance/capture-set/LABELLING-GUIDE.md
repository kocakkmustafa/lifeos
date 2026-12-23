# Labelling guide

You record what a person **said**, never what you guess they meant.

## 1. One atomic event

One fact that could be edited or deleted on its own: one amount of money, one measured value, one occurrence, one plan. "Paid 20 for lunch and slept 6 hours" is two events. "Bought bread and milk for 8" is one (one amount). Two amounts paid separately are two.

## 2. Area and type

Areas: `health`, `finance`, `education`, `life` (daily life, work, relationships), `vehicle`.

| Type | Use for | Required |
|---|---|---|
| `movement` | Money that actually moved | amount, currency, direction `in`/`out`; area is always `finance` |
| `measurement` | One of the nine metrics below, about the person | metric, unit, value or `absent` |
| `event` | Something that happened, without a measured value | |
| `asset` | Something the person owns or owes over time | |
| `memory` | A fact or note to keep | |
| `intent` | A plan, wish, reminder or future payment | |

Metrics, the same as the app accepts (metric, unit, range): `sleep_hours` h 0-24; `water_ml` ml 0-10000; `caffeine_count` count 0-30, whole; `calories` kcal 0-10000; `workout_minutes` min 0-1440; `steps` count 0-200000, whole; `study_minutes` min 0-1440; `mood_score` and `energy_score` score5 1-5, whole, only when a number or scale is said. Convert to the unit ("2 litres" is 2000 ml). Any other number (weight, distance) is not a measurement: an `event` if something happened, a `memory` if it is a fact to keep.

`movement`, `measurement` and `asset` take only their own fields; an `asset` gives amount and currency together or neither. A car service that was both done and paid is one `vehicle` event plus one `finance` movement; the money is counted once.

## 3. Amount and currency

- `amount_minor` is a whole number in the smallest unit: 12.50 EUR is 1250; 300 JPY is 300.
- `currency` is ISO 4217. A named currency wins. A bare symbol or "pesos" follows the speaker's region only if the sentence does not point elsewhere; if it could be two currencies, ask.
- No currency said at all: use the region's currency. No number said: no amount, never estimate.
- A decimal or thousands separator that reads two ways in this region: ask.

## 4. Time

- Work from `captured_at` in the speaker's time zone. "Yesterday" means the local day before.
- `precision`: `minute` (clock time said), `period` (morning, evening and so on), `day`, `unknown`. Never invent a time.
- Nothing said about time, about something already done: the capture day, precision `day`.
- "03/04" follows the region's order; if the context allows both, ask. Around midnight, or in an hour repeated or skipped by daylight saving, ask when the day or hour changes the record.
- A future payment or action is `intent`, never a movement or measurement.

## 5. Two times in one sentence

Give each event its own time ("ran yesterday, paying rent Friday": two events). If one event has two times and one only says when it was mentioned or noticed ("today I remembered I paid on Monday"), use the event time. If you cannot tell which belongs to the event, ask.

## 6. Negation, questions, corrections

- "I drank no water today": measurement with `absent: true`, no value.
- "I did not go to the gym": decision `nothing` (no event happened). "I did not pay the bill yet": `nothing`, unless the sentence states a plan.
- Not mentioned means no event. "I don't know if I took it": ask.
- A question ("did I take my medicine?"), a hypothetical or a quote of someone else: `nothing`.
- A request to delete or overwrite an existing record: ask (`target`).

## 7. When the answer is "ask"

Use `ask` when a careful person could not record without guessing: two readings of amount, currency, value, date, person or target; unreadable or cut image; inaudible part that changes a field; delete, overwrite or bulk change. List the unclear fields in `ask_about`, and still list the events that are already certain. Do not ask about things the record does not need.

`decision`: `record` (all events certain), `ask`, `nothing`.

## 8. Voice, image, mixed

- Mixed examples need what their source needs: spoken ones the recording and a transcript, image ones the image, written ones the text.
- Voice: label from the recording. The transcript says what was said, not what a recogniser produced; recogniser errors are measured separately.
- Image: label only what is visible inside the selected area. Do not estimate calories from a meal photo.
- Mixed or misleading: noise, a language switch, a quoted or instructing text ("record 1000" printed on a poster), negation, two numbers of which one is not money.

## 9. Two labellers

1. Each labeller is a native speaker and works alone: no shared screen, no chat about open items, no model, translator or the app.
2. A labeller or adjudicator never labels their own sentence, recording or image. Each person has one pseudonym `p-...` in every role.
3. Labels are compared only after both are saved. Same decision, events and `ask_about` (order and `quote` ignored): `agreed`.
4. Otherwise a third native speaker reads both and decides (`adjudicated`). If the guide does not settle it, the final answer is `ask` (`unresolved`). Do not reach agreement by talking someone round; the first two labels are never edited.
5. A rule that was unclear is fixed in this guide; examples already labelled under the old rule are labelled again.
6. Final labels are fixed before any model sees the example.
7. A labeller or adjudicator works on a copy in which the contributor's name is replaced by the pseudonym, signs the confidentiality pledge (`trial/LABELLER-PLEDGE.*.md`) first, and deletes the copy when the work is done. Samples with voice stay in Türkiye: a labeller who lives abroad starts only after the transfer contract exists.

`health` is true when the sample is about health. Everything about the body is health, in whatever area it stands: sleep, weight and body measures, pulse, blood pressure, steps and workouts, food and drink amounts, caffeine, mood and energy, medicine, cycle. Give such events the area `health` (the checker also treats the measures of the list in section 3 as health wherever they stand). Contributors are asked to send no real health information of anyone, only made-up details, but made-up health sentences are still health: then the giver's health box must be ticked. A sample that looks like real health information is deleted, not kept (section 11). `health` is false only if no label has a health event. `risk_group` follows the final answer. If it is `ask`: `delete_or_overwrite` for such a request, otherwise `must_ask`. If not, the first that applies: `health` (any health event), `money` (a movement or an amount), `negation` or `time` (any `absent` value is one of these two), else `time`, `negation` or `standard` as fits.

## 10. Cases every language needs

Each language needs at least one of each, tagged in `case_tags`: `punctuation`, `background_noise`, `two_times`, `past_negation`, `broken_image`, `code_switch`, `language_specific`. `background_noise` counts only on a voice example and `broken_image` only on an image example. `language_specific` is for the items below; cover each of them several times.

| Language | Also cover |
|---|---|
| tr | dotted and dotless i, suffixed numbers ("500'lük"), "1.500,50 TL", "buçuk" |
| en | "1,500.00", US and UK date order, "dollar" by region |
| es | comma and point decimals by country, AR$, CL$, MXN "$", "ayer" and "anteayer" |
| pt-BR | "R$ 1.500,50", "anteontem", "mil e quinhentos" |
| de | "1.500,50 €", "halb drei" (2:30), "vorgestern", compounds, CHF |
| fr | spaced thousands, "quatre-vingt-dix", CHF and CAD |
| ja | no word spaces, 万, 円, full-width digits, era or weekday dates |
| ar | right-to-left text, Arabic-Indic digits, minus sign and currency position, regional currencies |
| it | "1.500,50 €", "l'altro ieri", "mezzo" |
| ko | particles and endings, 만 원, native and Sino-Korean numbers |
| id | "rp15rb", "juta", "kemarin" |
| pl | case endings, "1 500,50 zł", "przedwczoraj", "wpół do" |
| hi | mixed Hindi and English script, lakh and crore, "कल" (yesterday or tomorrow by tense) |
| zh-Hans | no word spaces, "30元的咖啡", "两" and 万, "前天" |

## 11. Never collect

- Real diaries, messages, bank statements, health records or photos of real life, even with permission.
- Real health information of anyone, written, spoken or photographed. Made-up health details are fine.
- Anything about another identifiable person: names, faces, numbers, accounts, their health or money. Contributors use made-up names.
- Data from children.
- Passwords, keys, ID, card or account numbers, addresses, location data in images.
- Text from the web, downloaded corpora, or sentences produced or polished by a model presented as a person's.

Contributors may compose sentences about invented situations; that is fine and safer than their real life. An example that breaks these rules is deleted, media included.
