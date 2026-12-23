# Capture acceptance set (L2-089)

The blind set behind roadmap section 4.3: 14 languages, at least 300 examples each (100 text, 100 real voice, 50 selected image, 50 mixed or misleading), 4,200 in total, with source permission, two independent labels and no overlap with development.

**Status: preparation only. No example has been collected.** L2-089 stays PART until people have written, recorded and labelled the set.

| File | What it is |
|---|---|
| `LABELLING-GUIDE.md` | Rules for contributors and labellers |
| `FOR-THE-FOUNDER.md` | People, hours, permission form, what can start now |
| `example.schema.json` | One example (one JSON line) |
| `templates/` | Synthetic example, permission register, empty development list |
| `trial/` | Invitation and permission form in all 14 languages, labeller pledge in Turkish and English |
| `check_capture_set.py`, `test_check_capture_set.py`, `test_trial_texts.py` | Checker and its tests; structure test of the 14-language trial texts |

## The data stays outside the repository

A set that developers or coding assistants can read is not blind. Keep it on an encrypted disk in Türkiye with named access only, outside every git checkout and not in a cloud folder (until a transfer contract exists). Nothing from it is committed, pasted into a chat or sent to a model before its label is fixed.

Run from this folder:

```
python3 check_capture_set.py <data folder> --init
python3 check_capture_set.py <data folder> --development-list <dev.json>
python3 -B -m unittest test_check_capture_set test_trial_texts
```

`--init` creates `examples/<language>/<channel>.jsonl`, `media/<language>/` and `permissions.json`. `<dev.json>` lists the `person_ids` and `event_families` used in development (start from `templates/development-list.json`); while either list is empty or the file is missing, the set is never complete. Every example states `first_model_run_at`: the time, or `never` if no model has seen it. Exit code: 0 complete, 1 violations, 2 no violation but incomplete.

Examples marked `synthetic: true` are checked but never counted. Never clear that mark on a fixture.

## What the checker enforces from the permission form

The boxes of the signed form go into `permissions.json`: `channels` holds the ticked boxes (`text`, `voice`, `image`, `mixed`) and `health_consent` the health box. Every example states `health` (true if it contains or is about health). It is refused if: `health` is true and the health box is empty; `health` is false but a label has area `health`, or a body measure (sleep, steps, workouts, food or water amounts, caffeine, mood, energy) in any area, or the risk group is health; the example carries sound (spoken origin, a transcript, or an audio or video file) in any channel and the voice box is empty.

## What the checker does not prove

- Health that is not a measure: weight, pulse, blood pressure, medicine, cycle and food amounts have no metric in the app's list, so only the area a labeller gives them marks them. The guide tells labellers to give them area `health`; the checker cannot see a wrong area.
- That a media file is what its name says: any file that is not a known still image is treated as sound.
- That a person really wrote, spoke or signed anything, or that two labellers worked apart.
- That the development list is complete.
- Near-duplicates by meaning or across languages: it compares character trigrams (similarity 0.8 or more, digit values ignored; strings under 8 characters exactly) with each other and with strings in `lib`, `test`, `integration_test`, the Rust sources and tests, and Supabase functions. Voice and image are compared through their transcript only.
