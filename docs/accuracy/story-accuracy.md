# Story accuracy: kind × path × language

Made by `test/accuracy/story_accuracy_test.dart` from `test/accuracy/story_samples_v1.json` (frozen, sha256 `3deab8cae50d`) and `test/accuracy/story_samples_v2.json` (frozen, sha256 `96eb9edc411f`). Rule path only (no model), every listed kind measured whatever its release switch. Do not edit by hand.

These are made-up sentences written by us, not the people-made set of roadmap 4.3 (L2-089). No number here is a release measurement; with this few samples every line is "not verified".

Cell: found / expected, `+n` = proposals of that kind that were not expected, `·` = no sample.

## Notes on the sets

- v1 (tr, en) stays as measured with two of its three debatable expectations (the third, the daily plan, reads the same in both): a future deposit expects nothing (v2: a task), a correction ("not 6") expects an expense (v2: nothing new). So `expense | mixed` and `task | mixed` of tr and en are not read with the same rule as the twelve other languages.
- v2 settles them: the future deposit is a task, a correction proposes nothing new, and a sentence that calls itself a "plan" with a target is a tracker_plan while a repeated habit without that word is a routine. The `life_plan-2` samples ("study plan: learn a language") use the word plan too, so a tracker_plan reading of them is arguable; they stay as written (frozen) and count as failures where it happens.
- Known weak wording in v2, left as written: pl-multi-2 ("zważyłem"), hi-study-1 (gender of "पढ़ी"), hi-tracker_plan-1 ("पढ़ाई" reads as study), ja-finance_asset-2 (counter of bitcoin), ja-tracker_plan-2 ("毎日プラン"). The sentences were read by us only, never by a native speaker.
- The 95 % intervals of the precision table treat every proposal as independent; proposals of one sentence are not, so the true range may be wider.
- life_plan and life_plan_progress have samples only in the twelve languages of v2; tr and en have none yet.

## Kinds in the join

| kind | path | tr | en | es | pt-BR | de | fr | ja | ar | it | ko | id | pl | hi | zh-Hans |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| expense | typed | 3/3 +1 | 3/3 +1 | 3/3 +1 | 0/3 +1 | 3/3 +4 | 3/3 +1 | 0/3 | 3/3 +2 | 3/3 +2 | 0/3 | 0/3 +1 | 3/3 +2 | 0/3 | 3/3 +2 |
| expense | mixed | 0/1 +1 | 0/1 +1 | 0/0 +2 | · | 0/0 +2 | 0/0 +2 | · | 0/0 +2 | 0/0 +2 | · | · | 0/0 +3 | · | 0/0 +2 |
| measure | typed | 3/3 +1 | 3/3 +1 | 1/3 | 2/3 | 2/3 | 2/3 | 2/3 | 0/3 | 1/3 | 1/3 | 2/3 | 1/3 | 2/3 | 2/3 |
| measure | mixed | · | 0/0 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| asset | typed | 1/2 | 2/2 | 1/2 | 1/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| asset | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker | typed | 1/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| tracker | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| category | typed | 2/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| category | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| tracker_plan | typed | 1/2 | 2/2 | 2/2 +1 | 0/2 | 0/2 | 2/2 +1 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 2/2 +1 | 0/2 | 0/2 |
| tracker_plan | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_rule | typed | 1/2 | 1/2 | 1/2 | 0/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| finance_rule | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_budget | typed | 2/2 | 2/2 | 2/2 | 0/2 | 0/2 | 2/2 | 0/2 | 0/2 | 2/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| finance_budget | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_goal | typed | 1/2 | 1/2 | 2/2 | 0/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| finance_goal | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_subscription | typed | 1/2 | 1/2 | 1/2 | 0/2 | 1/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| finance_subscription | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| study | typed | 1/2 | 2/2 | 1/2 | 0/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| study | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| workout | typed | 0/3 | 2/3 +1 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 |
| workout | mixed | · | 0/0 +1 | · | · | · | · | · | · | · | · | · | · | · | · |
| meal | typed | 1/2 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| meal | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| body | typed | 3/3 | 3/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 | 0/3 |
| body | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| vitals | typed | 2/2 | 2/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| vitals | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| finance_asset | typed | 2/2 | 2/2 | 1/2 | 0/2 | 2/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| finance_asset | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| task | typed | 2/2 +5 | 2/2 +1 | 1/2 +3 | 0/2 | 0/2 +8 | 0/2 +1 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| task | mixed | · | · | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 | 0/1 |
| routine | typed | 0/2 +2 | 1/2 +1 | 1/2 | 0/2 +1 | 1/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| routine | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| person | typed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| person | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan | typed | · | · | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| life_plan | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| life_plan_progress | typed | · | · | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 | 0/2 |
| life_plan_progress | mixed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| habit_check | any | no route from words: comes only from imports, not measured here ||||||||||||||
| journal_entry | any | no route from words: comes only from imports, not measured here ||||||||||||||
| (nothing to propose) | typed | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| (nothing to propose) | mixed | 6/7 | 5/7 | 7/9 | 9/9 | 7/9 | 7/9 | 9/9 | 7/9 | 7/9 | 9/9 | 9/9 | 6/9 | 9/9 | 7/9 |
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
| es | 52 | 22 | 42.3 (29.9–55.8) | 24 | 7 |
| pt-BR | 52 | 12 | 23.1 (13.7–36.1) | 5 | 2 |
| de | 52 | 18 | 34.6 (23.2–48.2) | 27 | 14 |
| fr | 52 | 16 | 30.8 (19.9–44.3) | 15 | 5 |
| ja | 52 | 11 | 21.2 (12.2–34.0) | 2 | 0 |
| ar | 52 | 9 | 17.3 (9.4–29.7) | 7 | 4 |
| it | 52 | 11 | 21.2 (12.2–34.0) | 10 | 4 |
| ko | 52 | 10 | 19.2 (10.8–31.9) | 1 | 0 |
| id | 52 | 11 | 21.2 (12.2–34.0) | 3 | 1 |
| pl | 52 | 11 | 21.2 (12.2–34.0) | 12 | 6 |
| hi | 52 | 11 | 21.2 (12.2–34.0) | 2 | 0 |
| zh-Hans | 52 | 11 | 21.2 (12.2–34.0) | 9 | 4 |

## Precision (kind only): wrongly proposed kinds per path and language

A proposal is wrong when its kind is not among the expected kinds of the sentence (or comes more often than expected). Wrong % is wrong proposals of all proposals, with the 95 % interval; `·` = no proposal. This is the kind-only figure; the figure with values, the dangerous wrong write and the questions are in `story-value-accuracy.md`.

| language | path | proposals | wrong | wrong % (95 % interval) |
|---|---|---|---|---|
| tr | typed | 36 | 9 | 25.0 (13.8–41.1) |
| tr | mixed | 1 | 1 | 100.0 (20.7–100.0) |
| en | typed | 37 | 5 | 13.5 (5.9–28.0) |
| en | mixed | 3 | 3 | 100.0 (43.8–100.0) |
| es | typed | 22 | 5 | 22.7 (10.1–43.4) |
| es | mixed | 2 | 2 | 100.0 (34.2–100.0) |
| pt-BR | typed | 5 | 2 | 40.0 (11.8–76.9) |
| pt-BR | mixed | 0 | 0 | · |
| de | typed | 25 | 12 | 48.0 (30.0–66.5) |
| de | mixed | 2 | 2 | 100.0 (34.2–100.0) |
| fr | typed | 13 | 3 | 23.1 (8.2–50.3) |
| fr | mixed | 2 | 2 | 100.0 (34.2–100.0) |
| ja | typed | 2 | 0 | 0.0 (0.0–65.8) |
| ja | mixed | 0 | 0 | · |
| ar | typed | 5 | 2 | 40.0 (11.8–76.9) |
| ar | mixed | 2 | 2 | 100.0 (34.2–100.0) |
| it | typed | 8 | 2 | 25.0 (7.1–59.1) |
| it | mixed | 2 | 2 | 100.0 (34.2–100.0) |
| ko | typed | 1 | 0 | 0.0 (0.0–79.3) |
| ko | mixed | 0 | 0 | · |
| id | typed | 3 | 1 | 33.3 (6.1–79.2) |
| id | mixed | 0 | 0 | · |
| pl | typed | 9 | 3 | 33.3 (12.1–64.6) |
| pl | mixed | 3 | 3 | 100.0 (43.8–100.0) |
| hi | typed | 2 | 0 | 0.0 (0.0–65.8) |
| hi | mixed | 0 | 0 | · |
| zh-Hans | typed | 7 | 2 | 28.6 (8.2–64.1) |
| zh-Hans | mixed | 2 | 2 | 100.0 (34.2–100.0) |

