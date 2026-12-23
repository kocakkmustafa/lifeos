#!/usr/bin/env python3
"""Checker for the L2-089 capture acceptance set (standard library only).

Exit code: 0 acceptance counts met with no violation, 1 violations,
2 no violation but the set is still incomplete.
"""
import argparse
import collections
import datetime
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
SCHEMA = json.loads((HERE / "example.schema.json").read_text(encoding="utf-8"))
LANGUAGES = SCHEMA["properties"]["language"]["enum"]
CHANNEL_MINIMUM = {"text": 100, "voice": 100, "image": 50, "mixed": 50}
REQUIRED_CASES = ["punctuation", "background_noise", "two_times",
                  "past_negation", "broken_image", "code_switch", "language_specific"]
CASE_CHANNEL = {"background_noise": "voice", "broken_image": "image"}
# Numeric kinds of lib/domain/narrative/narrative_item.dart, the only metrics
# registry_validator.dart accepts: (unit, min, max, whole number).
METRICS = {
    "sleep_hours": ("h", 0, 24, False), "water_ml": ("ml", 0, 10000, False),
    "caffeine_count": ("count", 0, 30, True), "calories": ("kcal", 0, 10000, False),
    "workout_minutes": ("min", 0, 1440, False), "steps": ("count", 0, 200000, True),
    "study_minutes": ("min", 0, 1440, False), "mood_score": ("score5", 1, 5, True),
    "energy_score": ("score5", 1, 5, True),
}
TYPE_FIELDS = {"movement": {"amount_minor", "currency", "direction"},
               "measurement": {"metric", "unit", "value", "absent"},
               "asset": {"amount_minor", "currency"}}
# A media file counts as sound unless it is a known still image: the file name
# is the contributor's, so an unknown or misleading extension must not hide sound.
STILL_IMAGES = {".jpg", ".jpeg", ".png", ".heic", ".heif", ".webp", ".gif", ".bmp",
                ".tif", ".tiff"}
# Every measure of the body counts as health, whatever area a labeller gave it.
HEALTH_METRICS = set(METRICS) - {"study_minutes"}
BOXES = {"text", "voice", "image", "mixed"}
ORIGIN = {"text": "written_by_contributor", "voice": "spoken_by_contributor",
          "image": "image_by_contributor"}  # mixed takes any of them
NEEDED = {"written_by_contributor": ["text"],
          "spoken_by_contributor": ["media_path", "media_sha256", "transcript"],
          "image_by_contributor": ["media_path", "media_sha256"]}
SIMILARITY = 0.8
MIN_FUZZY_LENGTH = 8  # shorter strings are compared exactly


def impossible(value):
    """A date or clock time of the right shape that does not exist."""
    day = re.match(r"\d{4}-\d{2}-\d{2}", value)
    if day:
        try:
            datetime.date.fromisoformat(day[0])
        except ValueError:
            return True
    clocks = re.findall(r"(\d{2}):(\d{2})(?::(\d{2}))?", value[10:] if day else value)
    return any(int(h) > 23 or int(m) > 59 or int(s or 0) > 59 for h, m, s in clocks)


def validate(value, schema, path="$"):
    """The subset of JSON Schema that example.schema.json uses."""
    if "$ref" in schema:
        schema = SCHEMA["$defs"][schema["$ref"].rsplit("/", 1)[1]]
    if "enum" in schema:
        return [] if value in schema["enum"] else [f"{path}: not one of the allowed values"]
    kind = schema["type"]
    types = {"object": dict, "array": list, "string": str, "boolean": bool,
             "integer": int, "number": (int, float)}
    if not isinstance(value, types[kind]) or (kind != "boolean" and isinstance(value, bool)):
        return [f"{path}: expected {kind}"]
    errors = []
    if kind == "object":
        properties = schema.get("properties", {})
        errors += [f"{path}.{k}: missing" for k in schema.get("required", []) if k not in value]
        for key, item in value.items():
            if key in properties:
                errors += validate(item, properties[key], f"{path}.{key}")
            elif schema.get("additionalProperties") is False:
                errors.append(f"{path}.{key}: unknown field")
    elif kind == "array":
        for index, item in enumerate(value):
            errors += validate(item, schema["items"], f"{path}[{index}]")
    elif kind == "string":
        if len(value) < schema.get("minLength", 0):
            errors.append(f"{path}: too short")
        if "pattern" in schema and not re.fullmatch(schema["pattern"].strip("^$"), value, re.ASCII):
            errors.append(f"{path}: wrong format")
        elif r"\d{2}" in schema.get("pattern", "") and impossible(value):
            errors.append(f"{path}: no such date or time")
    elif "minimum" in schema and value < schema["minimum"]:
        errors.append(f"{path}: below {schema['minimum']}")
    return errors


