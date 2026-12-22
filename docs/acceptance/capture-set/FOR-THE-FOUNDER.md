# What this needs from people

Nothing has been collected yet. An assistant cannot produce this set: the sentences, voices and labels must come from people.

## The small trial (your decision, 2026-12-22)

Turkish and English first, 20 examples each. The other 12 languages are decided later. No spending is approved: contributors are unpaid. **Nothing is collected before the form's [BRACKETED] places are filled and you have decided to start.** No sample is collected in the repository work.

Texts are in `trial/`: the invitation and the permission form in all 14 languages, and the labeller pledge in Turkish and English. The 12 other languages are machine-written and wait for a native reader (see the table below).

The form has Part A (information) and Part B (consent) on one sheet with two signatures; own boxes for voice and for health sentences; samples on an encrypted disk in Türkiye, not in Drive; labellers get a copy with a code instead of the name and sign the pledge; deleted from working disk at once and from backups within 30 days after a withdrawal; 18 and over.

In this order:

1. **Form ready.** Fill the placeholders (trade name and address; the address for sending back in the invitation) and set up the encrypted disk. The register of signed forms and the name-to-code list stay on that disk, apart from the data.
2. **Invitations.** Send the invitation with the form.
3. **Samples.** Accept a sample only with both signatures. Keep samples outside the repository (`README.md`).
4. **Labels.** Two labellers and one adjudicator per language, as in `LABELLING-GUIDE.md`; each signs the pledge first; none of them contributes the examples they label. Labellers who live outside Türkiye wait for the transfer contract, because the form promises that nothing leaves Türkiye. The form also says only you open the disk: if another named person does, change sentence A3 first.

Split of the 20 per language: 7 text, 7 voice, 3 image, 3 mixed, the full set's 2:2:1:1 rounded to 20. Each person is asked for 6 (2, 2, 1, 1), so four people per language cover it with 4 spares.

The checker runs on the trial as it is. It will report the set incomplete (exit code 2, `SHORT` lines), which is expected; what matters is that there is no `ERROR` line. It also needs the development list filled in.

## Who, per language (14 languages)

- 2 native-speaker labellers, working alone.
- 1 third native speaker who decides disagreements.
- Contributors who write, speak and photograph. Proposal: at least 5 people who are not labellers, so one person's habits do not decide a result.
- One person across all languages who keeps the permission register and runs the checker, and does not develop the capture feature.

## Texts per language (state 2026-12-23)

| Language | Invitation | Form | Pledge | Still needed from a person |
|---|---|---|---|---|
| tr, en | written | written | written | one reading by a native speaker each |
| es, pt-BR, de, fr, it, ja, ar, ko, id, pl, hi, zh-Hans | written | written | not yet | one native reader per language corrects the invitation and form; the pledge is translated when the language starts |

The structure test `test_trial_texts.py` fails if one language lacks a part, a box, a signature line or a placeholder. It cannot judge how the words read: that is the native reader's work.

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

## The permission form contains

Part A, information: who collects and how to contact them; what is taken and why (no model training); that a voice identifies a person and sentences may touch health; who sees it and where it is kept (encrypted disk in Türkiye, labellers get a coded copy and sign the pledge); that nothing goes abroad or to an AI company without asking again, naming company, country and retention; how long it is kept (12 months); rights and withdrawal (working disk at once, backups within 30 days; the EU point); payment (none). First signature.

Part B, consent: one box each for text, voice, image, mixed and health; the statements (18 or over, made it myself, no other person's data or real secrets). Second signature and the pseudonym (`p-...`, the same one if the person also labels). The name-to-pseudonym list is kept separately from the data.

In `permissions.json`, `signed_form` is only a reference to where the signed form is kept.

## What can start now

- Read and correct the labelling guide.
- Fill the placeholders in the permission form (`trial/`).
- Set up the encrypted disk in Türkiye with named access.
- Write the development list (people and event families used so far in development).
- Find the people, language by language; a finished language can be tested on its own.
- After the form is checked: the trial above.

## Your decisions

Whether to pay contributors and labellers, the signing of the transfer contract that later allows other storage, and the day the first invitation goes out.
