# What this needs from people

Nothing has been collected yet. An assistant cannot produce this set: the sentences, voices and labels must come from people.

## The small trial (your decision, 2026-12-22)

Turkish and English first, 20 examples each. The other 12 languages are decided later. No spending is approved: contributors are unpaid, and a paid legal check or paid labellers need your word first. **Nothing is collected before the permission form is checked.**

Texts are in `trial/`: the invitation and the permission form, each in Turkish and English.

In this order:

1. **Form checked.** Fill the placeholders in the form (contact, who has access, storage place, providers and countries, retention, deleting provider copies), confirm "no model training", have a lawyer check it, then remove its draft line.
2. **Invitations.** Fill the address for sending back and send the invitation with the checked form.
3. **Samples.** Accept a sample only with a signed form. Keep samples outside the repository (`README.md`).
4. **Labels.** Two labellers and one adjudicator per language, as in `LABELLING-GUIDE.md`; none of them contributes the examples they label.

Split of the 20 per language: 7 text, 7 voice, 3 image, 3 mixed, the full set's 2:2:1:1 rounded to 20. Each person is asked for 6 (2, 2, 1, 1), so four people per language cover it with 4 spares.

The checker runs on the trial as it is. It will report the set incomplete (exit code 2, `SHORT` lines), which is expected; what matters is that there is no `ERROR` line. It also needs the development list filled in.

## Who, per language (14 languages)

- 2 native-speaker labellers, working alone.
- 1 third native speaker who decides disagreements.
- Contributors who write, speak and photograph. Proposal: at least 5 people who are not labellers, so one person's habits do not decide a result.
- One person across all languages who keeps the permission register and runs the checker, and does not develop the capture feature.

## Hours (estimate, not measured)

Per language, 300 examples:

| Work | Assumption | Hours |
|---|---|---|
| Writing, recording, photographing | 1.5 min text, 2 min voice, 4 min image, 3 min mixed | 11.7 |
| Typing voice transcripts | 1.5 min x 100 | 2.5 |
| Two labellers | 2 min x 300 x 2 | 20 |
| Deciding disagreements | 15% disagree, 3 min each | 2.3 |
| Labellers and adjudicator: reading the guide, trial round | 2 h x 3 people | 6 |
| Contributors: reading the guide and the permission form | 1 h x 5 people | 5 |
| **Total** | | **about 47** |

For 14 languages about 660 hours, plus coordination and replacements (rejected or withdrawn examples; collect about 10% extra). Every figure in the "Assumption" column is a guess: run 20 trial examples in one language first and correct the table. No price is given; paying anyone is your decision.

4,200 is the floor. The roadmap's 0.5% wrong-record claim needs at least 600 suitable writes with zero errors, and a thin language or risk slice stays "not verified".

## The permission form must contain

1. Who collects (Yula Lab) and how to contact them.
2. What is taken: typed sentences, voice recordings, selected images, and the channels covered.
3. Purpose: testing how accurately LifeOS records entries. State whether model training is allowed; proposed: no.
4. Who sees it, where it is stored, and that test runs may send it to named AI or speech providers (list them and their countries).
5. How long it is kept.
6. That it can be withdrawn at any time, how, and that the data is then deleted.
7. That the contributor is an adult, made the material themselves, and includes no other person's data or real secrets.
8. Payment or none.
9. Date, signature, and the pseudonym (`p-...`, the same one if the person also labels). The name-to-pseudonym list is kept separately from the data.

Voice is personal data and can identify a person. Have a lawyer check the form and the transfer to providers (KVKK, GDPR and the law of the other countries) before the first recording.

In `permissions.json`, `signed_form` is only a reference to where the signed form is kept.

## What can start now

- Read and correct the labelling guide.
- Fill the placeholders in the drafted permission form (`trial/`) and send it for legal review.
- Choose a private storage place with named access.
- Write the development list (people and event families used so far in development).
- Find the people, language by language; a finished language can be tested on its own.
- After the form is checked: the trial above.

## Your decisions

Whether to pay contributors and labellers, the legal review, and where the data is stored.