def same_number(value):
    """6.0 is 6; true stays apart from 1."""
    return int(value) if isinstance(value, float) and value.is_integer() else value


def comparable(answer):
    """Answer without free text and without event order, for agreement."""
    events = sorted(json.dumps({k: same_number(v) for k, v in e.items() if k != "quote"}, sort_keys=True)
                    for e in answer["events"])
    return answer["decision"], events, sorted(answer.get("ask_about", []))


def check_measurement(event, where):
    metric = event["metric"]
    unit, low, high, whole = METRICS[metric]
    errors = []
    if event["unit"] != unit:
        errors.append(f"{where}: unit of {metric} is {unit}")
    if "value" in event:
        value = event["value"]
        if not low <= value <= high:  # also refuses NaN and infinity
            errors.append(f"{where}: {metric} value out of range")
        elif whole and value != int(value):
            errors.append(f"{where}: {metric} needs a whole number")
    return errors


def check_risk(group, answer):
    """The risk group must not contradict the final answer."""
    events = answer["events"]
    if answer["decision"] == "ask":
        allowed = {"must_ask", "delete_or_overwrite"}
    elif any(e["area"] == "health" for e in events):
        allowed = {"health"}
    elif any(e["type"] == "movement" or "amount_minor" in e for e in events):
        allowed = {"money"}
    elif any(e.get("absent") for e in events):
        allowed = {"time", "negation"}
    else:
        allowed = {"standard", "money", "health", "time", "negation"}
    if group in allowed:
        return []
    return [f"risk_group: {group} does not fit the final answer"]


def check_answer(answer, where):
    errors = []
    decision, events = answer["decision"], answer["events"]
    if decision == "record" and not events:
        errors.append(f"{where}: record needs at least one event")
    if decision == "nothing" and events:
        errors.append(f"{where}: nothing must have no event")
    if decision == "ask" and not answer.get("ask_about"):
        errors.append(f"{where}: ask needs ask_about")
    if decision != "ask" and answer.get("ask_about"):
        errors.append(f"{where}: ask_about only with ask")
    for event in events:
        kind = event["type"]
        extra = event.keys() - {"area", "type", "when", "quote"} - TYPE_FIELDS.get(kind, set())
        if extra:
            errors.append(f"{where}: {kind} does not take {', '.join(sorted(extra))}")
        if kind == "movement":
            if not {"amount_minor", "currency", "direction"} <= event.keys():
                errors.append(f"{where}: movement needs amount_minor, currency, direction")
            if event["area"] != "finance":
                errors.append(f"{where}: movement belongs to finance")
        if kind == "asset" and ("amount_minor" in event) != ("currency" in event):
            errors.append(f"{where}: asset needs amount_minor and currency together")
        if kind == "measurement":
            if not {"metric", "unit"} <= event.keys():
                errors.append(f"{where}: measurement needs metric and unit")
            else:
                errors += check_measurement(event, where)
            if ("value" in event) == (event.get("absent") is True):
                errors.append(f"{where}: measurement needs value or absent, not both")
        when = event["when"]
        if when["precision"] != "unknown" and "date" not in when:
            errors.append(f"{where}: date missing")
        if (when["precision"] == "minute") != ("time" in when):
            errors.append(f"{where}: time goes with precision minute only")
        if (when["precision"] == "period") != ("period" in when):
            errors.append(f"{where}: period goes with precision period only")
    return errors


