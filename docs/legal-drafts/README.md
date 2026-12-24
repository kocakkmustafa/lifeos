# Legal text drafts

Drafts only. Nothing in this folder is in force, linked in the app or part of a published page. It stands outside `docs/legal/` because every file in that folder is served as a page.

## Subscription terms (`subscription-terms/`)

One file per language, 14 languages, the same keys in each. Turkish is the reference text.

| Part | Use |
|---|---|
| `terms` | The subscription terms: plan, price, period and renewal, trial, cancelling, refund and right of withdrawal, earlier plans, restoring and support, liability, applicable law. When published they replace sections 3 (subscriptions), 6 (liability) and 8 (applicable law) of the Terms of Service. |
| `purchase_screen` | Short wording for the purchase screen, readable before the purchase button. `{price}` is the price text the store returns; the app never contains a price. |

`values.json` is the one place for the two values that are still empty: the reference price and the provider line. In the language files they appear only as `{{PREMIUM_MONTHLY_PRICE}}` (key `price-reference`) and `{{PROVIDER}}` (key `provider`).

`test/features/legal/subscription_terms_draft_test.dart` fails when a draft is linked, when its text or an unfilled placeholder reaches a published page or the app texts, or when the languages differ in keys, links or placeholders.

## Publishing (subscription terms)

Check on that day, against the version being released:

1. Both values are filled in. `price-reference` is for the web page only; the text shown inside the app leaves that line out.
2. The app offers the monthly plan only; earlier plans can be restored.
3. PDF and CSV export are free from every screen that offers them; the doctor report is Premium. If the version has a further Premium feature, `plan-content` names it.
4. The app shows the daily limit of the AI features, if that version has them.
5. The purchase screen shows the `purchase_screen` wording before the button, including the request for an immediate start.
6. The store shows the same period, renewal and trial as the text.
7. The store links and the paths for cancelling still work.

Then, in one change: move the text into the app texts and the published pages, remove `draft-notice`, and delete the draft folder together with its guard test.

## Privacy policy (`privacy/`)

One file per language, 14 languages, the same keys in each. Turkish is the reference text. Part `privacy` holds the whole policy, deletion included; when published it is the one source for the app texts (`legalPrivacy*`) and the web page, so both say the same.

Sentences that start with `[OPEN] ` are choices that are not decided yet. Before publishing each one is either decided and loses the mark, or removed.

`test/features/legal/privacy_draft_test.dart` fails when the draft is linked or bundled, when its text or an open mark reaches a published page or the app texts, or when the languages differ in keys, numbers, open marks or the names of app screens. Sentences the published deletion page already says are allowed there.

Check on publishing day, against the version being released:

1. Every period in the text is applied that day by the server or by the provider setting it names: `ai-period`, `consent-assistants`, `delete-stays`, `delete-trial`, `crash-period` and `support-period`.
2. Sync, online AI and outside assistants: `sync-off`, `ai-off` and `assistants-off` still describe the version; if a feature is offered, its line goes and the rest of its section stays. The same holds for `others-public`.
3. The four consents, the screen names and the paths still match the app.