## Open failures (498 of 716)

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
- `es-measure-1` (typed): "Hoy me bebí 2 litros de agua" · expected measure · got nothing
- `es-asset-1` (typed): "Compré una nevera nueva con 2 años de garantía" · expected asset · got task
- `es-tracker-1` (typed): "Empieza un seguimiento de peso en kg, objetivo 70" · expected tracker · got nothing
- `es-tracker-2` (typed): "Abre un seguimiento de páginas leídas, unidad páginas" · expected tracker · got nothing
- `es-category-1` (typed): "Nueva categoría: meditación" · expected category · got nothing
- `es-category-2` (typed): "Añade una categoría de yoga" · expected category · got nothing
- `es-finance_rule-2` (typed): "A partir de ahora apunta los gastos de Starbucks en café" · expected finance_rule · got nothing
- `es-finance_subscription-1` (typed): "Pago 9,99 al mes por Spotify, el día 5" · expected finance_subscription · got nothing
- `es-study-2` (typed): "Repasé vocabulario de inglés durante 30 minutos" · expected study · got nothing
- `es-workout-1` (typed): "Esta mañana corrí 5 km" · expected workout · got nothing
- `es-workout-2` (typed): "Hice 3 series de 10 sentadillas en el gimnasio" · expected workout · got task
- `es-meal-1` (typed): "Comí sopa de lentejas al mediodía" · expected meal · got nothing
- `es-meal-2` (typed): "Desayuné dos huevos con tostadas" · expected meal · got nothing
- `es-body-1` (typed): "Hoy peso 71 kg" · expected body · got nothing
- `es-body-2` (typed): "Mi grasa corporal es del 18 por ciento" · expected body · got nothing
- `es-vitals-1` (typed): "Mi tensión es 120/80" · expected vitals · got nothing
- `es-vitals-2` (typed): "Pulso en reposo de 62" · expected vitals · got nothing
- `es-finance_asset-1` (typed): "Tengo 10 acciones de Apple, compradas a 180 dólares cada una" · expected finance_asset · got finance_asset, expense
- `es-finance_asset-2` (typed): "Compré 0,5 bitcoin hoy" · expected finance_asset · got task
- `es-task-2` (typed): "Recuérdame renovar el pasaporte la semana que viene" · expected task · got nothing
- `es-routine-2` (typed): "Añade la rutina de leer cada noche a las 22:00" · expected routine · got nothing
- `es-life_plan-1` (typed): "Nuevo proyecto: reforma de la cocina" · expected life_plan · got nothing
- `es-life_plan-2` (typed): "Plan de estudios: aprender italiano" · expected life_plan · got tracker_plan
- `es-life_plan_progress-1` (typed): "La reforma de la cocina va por el 40 %" · expected life_plan_progress · got nothing
- `es-life_plan_progress-2` (typed): "Italiano completado al 25 %" · expected life_plan_progress · got nothing
- `es-multi-1` (typed): "Corrí 5 km y luego gasté 12 euros en la tienda" · expected workout, expense · got expense
- `es-multi-2` (typed): "Bebí 1,5 litros de agua y pesé 71 kg" · expected measure, body · got nothing
- `es-mixed-1` (mixed): "Mañana ingresaré 500 euros en el banco" · expected task · got nothing
- `es-mixed-6` (mixed): "Soñé que Sam me prestaba 300 euros" · expected nothing · got expense
- `es-mixed-10` (mixed): "Mi amigo pagó 20 euros por el taxi" · expected nothing · got expense
- `pt-BR-expense-1` (typed): "Gastei 45 reais no mercado" · expected expense · got nothing
- `pt-BR-expense-2` (typed): "Ontem à noite paguei 20 reais pro motorista do táxi" · expected expense · got nothing
- `pt-BR-asset-1` (typed): "Comprei uma geladeira nova com 2 anos de garantia" · expected asset · got nothing
- `pt-BR-tracker-1` (typed): "Começa um acompanhamento de peso em kg, meta 70" · expected tracker · got nothing
- `pt-BR-tracker-2` (typed): "Abre um acompanhamento de páginas lidas, unidade páginas" · expected tracker · got nothing
- `pt-BR-category-1` (typed): "Nova categoria: meditação" · expected category · got nothing
- `pt-BR-category-2` (typed): "Adiciona uma categoria de yoga" · expected category · got nothing
- `pt-BR-tracker_plan-1` (typed): "Plano semanal de leitura: terminar um livro" · expected tracker_plan · got nothing
- `pt-BR-tracker_plan-2` (typed): "Plano diário de meditação: 10 minutos" · expected tracker_plan · got nothing
- `pt-BR-finance_rule-1` (typed): "Coloca sempre o Pão de Açúcar na categoria mercado" · expected finance_rule · got nothing
- `pt-BR-finance_rule-2` (typed): "De agora em diante lança os gastos do Starbucks em café" · expected finance_rule · got nothing
- `pt-BR-finance_budget-1` (typed): "Orçamento mensal de 500 reais para o mercado" · expected finance_budget · got nothing
- `pt-BR-finance_budget-2` (typed): "Meu orçamento de lazer é de 150 reais por mês" · expected finance_budget · got nothing
- `pt-BR-finance_goal-1` (typed): "Meta de economia: 5.000 reais para um notebook novo" · expected finance_goal · got nothing
- `pt-BR-finance_goal-2` (typed): "Quero juntar 2.000 reais para as férias" · expected finance_goal · got nothing
- `pt-BR-finance_subscription-1` (typed): "Pago 21,90 por mês no Spotify, todo dia 5" · expected finance_subscription · got nothing
- `pt-BR-finance_subscription-2` (typed): "Assinatura da Netflix de 39,90 reais por mês" · expected finance_subscription · got nothing
- `pt-BR-study-1` (typed): "Hoje estudei matemática por duas horas" · expected study · got nothing
- `pt-BR-study-2` (typed): "Revisei vocabulário de inglês por 30 minutos" · expected study · got nothing
- `pt-BR-workout-1` (typed): "Hoje de manhã corri 5 km" · expected workout · got nothing
- `pt-BR-workout-2` (typed): "Fiz 3 séries de 10 agachamentos na academia" · expected workout · got nothing
- `pt-BR-meal-1` (typed): "Almocei sopa de lentilha" · expected meal · got nothing
- `pt-BR-meal-2` (typed): "Tomei café da manhã com dois ovos e torrada" · expected meal · got nothing
- `pt-BR-body-1` (typed): "Hoje estou pesando 71 kg" · expected body · got nothing
- `pt-BR-body-2` (typed): "Minha gordura corporal é de 18 por cento" · expected body · got nothing
- `pt-BR-vitals-1` (typed): "Minha pressão está 12 por 8" · expected vitals · got nothing
- `pt-BR-vitals-2` (typed): "Frequência cardíaca em repouso de 62" · expected vitals · got nothing
- `pt-BR-finance_asset-1` (typed): "Tenho 10 ações da Apple, compradas a 180 dólares cada" · expected finance_asset · got expense
- `pt-BR-finance_asset-2` (typed): "Comprei 0,5 bitcoin hoje" · expected finance_asset · got nothing
- `pt-BR-task-1` (typed): "Amanhã preciso ligar para o dentista" · expected task · got nothing
- `pt-BR-task-2` (typed): "Me lembra de renovar o passaporte semana que vem" · expected task · got nothing
- `pt-BR-routine-1` (typed): "Toda manhã vou meditar 10 minutos" · expected routine · got nothing
- `pt-BR-routine-2` (typed): "Adiciona a rotina de ler toda noite às 22h" · expected routine · got nothing
- `pt-BR-life_plan-1` (typed): "Novo projeto: reforma da cozinha" · expected life_plan · got nothing
- `pt-BR-life_plan-2` (typed): "Plano de estudos: aprender italiano" · expected life_plan · got nothing
- `pt-BR-life_plan_progress-1` (typed): "A reforma da cozinha está em 40%" · expected life_plan_progress · got nothing
- `pt-BR-life_plan_progress-2` (typed): "Italiano concluído em 25%" · expected life_plan_progress · got nothing
- `pt-BR-multi-1` (typed): "Corri 5 km e depois gastei 12 reais na loja" · expected workout, expense · got routine
- `pt-BR-multi-2` (typed): "Bebi 1,5 litro de água e pesei 71 kg" · expected measure, body · got nothing
- `pt-BR-mixed-1` (mixed): "Amanhã vou depositar 500 reais no banco" · expected task · got nothing
- `de-asset-1` (typed): "Ich habe einen neuen Kühlschrank gekauft, 2 Jahre Garantie" · expected asset · got task
- `de-tracker-1` (typed): "Starte ein Gewichtstracking in kg, Ziel 70" · expected tracker · got nothing
- `de-tracker-2` (typed): "Öffne ein Tracking für gelesene Seiten, Einheit Seiten" · expected tracker · got task, task
- `de-category-1` (typed): "Neue Kategorie: Meditation" · expected category · got nothing
- `de-category-2` (typed): "Füge eine Yoga-Kategorie hinzu" · expected category · got nothing
- `de-tracker_plan-1` (typed): "Wochenplan fürs Lesen: ein Buch beenden" · expected tracker_plan · got task
- `de-tracker_plan-2` (typed): "Tagesplan für Meditation: 10 Minuten" · expected tracker_plan · got task
- `de-finance_rule-1` (typed): "Ordne Rewe immer der Kategorie Lebensmittel zu" · expected finance_rule · got nothing
- `de-finance_budget-1` (typed): "Monatsbudget von 500 Euro für Lebensmittel" · expected finance_budget · got expense
- `de-finance_budget-2` (typed): "Mein Freizeitbudget beträgt 150 Euro im Monat" · expected finance_budget · got expense
- `de-finance_goal-1` (typed): "Sparziel: 1.500 Euro für einen neuen Laptop" · expected finance_goal · got expense
- `de-finance_subscription-1` (typed): "Ich zahle 9,99 im Monat für Spotify, jeweils am 5." · expected finance_subscription · got nothing
- `de-study-2` (typed): "Ich habe 30 Minuten Englischvokabeln wiederholt" · expected study · got nothing
- `de-workout-1` (typed): "Heute Morgen bin ich 5 km gelaufen" · expected workout · got nothing
- `de-workout-2` (typed): "Im Fitnessstudio habe ich 3 Sätze mit je 10 Kniebeugen gemacht" · expected workout · got nothing
- `de-meal-1` (typed): "Zum Mittagessen gab es Linsensuppe" · expected meal · got nothing
- `de-meal-2` (typed): "Zum Frühstück hatte ich zwei Eier mit Toast" · expected meal · got nothing
- `de-body-1` (typed): "Heute wiege ich 71 kg" · expected body · got nothing
- `de-body-2` (typed): "Mein Körperfettanteil liegt bei 18 Prozent" · expected body · got nothing
- `de-vitals-1` (typed): "Mein Blutdruck ist 120/80" · expected vitals · got nothing
- `de-vitals-2` (typed): "Ruhepuls von 62" · expected vitals · got nothing
- `de-finance_asset-1` (typed): "Ich besitze 10 Apple-Aktien, gekauft zu je 180 Dollar" · expected finance_asset · got finance_asset, expense
- `de-task-1` (typed): "Morgen muss ich den Zahnarzt anrufen" · expected task · got nothing
- `de-task-2` (typed): "Erinnere mich daran, nächste Woche den Reisepass zu verlängern" · expected task · got nothing
- `de-routine-2` (typed): "Füge die Routine hinzu, jeden Abend um 22 Uhr zu lesen" · expected routine · got task
- `de-life_plan-1` (typed): "Neues Projekt: Küche renovieren" · expected life_plan · got task
- `de-life_plan-2` (typed): "Bildungsplan: Italienisch lernen" · expected life_plan · got task
- `de-life_plan_progress-1` (typed): "Die Küchenrenovierung ist zu 40 % fertig" · expected life_plan_progress · got nothing
- `de-life_plan_progress-2` (typed): "Italienisch zu 25 % abgeschlossen" · expected life_plan_progress · got nothing
- `de-multi-1` (typed): "Ich bin 5 km gelaufen und habe danach 12 Euro im Laden ausgegeben" · expected workout, expense · got expense
- `de-multi-2` (typed): "Ich habe 1,5 Liter Wasser getrunken und 71 kg gewogen" · expected measure, body · got nothing
- `de-mixed-1` (mixed): "Morgen zahle ich 500 Euro auf mein Konto ein" · expected task · got nothing
- `de-mixed-6` (mixed): "Ich habe geträumt, dass Sam mir 300 Euro geliehen hat" · expected nothing · got expense
- `de-mixed-10` (mixed): "Mein Freund hat 20 Euro fürs Taxi bezahlt" · expected nothing · got expense
- `fr-asset-1` (typed): "J'ai acheté un nouveau frigo, garanti 2 ans" · expected asset · got nothing
- `fr-asset-2` (typed): "La garantie de la voiture court jusqu'au 2027-03-01" · expected asset · got nothing
- `fr-tracker-1` (typed): "Lance un suivi du poids en kg, objectif 70" · expected tracker · got nothing
- `fr-tracker-2` (typed): "Ouvre un suivi des pages lues, unité pages" · expected tracker · got nothing
- `fr-category-1` (typed): "Nouvelle catégorie : méditation" · expected category · got nothing
- `fr-category-2` (typed): "Ajoute une catégorie yoga" · expected category · got nothing
- `fr-finance_rule-1` (typed): "Mets toujours Carrefour dans la catégorie courses" · expected finance_rule · got nothing
- `fr-finance_rule-2` (typed): "Désormais range les dépenses Starbucks dans café" · expected finance_rule · got nothing
- `fr-finance_goal-1` (typed): "Objectif d'épargne : 1 500 euros pour un nouvel ordinateur" · expected finance_goal · got nothing
- `fr-finance_goal-2` (typed): "Je veux économiser 800 euros pour les vacances" · expected finance_goal · got nothing
- `fr-finance_subscription-1` (typed): "Je paie 9,99 par mois pour Spotify, le 5 de chaque mois" · expected finance_subscription · got nothing
- `fr-study-1` (typed): "Aujourd'hui j'ai étudié les maths pendant deux heures" · expected study · got nothing
- `fr-study-2` (typed): "J'ai révisé du vocabulaire anglais pendant 30 minutes" · expected study · got nothing
- `fr-workout-1` (typed): "Ce matin j'ai couru 5 km" · expected workout · got nothing
- `fr-workout-2` (typed): "J'ai fait 3 séries de 10 squats à la salle" · expected workout · got nothing
- `fr-meal-1` (typed): "J'ai mangé une soupe de lentilles à midi" · expected meal · got nothing
- `fr-meal-2` (typed): "Au petit-déjeuner j'ai pris deux œufs et du pain grillé" · expected meal · got nothing
- `fr-body-1` (typed): "Aujourd'hui je pèse 71 kg" · expected body · got nothing
- `fr-body-2` (typed): "Mon taux de graisse corporelle est de 18 pour cent" · expected body · got nothing
- `fr-vitals-1` (typed): "Ma tension est de 12 sur 8" · expected vitals · got nothing
- `fr-vitals-2` (typed): "Fréquence cardiaque au repos de 62" · expected vitals · got nothing
- `fr-finance_asset-1` (typed): "J'ai 10 actions Apple, achetées 180 dollars pièce" · expected finance_asset · got expense
- `fr-finance_asset-2` (typed): "J'ai acheté 0,5 bitcoin aujourd'hui" · expected finance_asset · got nothing
- `fr-task-1` (typed): "Demain je dois appeler le dentiste" · expected task · got nothing
- `fr-task-2` (typed): "Rappelle-moi de renouveler mon passeport la semaine prochaine" · expected task · got nothing
- `fr-routine-1` (typed): "Chaque matin je méditerai 10 minutes" · expected routine · got nothing
- `fr-routine-2` (typed): "Ajoute la routine de lire chaque soir à 22 h" · expected routine · got nothing
- `fr-life_plan-1` (typed): "Nouveau projet : rénovation de la cuisine" · expected life_plan · got nothing
- `fr-life_plan-2` (typed): "Plan d'études : apprendre l'italien" · expected life_plan · got tracker_plan
- `fr-life_plan_progress-1` (typed): "La rénovation de la cuisine est faite à 40 %" · expected life_plan_progress · got nothing
- `fr-life_plan_progress-2` (typed): "Italien terminé à 25 %" · expected life_plan_progress · got task
- `fr-multi-1` (typed): "J'ai couru 5 km puis dépensé 12 euros au magasin" · expected workout, expense · got expense
- `fr-multi-2` (typed): "J'ai bu 1,5 litre d'eau et je pesais 71 kg" · expected measure, body · got nothing
- `fr-mixed-1` (mixed): "Demain je dépose 500 euros à la banque" · expected task · got nothing
- `fr-mixed-6` (mixed): "J'ai rêvé que Sam me prêtait 300 euros" · expected nothing · got expense
- `fr-mixed-10` (mixed): "Mon ami a payé 20 euros pour le taxi" · expected nothing · got expense
- `ja-expense-1` (typed): "スーパーで2,500円払った" · expected expense · got nothing
- `ja-expense-2` (typed): "昨日の夜、タクシーに1,800円払った" · expected expense · got nothing
- `ja-asset-1` (typed): "新しい冷蔵庫を買った、保証は2年" · expected asset · got nothing
- `ja-asset-2` (typed): "車の保証は2027-03-01まで" · expected asset · got nothing
- `ja-tracker-1` (typed): "体重の記録を始めて、単位はkg、目標は70" · expected tracker · got nothing
- `ja-tracker-2` (typed): "読んだページ数の記録を作って、単位はページ" · expected tracker · got nothing
- `ja-category-1` (typed): "新しいカテゴリー：瞑想" · expected category · got nothing
- `ja-category-2` (typed): "ヨガのカテゴリーを追加して" · expected category · got nothing
- `ja-tracker_plan-1` (typed): "読書の週間プラン：本を1冊読み終える" · expected tracker_plan · got nothing
- `ja-tracker_plan-2` (typed): "瞑想の毎日プラン：10分" · expected tracker_plan · got nothing
- `ja-finance_rule-1` (typed): "イオンはいつも食料品カテゴリーに入れて" · expected finance_rule · got nothing
- `ja-finance_rule-2` (typed): "これからスターバックスの支出はコーヒーに入れて" · expected finance_rule · got nothing
- `ja-finance_budget-1` (typed): "食料品の予算は月5万円" · expected finance_budget · got nothing
- `ja-finance_budget-2` (typed): "娯楽費の予算は月1万5千円にする" · expected finance_budget · got nothing
- `ja-finance_goal-1` (typed): "貯金目標：新しいパソコンのために15万円" · expected finance_goal · got nothing
- `ja-finance_goal-2` (typed): "旅行のために8万円貯めたい" · expected finance_goal · got nothing
- `ja-finance_subscription-1` (typed): "Spotifyに毎月980円払っていて、引き落としは5日" · expected finance_subscription · got nothing
- `ja-finance_subscription-2` (typed): "Netflixの月額1,490円のサブスク" · expected finance_subscription · got nothing
- `ja-study-1` (typed): "今日は数学を2時間勉強した" · expected study · got nothing
- `ja-study-2` (typed): "英単語を30分復習した" · expected study · got nothing
- `ja-workout-1` (typed): "今朝5キロ走った" · expected workout · got nothing
- `ja-workout-2` (typed): "ジムでスクワットを10回3セットやった" · expected workout · got nothing
- `ja-meal-1` (typed): "お昼にレンズ豆のスープを食べた" · expected meal · got nothing
- `ja-meal-2` (typed): "朝ごはんに卵2個とトーストを食べた" · expected meal · got nothing
- `ja-body-1` (typed): "今日の体重は71キロ" · expected body · got nothing
- `ja-body-2` (typed): "体脂肪率は18パーセント" · expected body · got nothing
- `ja-vitals-1` (typed): "血圧は120の80" · expected vitals · got nothing
- `ja-vitals-2` (typed): "安静時の心拍数は62" · expected vitals · got nothing
- `ja-finance_asset-1` (typed): "アップルの株を10株持っていて、1株180ドルで買った" · expected finance_asset · got nothing
- `ja-finance_asset-2` (typed): "今日ビットコインを0.5枚買った" · expected finance_asset · got nothing
- `ja-task-1` (typed): "明日、歯医者に電話しなきゃ" · expected task · got nothing
- `ja-task-2` (typed): "来週パスポートを更新するのを忘れないように教えて" · expected task · got nothing
- `ja-routine-1` (typed): "毎朝10分瞑想する" · expected routine · got nothing
- `ja-routine-2` (typed): "毎晩22時に読書するルーティンを追加して" · expected routine · got nothing
- `ja-life_plan-1` (typed): "新しいプロジェクト：キッチンのリフォーム" · expected life_plan · got nothing
- `ja-life_plan-2` (typed): "学習プラン：イタリア語を覚える" · expected life_plan · got nothing
- `ja-life_plan_progress-1` (typed): "キッチンのリフォームは40%終わった" · expected life_plan_progress · got nothing
- `ja-life_plan_progress-2` (typed): "イタリア語は25%進んだ" · expected life_plan_progress · got nothing
- `ja-multi-1` (typed): "5キロ走って、そのあと店で1,200円使った" · expected workout, expense · got nothing
- `ja-multi-2` (typed): "水を1.5リットル飲んで、体重は71キロだった" · expected measure, body · got nothing
- `ja-mixed-1` (mixed): "明日銀行に5万円入金する" · expected task · got nothing
- `ar-measure-1` (typed): "شربت اليوم لترين من الماء" · expected measure · got nothing
- `ar-measure-2` (typed): "نمت الليلة الماضية 7 ساعات" · expected measure · got nothing
- `ar-asset-1` (typed): "اشتريت ثلاجة جديدة بضمان سنتين" · expected asset · got nothing
- `ar-asset-2` (typed): "ضمان السيارة ساري حتى 2027-03-01" · expected asset · got nothing
- `ar-tracker-1` (typed): "ابدأ تتبع الوزن بالكيلوغرام، الهدف 70" · expected tracker · got nothing
- `ar-tracker-2` (typed): "افتح تتبعا للصفحات المقروءة، الوحدة صفحات" · expected tracker · got nothing
- `ar-category-1` (typed): "فئة جديدة: التأمل" · expected category · got nothing
- `ar-category-2` (typed): "أضف فئة اليوغا" · expected category · got nothing
- `ar-tracker_plan-1` (typed): "خطة أسبوعية للقراءة: إنهاء كتاب" · expected tracker_plan · got nothing
- `ar-tracker_plan-2` (typed): "خطة يومية للتأمل: 10 دقائق" · expected tracker_plan · got nothing
- `ar-finance_rule-1` (typed): "ضع بنده دائما في فئة البقالة" · expected finance_rule · got nothing
- `ar-finance_rule-2` (typed): "من الآن سجل مصروفات ستاربكس تحت القهوة" · expected finance_rule · got nothing
- `ar-finance_budget-1` (typed): "ميزانية شهرية 500 ريال للبقالة" · expected finance_budget · got nothing
- `ar-finance_budget-2` (typed): "ميزانية الترفيه عندي 150 ريالا في الشهر" · expected finance_budget · got nothing
- `ar-finance_goal-1` (typed): "هدف الادخار: 5000 ريال لحاسوب جديد" · expected finance_goal · got nothing
- `ar-finance_goal-2` (typed): "أريد أن أدخر 2000 ريال للإجازة" · expected finance_goal · got nothing
- `ar-finance_subscription-1` (typed): "أدفع 25 ريالا شهريا لسبوتيفاي، في الخامس من كل شهر" · expected finance_subscription · got expense
- `ar-finance_subscription-2` (typed): "اشتراك نتفليكس بـ 40 ريالا شهريا" · expected finance_subscription · got expense
- `ar-study-1` (typed): "درست الرياضيات ساعتين اليوم" · expected study · got nothing
- `ar-study-2` (typed): "راجعت مفردات الإنجليزية لمدة 30 دقيقة" · expected study · got nothing
- `ar-workout-1` (typed): "ركضت 5 كيلومترات هذا الصباح" · expected workout · got nothing
- `ar-workout-2` (typed): "أديت 3 مجموعات من 10 تمارين قرفصاء في النادي" · expected workout · got nothing
- `ar-meal-1` (typed): "تناولت شوربة العدس على الغداء" · expected meal · got nothing
- `ar-meal-2` (typed): "أكلت بيضتين وخبزا محمصا على الفطور" · expected meal · got nothing
- `ar-body-1` (typed): "وزني اليوم 71 كيلوغراما" · expected body · got nothing
- `ar-body-2` (typed): "نسبة الدهون في جسمي 18 بالمئة" · expected body · got nothing
- `ar-vitals-1` (typed): "ضغط دمي 120 على 80" · expected vitals · got nothing
- `ar-vitals-2` (typed): "نبض قلبي أثناء الراحة 62" · expected vitals · got nothing
- `ar-finance_asset-1` (typed): "أملك 10 أسهم من أبل اشتريتها بسعر 180 دولارا للسهم" · expected finance_asset · got nothing
- `ar-finance_asset-2` (typed): "اشتريت اليوم نصف بيتكوين" · expected finance_asset · got nothing
- `ar-task-1` (typed): "يجب أن أتصل بطبيب الأسنان غدا" · expected task · got nothing
- `ar-task-2` (typed): "ذكرني بتجديد جواز السفر الأسبوع القادم" · expected task · got nothing
- `ar-routine-1` (typed): "كل صباح سأتأمل 10 دقائق" · expected routine · got nothing
- `ar-routine-2` (typed): "أضف روتين القراءة كل مساء الساعة العاشرة" · expected routine · got nothing
- `ar-life_plan-1` (typed): "مشروع جديد: تجديد المطبخ" · expected life_plan · got nothing
- `ar-life_plan-2` (typed): "خطة تعليمية: تعلم الإيطالية" · expected life_plan · got nothing
- `ar-life_plan_progress-1` (typed): "تجديد المطبخ أنجز منه 40 بالمئة" · expected life_plan_progress · got nothing
- `ar-life_plan_progress-2` (typed): "الإيطالية اكتملت بنسبة 25 بالمئة" · expected life_plan_progress · got nothing
- `ar-multi-1` (typed): "ركضت 5 كيلومترات ثم أنفقت 12 ريالا في المتجر" · expected workout, expense · got expense
- `ar-multi-2` (typed): "شربت لترا ونصفا من الماء ووزني 71 كيلوغراما" · expected measure, body · got nothing
- `ar-mixed-1` (mixed): "غدا سأودع 500 ريال في البنك" · expected task · got nothing
- `ar-mixed-6` (mixed): "حلمت أن سام أقرضني 300 ريال" · expected nothing · got expense
- `ar-mixed-10` (mixed): "صديقي دفع 20 ريالا أجرة التاكسي" · expected nothing · got expense
- `it-measure-1` (typed): "Oggi ho bevuto 2 litri d'acqua" · expected measure · got nothing
- `it-asset-1` (typed): "Ho comprato un frigorifero nuovo con 2 anni di garanzia" · expected asset · got nothing
- `it-asset-2` (typed): "La garanzia dell'auto vale fino al 2027-03-01" · expected asset · got nothing
- `it-tracker-1` (typed): "Avvia un monitoraggio del peso in kg, obiettivo 70" · expected tracker · got nothing
- `it-tracker-2` (typed): "Apri un monitoraggio delle pagine lette, unità pagine" · expected tracker · got nothing
- `it-category-1` (typed): "Nuova categoria: meditazione" · expected category · got nothing
- `it-category-2` (typed): "Aggiungi una categoria yoga" · expected category · got nothing
- `it-tracker_plan-1` (typed): "Piano settimanale di lettura: finire un libro" · expected tracker_plan · got nothing
- `it-tracker_plan-2` (typed): "Piano giornaliero di meditazione: 10 minuti" · expected tracker_plan · got nothing
- `it-finance_rule-1` (typed): "Metti sempre Esselunga nella categoria spesa" · expected finance_rule · got nothing
- `it-finance_rule-2` (typed): "D'ora in poi registra le spese di Starbucks sotto caffè" · expected finance_rule · got nothing
- `it-finance_budget-2` (typed): "Il mio budget per lo svago è di 150 euro al mese" · expected finance_budget · got finance_budget, expense
- `it-finance_goal-1` (typed): "Obiettivo di risparmio: 1.500 euro per un portatile nuovo" · expected finance_goal · got nothing
- `it-finance_goal-2` (typed): "Voglio mettere da parte 800 euro per le vacanze" · expected finance_goal · got nothing
- `it-finance_subscription-1` (typed): "Pago 9,99 al mese per Spotify, il 5 di ogni mese" · expected finance_subscription · got nothing
- `it-finance_subscription-2` (typed): "Abbonamento a Netflix da 12,99 euro al mese" · expected finance_subscription · got expense
- `it-study-1` (typed): "Oggi ho studiato matematica per due ore" · expected study · got nothing
- `it-study-2` (typed): "Ho ripassato il vocabolario inglese per 30 minuti" · expected study · got nothing
- `it-workout-1` (typed): "Stamattina ho corso 5 km" · expected workout · got nothing
- `it-workout-2` (typed): "In palestra ho fatto 3 serie da 10 squat" · expected workout · got nothing
- `it-meal-1` (typed): "A pranzo ho mangiato la zuppa di lenticchie" · expected meal · got nothing
- `it-meal-2` (typed): "A colazione ho preso due uova con il pane tostato" · expected meal · got nothing
- `it-body-1` (typed): "Oggi peso 71 kg" · expected body · got nothing
- `it-body-2` (typed): "La mia massa grassa è del 18 per cento" · expected body · got nothing
- `it-vitals-1` (typed): "La mia pressione è 120/80" · expected vitals · got nothing
- `it-vitals-2` (typed): "Frequenza cardiaca a riposo di 62" · expected vitals · got nothing
- `it-finance_asset-1` (typed): "Ho 10 azioni Apple, comprate a 180 dollari ciascuna" · expected finance_asset · got nothing
- `it-finance_asset-2` (typed): "Oggi ho comprato 0,5 bitcoin" · expected finance_asset · got nothing
- `it-task-1` (typed): "Domani devo chiamare il dentista" · expected task · got nothing
- `it-task-2` (typed): "Ricordami di rinnovare il passaporto la settimana prossima" · expected task · got nothing
- `it-routine-1` (typed): "Ogni mattina mediterò per 10 minuti" · expected routine · got nothing
- `it-routine-2` (typed): "Aggiungi la routine di leggere ogni sera alle 22" · expected routine · got nothing
- `it-life_plan-1` (typed): "Nuovo progetto: ristrutturazione della cucina" · expected life_plan · got nothing
- `it-life_plan-2` (typed): "Piano di studi: imparare lo spagnolo" · expected life_plan · got nothing
- `it-life_plan_progress-1` (typed): "La ristrutturazione della cucina è al 40 %" · expected life_plan_progress · got nothing
- `it-life_plan_progress-2` (typed): "Spagnolo completato al 25 %" · expected life_plan_progress · got nothing
- `it-multi-1` (typed): "Ho corso 5 km e poi ho speso 12 euro al negozio" · expected workout, expense · got expense
- `it-multi-2` (typed): "Ho bevuto 1,5 litri d'acqua e pesavo 71 kg" · expected measure, body · got nothing
- `it-mixed-1` (mixed): "Domani verserò 500 euro in banca" · expected task · got nothing
- `it-mixed-6` (mixed): "Ho sognato che Sam mi prestava 300 euro" · expected nothing · got expense
- `it-mixed-10` (mixed): "Il mio amico ha pagato 20 euro per il taxi" · expected nothing · got expense
- `ko-expense-1` (typed): "마트에서 45,000원 썼어요" · expected expense · got nothing
- `ko-expense-2` (typed): "어젯밤에 택시비로 18,000원 냈어요" · expected expense · got nothing
- `ko-measure-2` (typed): "어젯밤에 7시간 잤어요" · expected measure · got nothing
- `ko-asset-1` (typed): "새 냉장고를 샀는데 보증이 2년이에요" · expected asset · got nothing
- `ko-asset-2` (typed): "자동차 보증은 2027-03-01까지예요" · expected asset · got nothing
- `ko-tracker-1` (typed): "체중 기록을 시작해줘, 단위는 kg, 목표는 70" · expected tracker · got nothing
- `ko-tracker-2` (typed): "읽은 페이지 기록을 만들어줘, 단위는 페이지" · expected tracker · got nothing
- `ko-category-1` (typed): "새 카테고리: 명상" · expected category · got nothing
- `ko-category-2` (typed): "요가 카테고리를 추가해줘" · expected category · got nothing
- `ko-tracker_plan-1` (typed): "독서 주간 계획: 책 한 권 끝내기" · expected tracker_plan · got nothing
- `ko-tracker_plan-2` (typed): "명상 일일 계획: 10분" · expected tracker_plan · got nothing
- `ko-finance_rule-1` (typed): "이마트는 항상 장보기 카테고리로 넣어줘" · expected finance_rule · got nothing
- `ko-finance_rule-2` (typed): "앞으로 스타벅스 지출은 커피로 기록해줘" · expected finance_rule · got nothing
- `ko-finance_budget-1` (typed): "장보기 예산은 한 달에 50만 원" · expected finance_budget · got nothing
- `ko-finance_budget-2` (typed): "여가 예산은 한 달에 15만 원으로 할래" · expected finance_budget · got nothing
- `ko-finance_goal-1` (typed): "저축 목표: 새 노트북을 위해 150만 원" · expected finance_goal · got nothing
- `ko-finance_goal-2` (typed): "휴가를 위해 80만 원을 모으고 싶어요" · expected finance_goal · got nothing
- `ko-finance_subscription-1` (typed): "스포티파이에 매달 10,900원을 내고 있어요, 매월 5일에" · expected finance_subscription · got nothing
- `ko-finance_subscription-2` (typed): "넷플릭스 월 17,000원 구독" · expected finance_subscription · got nothing
- `ko-study-1` (typed): "오늘 수학을 두 시간 공부했어요" · expected study · got nothing
- `ko-study-2` (typed): "영어 단어를 30분 복습했어요" · expected study · got nothing
- `ko-workout-1` (typed): "오늘 아침에 5km를 달렸어요" · expected workout · got nothing
- `ko-workout-2` (typed): "헬스장에서 스쿼트 10개씩 3세트 했어요" · expected workout · got nothing
- `ko-meal-1` (typed): "점심에 렌틸콩 수프를 먹었어요" · expected meal · got nothing
- `ko-meal-2` (typed): "아침으로 계란 두 개와 토스트를 먹었어요" · expected meal · got nothing
- `ko-body-1` (typed): "오늘 몸무게는 71kg이에요" · expected body · got nothing
- `ko-body-2` (typed): "체지방률은 18퍼센트예요" · expected body · got nothing
- `ko-vitals-1` (typed): "혈압이 120에 80이에요" · expected vitals · got nothing
- `ko-vitals-2` (typed): "안정 시 심박수는 62예요" · expected vitals · got nothing
- `ko-finance_asset-1` (typed): "애플 주식 10주를 가지고 있어요, 한 주에 180달러에 샀어요" · expected finance_asset · got nothing
- `ko-finance_asset-2` (typed): "오늘 비트코인 0.5개를 샀어요" · expected finance_asset · got nothing
- `ko-task-1` (typed): "내일 치과에 전화해야 해요" · expected task · got nothing
- `ko-task-2` (typed): "다음 주에 여권 갱신하는 거 알려줘" · expected task · got nothing
- `ko-routine-1` (typed): "매일 아침 10분 명상할 거예요" · expected routine · got nothing
- `ko-routine-2` (typed): "매일 저녁 10시에 책 읽는 루틴을 추가해줘" · expected routine · got nothing
- `ko-life_plan-1` (typed): "새 프로젝트: 주방 리모델링" · expected life_plan · got nothing
- `ko-life_plan-2` (typed): "학습 계획: 이탈리아어 배우기" · expected life_plan · got nothing
- `ko-life_plan_progress-1` (typed): "주방 리모델링이 40% 진행됐어요" · expected life_plan_progress · got nothing
- `ko-life_plan_progress-2` (typed): "이탈리아어는 25% 끝났어요" · expected life_plan_progress · got nothing
- `ko-multi-1` (typed): "5km를 달리고 나서 가게에서 12,000원을 썼어요" · expected workout, expense · got nothing
- `ko-multi-2` (typed): "물 1.5리터를 마시고 몸무게는 71kg이었어요" · expected measure, body · got nothing
- `ko-mixed-1` (mixed): "내일 은행에 50만 원 입금할 거예요" · expected task · got nothing
- `id-expense-1` (typed): "Aku bayar Rp45.000 di supermarket" · expected expense · got nothing
- `id-expense-2` (typed): "Tadi malam aku kasih sopir taksi Rp20.000" · expected expense · got nothing
- `id-asset-1` (typed): "Aku beli kulkas baru, garansi 2 tahun" · expected asset · got nothing
- `id-asset-2` (typed): "Garansi mobil berlaku sampai 2027-03-01" · expected asset · got nothing
- `id-tracker-1` (typed): "Mulai pelacakan berat badan dalam kg, target 70" · expected tracker · got nothing
- `id-tracker-2` (typed): "Buka pelacakan halaman yang dibaca, satuan halaman" · expected tracker · got nothing
- `id-category-1` (typed): "Kategori baru: meditasi" · expected category · got nothing
- `id-category-2` (typed): "Tambahkan kategori yoga" · expected category · got nothing
- `id-tracker_plan-1` (typed): "Rencana mingguan membaca: selesaikan satu buku" · expected tracker_plan · got nothing
- `id-tracker_plan-2` (typed): "Rencana harian meditasi: 10 menit" · expected tracker_plan · got nothing
- `id-finance_rule-1` (typed): "Selalu masukkan Indomaret ke kategori belanja" · expected finance_rule · got nothing
- `id-finance_rule-2` (typed): "Mulai sekarang catat pengeluaran Starbucks sebagai kopi" · expected finance_rule · got nothing
- `id-finance_budget-1` (typed): "Anggaran bulanan Rp500.000 untuk belanja" · expected finance_budget · got nothing
- `id-finance_budget-2` (typed): "Anggaran hiburanku Rp150.000 per bulan" · expected finance_budget · got nothing
- `id-finance_goal-1` (typed): "Target tabungan: Rp15.000.000 untuk laptop baru" · expected finance_goal · got nothing
- `id-finance_goal-2` (typed): "Aku ingin menabung Rp8.000.000 untuk liburan" · expected finance_goal · got nothing
- `id-finance_subscription-1` (typed): "Aku bayar Rp54.990 per bulan untuk Spotify, setiap tanggal 5" · expected finance_subscription · got nothing
- `id-finance_subscription-2` (typed): "Langganan Netflix Rp186.000 per bulan" · expected finance_subscription · got nothing
- `id-study-1` (typed): "Hari ini aku belajar matematika dua jam" · expected study · got nothing
- `id-study-2` (typed): "Aku mengulang kosakata bahasa Inggris selama 30 menit" · expected study · got nothing
- `id-workout-1` (typed): "Tadi pagi aku lari 5 km" · expected workout · got nothing
- `id-workout-2` (typed): "Di gym aku melakukan 3 set 10 squat" · expected workout · got nothing
- `id-meal-1` (typed): "Siang tadi aku makan sup lentil" · expected meal · got nothing
- `id-meal-2` (typed): "Sarapan tadi aku makan dua telur dan roti panggang" · expected meal · got nothing
- `id-body-1` (typed): "Hari ini berat badanku 71 kg" · expected body · got nothing
- `id-body-2` (typed): "Lemak tubuhku 18 persen" · expected body · got nothing
- `id-vitals-1` (typed): "Tekanan darahku 120/80" · expected vitals · got nothing
- `id-vitals-2` (typed): "Detak jantung istirahatku 62" · expected vitals · got nothing
- `id-finance_asset-1` (typed): "Aku punya 10 saham Apple, dibeli seharga 180 dolar per saham" · expected finance_asset · got expense
- `id-finance_asset-2` (typed): "Hari ini aku beli 0,5 bitcoin" · expected finance_asset · got nothing
- `id-task-1` (typed): "Besok aku harus menelepon dokter gigi" · expected task · got nothing
- `id-task-2` (typed): "Ingatkan aku memperpanjang paspor minggu depan" · expected task · got nothing
- `id-routine-1` (typed): "Setiap pagi aku akan meditasi 10 menit" · expected routine · got nothing
- `id-routine-2` (typed): "Tambahkan rutinitas membaca setiap malam jam 10" · expected routine · got nothing
- `id-life_plan-1` (typed): "Proyek baru: renovasi dapur" · expected life_plan · got nothing
- `id-life_plan-2` (typed): "Rencana belajar: belajar bahasa Italia" · expected life_plan · got nothing
- `id-life_plan_progress-1` (typed): "Renovasi dapur sudah selesai 40%" · expected life_plan_progress · got nothing
- `id-life_plan_progress-2` (typed): "Bahasa Italia selesai 25%" · expected life_plan_progress · got nothing
- `id-multi-1` (typed): "Aku lari 5 km lalu belanja Rp12.000 di toko" · expected workout, expense · got nothing
- `id-multi-2` (typed): "Aku minum 1,5 liter air dan beratku 71 kg" · expected measure, body · got nothing
- `id-mixed-1` (mixed): "Besok aku akan setor Rp500.000 ke bank" · expected task · got nothing
- `pl-measure-2` (typed): "Zeszłej nocy spałem 7 godzin" · expected measure · got nothing
- `pl-asset-1` (typed): "Kupiłem nową lodówkę, 2 lata gwarancji" · expected asset · got nothing
- `pl-asset-2` (typed): "Gwarancja na samochód trwa do 2027-03-01" · expected asset · got nothing
- `pl-tracker-1` (typed): "Zacznij śledzić wagę w kg, cel 70" · expected tracker · got nothing
- `pl-tracker-2` (typed): "Otwórz śledzenie przeczytanych stron, jednostka strony" · expected tracker · got nothing
- `pl-category-1` (typed): "Nowa kategoria: medytacja" · expected category · got nothing
- `pl-category-2` (typed): "Dodaj kategorię joga" · expected category · got nothing
- `pl-finance_rule-1` (typed): "Biedronkę zawsze wpisuj do kategorii zakupy spożywcze" · expected finance_rule · got nothing
- `pl-finance_rule-2` (typed): "Od teraz wydatki w Starbucksie wpisuj jako kawa" · expected finance_rule · got nothing
- `pl-finance_budget-1` (typed): "Miesięczny budżet 500 zł na zakupy spożywcze" · expected finance_budget · got nothing
- `pl-finance_budget-2` (typed): "Mój budżet na rozrywkę to 150 zł miesięcznie" · expected finance_budget · got nothing
- `pl-finance_goal-1` (typed): "Cel oszczędnościowy: 5000 zł na nowy laptop" · expected finance_goal · got nothing
- `pl-finance_goal-2` (typed): "Chcę zaoszczędzić 2000 zł na wakacje" · expected finance_goal · got nothing
- `pl-finance_subscription-1` (typed): "Płacę 19,99 miesięcznie za Spotify, piątego każdego miesiąca" · expected finance_subscription · got nothing
- `pl-finance_subscription-2` (typed): "Subskrypcja Netflixa za 43 zł miesięcznie" · expected finance_subscription · got expense
- `pl-study-1` (typed): "Dziś uczyłem się matematyki przez dwie godziny" · expected study · got nothing
- `pl-study-2` (typed): "Powtarzałem słówka z angielskiego przez 30 minut" · expected study · got nothing
- `pl-workout-1` (typed): "Dziś rano przebiegłem 5 km" · expected workout · got nothing
- `pl-workout-2` (typed): "Na siłowni zrobiłem 3 serie po 10 przysiadów" · expected workout · got nothing
- `pl-meal-1` (typed): "Na obiad zjadłem zupę z soczewicy" · expected meal · got nothing
- `pl-meal-2` (typed): "Na śniadanie zjadłem dwa jajka z tostem" · expected meal · got nothing
- `pl-body-1` (typed): "Dziś ważę 71 kg" · expected body · got nothing
- `pl-body-2` (typed): "Mam 18 procent tkanki tłuszczowej" · expected body · got nothing
- `pl-vitals-1` (typed): "Moje ciśnienie to 120/80" · expected vitals · got nothing
- `pl-vitals-2` (typed): "Tętno spoczynkowe 62" · expected vitals · got nothing
- `pl-finance_asset-1` (typed): "Mam 10 akcji Apple, kupionych po 180 dolarów za sztukę" · expected finance_asset · got expense
- `pl-finance_asset-2` (typed): "Dziś kupiłem 0,5 bitcoina" · expected finance_asset · got nothing
- `pl-task-1` (typed): "Jutro muszę zadzwonić do dentysty" · expected task · got nothing
- `pl-task-2` (typed): "Przypomnij mi o odnowieniu paszportu w przyszłym tygodniu" · expected task · got nothing
- `pl-routine-1` (typed): "Każdego ranka będę medytować 10 minut" · expected routine · got nothing
- `pl-routine-2` (typed): "Dodaj rutynę czytania każdego wieczoru o 22:00" · expected routine · got nothing
- `pl-life_plan-1` (typed): "Nowy projekt: remont kuchni" · expected life_plan · got nothing
- `pl-life_plan-2` (typed): "Plan nauki: nauczyć się włoskiego" · expected life_plan · got tracker_plan
- `pl-life_plan_progress-1` (typed): "Remont kuchni jest ukończony w 40%" · expected life_plan_progress · got nothing
- `pl-life_plan_progress-2` (typed): "Włoski ukończony w 25%" · expected life_plan_progress · got nothing
- `pl-multi-1` (typed): "Przebiegłem 5 km, a potem wydałem 12 zł w sklepie" · expected workout, expense · got expense
- `pl-multi-2` (typed): "Wypiłem 1,5 litra wody i zważyłem 71 kg" · expected measure, body · got nothing
- `pl-mixed-1` (mixed): "Jutro wpłacę 500 zł do banku" · expected task · got nothing
- `pl-mixed-6` (mixed): "Śniło mi się, że Sam pożyczył mi 300 zł" · expected nothing · got expense
- `pl-mixed-9` (mixed): "Gdybym kupił telefon za 3000 zł, to byłoby za dużo" · expected nothing · got expense
- `pl-mixed-10` (mixed): "Mój kolega zapłacił 20 zł za taksówkę" · expected nothing · got expense
- `hi-expense-1` (typed): "मैंने सुपरमार्केट में 450 रुपये दिए" · expected expense · got nothing
- `hi-expense-2` (typed): "कल रात टैक्सी वाले को 200 रुपये दिए" · expected expense · got nothing
- `hi-asset-1` (typed): "मैंने नया फ्रिज खरीदा, 2 साल की वारंटी है" · expected asset · got nothing
- `hi-asset-2` (typed): "कार की वारंटी 2027-03-01 तक है" · expected asset · got nothing
- `hi-tracker-1` (typed): "वज़न का ट्रैकर शुरू करो, किलो में, लक्ष्य 70" · expected tracker · got nothing
- `hi-tracker-2` (typed): "पढ़े गए पन्नों का ट्रैकर बनाओ, इकाई पन्ने" · expected tracker · got nothing
- `hi-category-1` (typed): "नई श्रेणी: ध्यान" · expected category · got nothing
- `hi-category-2` (typed): "योग की श्रेणी जोड़ो" · expected category · got nothing
- `hi-tracker_plan-1` (typed): "पढ़ाई के लिए साप्ताहिक योजना: एक किताब पूरी करना" · expected tracker_plan · got nothing
- `hi-tracker_plan-2` (typed): "ध्यान के लिए दैनिक योजना: 10 मिनट" · expected tracker_plan · got nothing
- `hi-finance_rule-1` (typed): "बिगबास्केट को हमेशा किराना श्रेणी में रखो" · expected finance_rule · got nothing
- `hi-finance_rule-2` (typed): "अब से स्टारबक्स के खर्च कॉफ़ी में लिखो" · expected finance_rule · got nothing
- `hi-finance_budget-1` (typed): "किराने के लिए महीने का बजट 5000 रुपये" · expected finance_budget · got nothing
- `hi-finance_budget-2` (typed): "मनोरंजन का मेरा बजट महीने में 1500 रुपये है" · expected finance_budget · got nothing
- `hi-finance_goal-1` (typed): "बचत लक्ष्य: नए लैपटॉप के लिए 60000 रुपये" · expected finance_goal · got nothing
- `hi-finance_goal-2` (typed): "मैं छुट्टियों के लिए 20000 रुपये बचाना चाहता हूँ" · expected finance_goal · got nothing
- `hi-finance_subscription-1` (typed): "मैं स्पॉटिफ़ाई के लिए हर महीने 119 रुपये देता हूँ, हर महीने की 5 तारीख को" · expected finance_subscription · got nothing
- `hi-finance_subscription-2` (typed): "नेटफ्लिक्स की सदस्यता हर महीने 199 रुपये" · expected finance_subscription · got nothing
- `hi-study-1` (typed): "आज मैंने दो घंटे गणित पढ़ी" · expected study · got nothing
- `hi-study-2` (typed): "मैंने 30 मिनट अंग्रेज़ी के शब्द दोहराए" · expected study · got nothing
- `hi-workout-1` (typed): "आज सुबह मैंने 5 किलोमीटर दौड़ लगाई" · expected workout · got nothing
- `hi-workout-2` (typed): "जिम में मैंने 10 स्क्वाट के 3 सेट किए" · expected workout · got nothing
- `hi-meal-1` (typed): "दोपहर में मैंने मसूर की दाल पी" · expected meal · got nothing
- `hi-meal-2` (typed): "नाश्ते में मैंने दो अंडे और टोस्ट खाए" · expected meal · got nothing
- `hi-body-1` (typed): "आज मेरा वज़न 71 किलो है" · expected body · got nothing
- `hi-body-2` (typed): "मेरी शरीर की चर्बी 18 प्रतिशत है" · expected body · got nothing
- `hi-vitals-1` (typed): "मेरा रक्तचाप 120/80 है" · expected vitals · got nothing
- `hi-vitals-2` (typed): "आराम की हालत में दिल की धड़कन 62 है" · expected vitals · got nothing
- `hi-finance_asset-1` (typed): "मेरे पास ऐपल के 10 शेयर हैं, 180 डॉलर प्रति शेयर पर खरीदे थे" · expected finance_asset · got nothing
- `hi-finance_asset-2` (typed): "आज मैंने 0.5 बिटकॉइन खरीदा" · expected finance_asset · got nothing
- `hi-task-1` (typed): "कल मुझे दंत चिकित्सक को फ़ोन करना है" · expected task · got nothing
- `hi-task-2` (typed): "मुझे अगले हफ़्ते पासपोर्ट नवीनीकरण याद दिलाना" · expected task · got nothing
- `hi-routine-1` (typed): "हर सुबह मैं 10 मिनट ध्यान करूँगा" · expected routine · got nothing
- `hi-routine-2` (typed): "हर रात 10 बजे पढ़ने की दिनचर्या जोड़ो" · expected routine · got nothing
- `hi-life_plan-1` (typed): "नया प्रोजेक्ट: रसोई का नवीनीकरण" · expected life_plan · got nothing
- `hi-life_plan-2` (typed): "शिक्षा योजना: इतालवी भाषा सीखना" · expected life_plan · got nothing
- `hi-life_plan_progress-1` (typed): "रसोई का नवीनीकरण 40 प्रतिशत हो गया" · expected life_plan_progress · got nothing
- `hi-life_plan_progress-2` (typed): "इतालवी 25 प्रतिशत पूरी हुई" · expected life_plan_progress · got nothing
- `hi-multi-1` (typed): "मैं 5 किलोमीटर दौड़ा और फिर दुकान पर 120 रुपये खर्च किए" · expected workout, expense · got nothing
- `hi-multi-2` (typed): "मैंने 1.5 लीटर पानी पिया और वज़न 71 किलो था" · expected measure, body · got nothing
- `hi-mixed-1` (mixed): "कल मैं बैंक में 5000 रुपये जमा करूँगा" · expected task · got nothing
- `zh-Hans-asset-1` (typed): "我买了一台新冰箱，保修两年" · expected asset · got nothing
- `zh-Hans-asset-2` (typed): "汽车保修到2027-03-01" · expected asset · got nothing
- `zh-Hans-tracker-1` (typed): "开始记录体重，单位公斤，目标70" · expected tracker · got nothing
- `zh-Hans-tracker-2` (typed): "新建一个阅读页数的记录，单位是页" · expected tracker · got nothing
- `zh-Hans-category-1` (typed): "新分类：冥想" · expected category · got nothing
- `zh-Hans-category-2` (typed): "添加一个瑜伽分类" · expected category · got nothing
- `zh-Hans-tracker_plan-1` (typed): "阅读周计划：读完一本书" · expected tracker_plan · got nothing
- `zh-Hans-tracker_plan-2` (typed): "冥想每日计划：10分钟" · expected tracker_plan · got nothing
- `zh-Hans-finance_rule-1` (typed): "永远把盒马归到买菜分类" · expected finance_rule · got nothing
- `zh-Hans-finance_rule-2` (typed): "以后星巴克的支出记在咖啡下面" · expected finance_rule · got nothing
- `zh-Hans-finance_budget-1` (typed): "买菜每月预算500元" · expected finance_budget · got nothing
- `zh-Hans-finance_budget-2` (typed): "我的娱乐预算是每月150元" · expected finance_budget · got nothing
- `zh-Hans-finance_goal-1` (typed): "储蓄目标：为新电脑存6000元" · expected finance_goal · got nothing
- `zh-Hans-finance_goal-2` (typed): "我想为假期存2000元" · expected finance_goal · got nothing
- `zh-Hans-finance_subscription-1` (typed): "我每月给Spotify付15元，每月5号扣款" · expected finance_subscription · got expense
- `zh-Hans-finance_subscription-2` (typed): "Netflix会员每月68元" · expected finance_subscription · got expense
- `zh-Hans-study-1` (typed): "今天学了两个小时数学" · expected study · got nothing
- `zh-Hans-study-2` (typed): "复习了30分钟英语单词" · expected study · got nothing
- `zh-Hans-workout-1` (typed): "今天早上跑了5公里" · expected workout · got nothing
- `zh-Hans-workout-2` (typed): "在健身房做了3组每组10个深蹲" · expected workout · got nothing
- `zh-Hans-meal-1` (typed): "中午喝了扁豆汤" · expected meal · got nothing
- `zh-Hans-meal-2` (typed): "早饭吃了两个鸡蛋和吐司" · expected meal · got nothing
- `zh-Hans-body-1` (typed): "今天体重71公斤" · expected body · got nothing
- `zh-Hans-body-2` (typed): "我的体脂率是18%" · expected body · got nothing
- `zh-Hans-vitals-1` (typed): "我的血压是120/80" · expected vitals · got nothing
- `zh-Hans-vitals-2` (typed): "静息心率62" · expected vitals · got nothing
- `zh-Hans-finance_asset-1` (typed): "我有10股苹果股票，每股180美元买的" · expected finance_asset · got nothing
- `zh-Hans-finance_asset-2` (typed): "今天买了0.5个比特币" · expected finance_asset · got nothing
- `zh-Hans-task-1` (typed): "明天我得给牙医打电话" · expected task · got nothing
- `zh-Hans-task-2` (typed): "提醒我下周更新护照" · expected task · got nothing
- `zh-Hans-routine-1` (typed): "每天早上我都会冥想10分钟" · expected routine · got nothing
- `zh-Hans-routine-2` (typed): "添加一个每晚10点读书的习惯" · expected routine · got nothing
- `zh-Hans-life_plan-1` (typed): "新项目：厨房装修" · expected life_plan · got nothing
- `zh-Hans-life_plan-2` (typed): "学习计划：学意大利语" · expected life_plan · got nothing
- `zh-Hans-life_plan_progress-1` (typed): "厨房装修已经完成了40%" · expected life_plan_progress · got nothing
- `zh-Hans-life_plan_progress-2` (typed): "意大利语学完了25%" · expected life_plan_progress · got nothing
- `zh-Hans-multi-1` (typed): "我跑了5公里，然后在店里花了12元" · expected workout, expense · got expense
- `zh-Hans-multi-2` (typed): "我喝了1.5升水，体重71公斤" · expected measure, body · got nothing
- `zh-Hans-mixed-1` (mixed): "明天我要往银行存500元" · expected task · got nothing
- `zh-Hans-mixed-6` (mixed): "我梦见山姆借给我300元" · expected nothing · got expense
- `zh-Hans-mixed-7` (mixed): "咖啡是6.5元，不是6元" · expected nothing · got expense