def has_sound(example):
    """A recording, a transcript or an audio or video file, in any channel."""
    given = example["input"]
    media = given.get("media_path")
    return (example["source"]["origin"] == "spoken_by_contributor" or "transcript" in given
            or (media is not None and Path(media).suffix.lower() not in STILL_IMAGES))


def check_example(example, permissions, development, data_dir):
    errors = validate(example, SCHEMA)
    if errors:
        return errors
    channel, given, source = example["channel"], example["input"], example["source"]
    origin = ORIGIN.get(channel, source["origin"])
    errors += [f"input.{k}: required for {channel}, {origin}"
               for k in NEEDED[origin] if k not in given]
    if source["origin"] != origin:
        errors.append(f"source.origin does not fit channel {channel}")
    if "media_path" in given:
        media = (data_dir / given["media_path"]).resolve()
        if not media.is_relative_to(data_dir.resolve()) or not media.is_file():
            errors.append("input.media_path: file not found in the data folder")
        elif hashlib.sha256(media.read_bytes()).hexdigest() != given.get("media_sha256"):
            errors.append("input.media_sha256: does not match the file")

    permission = permissions.get(source["permission_id"])
    if permission is None:
        errors.append("permission: no record")
    else:
        if permission.get("person_id") != example["person_id"]:
            errors.append("permission: belongs to another person")
        if channel not in permission.get("channels", []):
            errors.append("permission: channel not covered")
        # The voice box is its own consent: any sound needs it, whatever the channel.
        if has_sound(example) and "voice" not in permission.get("channels", []):
            errors.append("permission: voice box not ticked")
        if example["health"] and permission.get("health_consent") is not True:
            errors.append("permission: health box not ticked")
        if permission.get("withdrawn_on"):
            errors.append("permission: withdrawn, remove the example")
        granted = permission.get("granted_on")
        if validate(granted, {"$ref": "#/$defs/date"}) or granted > source["collected_on"]:
            errors.append("permission: not granted before collection")
        if not permission.get("signed_form"):
            errors.append("permission: signed form reference missing")

    if not example["health"] and (example["risk_group"] == "health" or any(
            e["area"] == "health" or e.get("metric") in HEALTH_METRICS
            for key in ("labeller_1", "labeller_2", "final")
            for e in example[key]["answer"]["events"])):
        errors.append("health: marked false but a label or the risk group is about health")

    first, second, final = example["labeller_1"], example["labeller_2"], example["final"]
    if first["labeller_id"] == second["labeller_id"]:
        errors.append("labels: the two labellers are the same person")
    if example["person_id"] in (first["labeller_id"], second["labeller_id"],
                                final.get("adjudicator_id")):
        errors.append("labels: the contributor may not label their own example")
    for name, answer in (("labeller_1", first["answer"]), ("labeller_2", second["answer"]),
                         ("final", final["answer"])):
        errors += check_answer(answer, name)
    agree = comparable(first["answer"]) == comparable(second["answer"])
    resolution = final["resolution"]
    if resolution == "agreed":
        if not agree or comparable(final["answer"]) != comparable(first["answer"]):
            errors.append("final: marked agreed but the answers differ")
    elif agree:
        errors.append(f"final: marked {resolution} but the labellers agree")
    if resolution == "adjudicated" and final.get("adjudicator_id") in (
            None, first["labeller_id"], second["labeller_id"]):
        errors.append("final: adjudication needs a third person")
    if resolution == "unresolved" and final["answer"]["decision"] != "ask":
        errors.append("final: an unresolved example must be ask")
    fixed = final["fixed_at"]
    if fixed < max(first["labelled_at"], second["labelled_at"]):
        errors.append("final: fixed before both labels existed")
    seen = example["first_model_run_at"]
    if seen != "never" and seen <= fixed:
        errors.append("final: a model saw the example before the label was fixed")
    errors += check_risk(example["risk_group"], final["answer"])

    if example["person_id"] in development["person_ids"]:
        errors.append("overlap: person is on the development list")
    if example["event_family"] in development["event_families"]:
        errors.append("overlap: event family is on the development list")
    return errors


def normalise(text):
    """Case, spacing, punctuation and digit values do not make a new sentence."""
    text = unicodedata.normalize("NFKC", text).replace("İ", "i").casefold().replace("ı", "i")
    kept = "".join("0" if unicodedata.category(c) == "Nd" else c
                   for c in text if unicodedata.category(c)[0] in "LMN")
    return re.sub("0+", "0", kept)


def trigrams(text):
    return {text[i:i + 3] for i in range(max(len(text) - 2, 1))}


def development_sentences(repo):
    """Yields (relative file, sentence) from the development corpora in the repo."""
    patterns = ["rust/crate/tests/fixtures/*.json", "test/fixtures/**/*.json",
                "lib/l10n/*.arb", "lib/**/*.dart", "test/**/*.dart",
                "integration_test/**/*.dart", "rust/crate/src/**/*.rs",
                "rust/crate/tests/**/*.rs", "supabase/functions/**/*.ts"]
    literal = re.compile(r"'((?:\\.|[^'\\\n])*)'|\"((?:\\.|[^\"\\\n])*)\"")

    def strings(node):
        if isinstance(node, str):
            yield node
        elif isinstance(node, (list, dict)):
            for item in node.values() if isinstance(node, dict) else node:
                yield from strings(item)

    for pattern in patterns:
        for path in sorted(repo.glob(pattern)):
            if re.search(r"app_localizations|\.g\.dart$|\.freezed\.dart$", path.name):
                continue
            content = path.read_text(encoding="utf-8", errors="replace")
            if path.suffix in (".json", ".arb"):
                found = strings(json.loads(content))
            else:
                found = (a or b for a, b in literal.findall(content))
            for sentence in found:
                yield path.relative_to(repo).as_posix(), sentence


class SentenceIndex:
    def __init__(self, sentences=()):
        self.entries, self.index, self.exact = [], collections.defaultdict(list), {}
        for origin, sentence in sentences:
            self.add(origin, sentence)

    def add(self, origin, sentence):
        key = normalise(sentence)
        if not key or key in self.exact:
            return
        self.exact[key] = origin
        if len(key) >= MIN_FUZZY_LENGTH:
            grams = trigrams(key)
            for gram in grams:
                self.index[gram].append(len(self.entries))
            self.entries.append((origin, len(grams)))

    def near(self, text):
        """Origin of the first duplicate or near-duplicate of [text], or None."""
        key = normalise(text)
        if key in self.exact:
            return self.exact[key]
        if len(key) < MIN_FUZZY_LENGTH:
            return None
        grams = trigrams(key)
        shared = collections.Counter(i for g in grams for i in self.index.get(g, ()))
        for i, count in shared.most_common():
            origin, size = self.entries[i]
            if count / (len(grams) + size - count) >= SIMILARITY:
                return origin
        return None


def load(data_dir, development_path):
    register = json.loads((data_dir / "permissions.json").read_text(encoding="utf-8"))
    permissions, examples, errors = {}, [], []
    for record in register["records"]:
        if record["id"] in permissions:
            errors.append(f"permissions.json: permission id used twice: {record['id']}")
        permissions[record["id"]] = record
        boxes = record.get("channels")
        if (not isinstance(boxes, list) or not all(b in BOXES for b in boxes)
                or not isinstance(record.get("health_consent", False), bool)):
            errors.append(f"permissions.json: {record['id']}: channels must be a list of "
                          "text, voice, image, mixed and health_consent true or false")
            record["channels"], record["health_consent"] = [], False
    listed = (json.loads(development_path.read_text(encoding="utf-8"))
              if development_path.is_file() else {})
    development = {key: listed.get(key) or [] for key in ("person_ids", "event_families")}
    for path in sorted(data_dir.glob("examples/**/*.jsonl")):
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if line.strip():
                where = f"{path.relative_to(data_dir).as_posix()}:{number}"
                try:
                    examples.append((where, json.loads(line)))
                except json.JSONDecodeError:
                    errors.append(f"{where}: not valid JSON")
    return permissions, development, examples, errors


def check(data_dir, development_path, repo=REPO):
    """Returns (errors, shortfalls, counts, synthetic_count)."""
    data_dir = Path(data_dir)
    permissions, development, examples, errors = load(data_dir, Path(development_path))
    if in_checkout(data_dir, repo):
        errors.append("data folder is inside a git checkout; the set would not be blind")
    index = SentenceIndex(development_sentences(Path(repo)))
    inside, media = SentenceIndex(), {}
    counts, cases, ids, synthetic = collections.Counter(), collections.Counter(), set(), 0
    for where, example in examples:
        found = check_example(example, permissions, development, data_dir)
        if not found:
            if example["id"] in ids:
                found.append("id: used twice")
            ids.add(example["id"])
            given = example["input"]
            texts = [given[field] for field in ("text", "transcript") if field in given]
            for text in texts:
                origin = index.near(text)
                if origin:
                    found.append(f"overlap: near-duplicate of a sentence in {origin}")
                other = inside.near(text)
                if other:
                    found.append(f"near-duplicate of example {other}")
            for text in texts:
                inside.add(example["id"], text)
            if "media_path" in given:
                other = media.setdefault(given["media_sha256"], example["id"])
                if other != example["id"]:
                    found.append(f"same media as example {other}")
        errors += [f"{where}: {message}" for message in found]
        if isinstance(example, dict) and example.get("synthetic") is True:
            synthetic += 1
        elif not found:
            counts[example["language"], example["channel"]] += 1
            cases.update((example["language"], tag) for tag in set(example.get("case_tags", []))
                         if CASE_CHANNEL.get(tag, example["channel"]) == example["channel"])
    shortfalls = [f"development list: no {key}, overlap cannot be checked"
                  for key, listed in development.items() if not listed]
    for language in LANGUAGES:
        for channel, minimum in CHANNEL_MINIMUM.items():
            if counts[language, channel] < minimum:
                shortfalls.append(f"{language} {channel}: {counts[language, channel]}/{minimum}")
        missing = [c for c in REQUIRED_CASES if not cases[language, c]]
        if missing:
            shortfalls.append(f"{language} cases missing: {', '.join(missing)}")
    return errors, shortfalls, counts, synthetic


def in_checkout(data_dir, repo):
    path = Path(data_dir).resolve()
    return (path.is_relative_to(Path(repo).resolve())
            or any((folder / ".git").exists() for folder in (path, *path.parents)))


def init(data_dir, repo=REPO):
    data_dir = Path(data_dir)
    if in_checkout(data_dir, repo):
        raise SystemExit("Choose a folder outside any git checkout.")
    for language in LANGUAGES:
        folder = data_dir / "examples" / language
        folder.mkdir(parents=True, exist_ok=True)
        (data_dir / "media" / language).mkdir(parents=True, exist_ok=True)
        for channel in CHANNEL_MINIMUM:
            (folder / f"{channel}.jsonl").touch()
    register = data_dir / "permissions.json"
    if not register.exists():
        register.write_text('{"records": []}\n', encoding="utf-8")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data_dir", help="data folder, outside the repository")
    parser.add_argument("--init", action="store_true", help="create the empty structure")
    parser.add_argument("--development-list", help="JSON with person_ids and event_families")
    args = parser.parse_args(argv)
    if args.init:
        init(args.data_dir)
        return 0
    if not args.development_list:
        parser.error("--development-list is required")
    errors, shortfalls, counts, synthetic = check(args.data_dir, args.development_list)
    for line in errors:
        print(f"ERROR {line}")
    for line in shortfalls:
        print(f"SHORT {line}")
    print(f"counted {sum(counts.values())}/4200, synthetic not counted {synthetic}, "
          f"errors {len(errors)}")
    return 1 if errors else 2 if shortfalls else 0


if __name__ == "__main__":
    sys.exit(main())
