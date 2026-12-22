#!/usr/bin/env python3
"""Checker for the L2-089 capture acceptance set (standard library only).

Exit code: 0 acceptance counts met with no violation, 1 violations,
2 no violation but the set is still incomplete.
"""
import argparse
import collections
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
                  "past_negation", "broken_image", "code_switch"]
ORIGIN = {"text": {"written_by_contributor"}, "voice": {"spoken_by_contributor"},
          "image": {"image_by_contributor"}}
SIMILARITY = 0.8
MIN_DEV_LENGTH = 8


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
    elif "minimum" in schema and value < schema["minimum"]:
        errors.append(f"{path}: below {schema['minimum']}")
    return errors


def comparable(answer):
    """Answer without free text and without event order, for agreement."""
    events = sorted(json.dumps({k: v for k, v in e.items() if k != "quote"}, sort_keys=True)
                    for e in answer["events"])
    return answer["decision"], events, sorted(answer.get("ask_about", []))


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
        if event["type"] == "movement":
            if not {"amount_minor", "currency", "direction"} <= event.keys():
                errors.append(f"{where}: movement needs amount_minor, currency, direction")
        if event["type"] == "measurement":
            if not {"metric", "unit"} <= event.keys():
                errors.append(f"{where}: measurement needs metric and unit")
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


def check_example(example, permissions, development, data_dir):
    errors = validate(example, SCHEMA)
    if errors:
        return errors
    channel, given, source = example["channel"], example["input"], example["source"]
    needed = {"text": ["text"], "voice": ["media_path", "media_sha256", "transcript"],
              "image": ["media_path", "media_sha256"], "mixed": []}[channel]
    errors += [f"input.{k}: required for {channel}" for k in needed if k not in given]
    if not {"text", "media_path"} & given.keys():
        errors.append("input: neither text nor media")
    if channel in ORIGIN and source["origin"] not in ORIGIN[channel]:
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
        if permission.get("withdrawn_on"):
            errors.append("permission: withdrawn, remove the example")
        granted = permission.get("granted_on", "")
        if not granted or granted > source["collected_on"]:
            errors.append("permission: not granted before collection")
        if not permission.get("signed_form"):
            errors.append("permission: signed form reference missing")

    first, second, final = example["labeller_1"], example["labeller_2"], example["final"]
    if first["labeller_id"] == second["labeller_id"]:
        errors.append("labels: the two labellers are the same person")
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
    if "first_model_run_at" in example and example["first_model_run_at"] <= fixed:
        errors.append("final: a model saw the example before the label was fixed")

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


class DevelopmentIndex:
    def __init__(self, sentences):
        self.entries, self.index, seen = [], collections.defaultdict(list), set()
        for origin, sentence in sentences:
            key = normalise(sentence)
            if len(key) < MIN_DEV_LENGTH or key in seen:
                continue
            seen.add(key)
            grams = trigrams(key)
            for gram in grams:
                self.index[gram].append(len(self.entries))
            self.entries.append((origin, len(grams)))

    def near(self, text):
        """File of the first near-duplicate of [text], or None."""
        grams = trigrams(normalise(text))
        shared = collections.Counter(i for g in grams for i in self.index.get(g, ()))
        for i, count in shared.most_common():
            origin, size = self.entries[i]
            if count / (len(grams) + size - count) >= SIMILARITY:
                return origin
        return None


def load(data_dir, development_path):
    register = json.loads((data_dir / "permissions.json").read_text(encoding="utf-8"))
    permissions = {r["id"]: r for r in register["records"]}
    development = json.loads(development_path.read_text(encoding="utf-8"))
    examples, errors = [], []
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
    if data_dir.resolve().is_relative_to(Path(repo).resolve()):
        errors.append("data folder is inside the repository; the set would not be blind")
    index = DevelopmentIndex(development_sentences(Path(repo)))
    counts, cases, ids, synthetic = collections.Counter(), collections.Counter(), set(), 0
    for where, example in examples:
        found = check_example(example, permissions, development, data_dir)
        if not found:
            if example["id"] in ids:
                found.append("id: used twice")
            ids.add(example["id"])
            for field in ("text", "transcript"):
                origin = field in example["input"] and index.near(example["input"][field])
                if origin:
                    found.append(f"overlap: near-duplicate of a sentence in {origin}")
        errors += [f"{where}: {message}" for message in found]
        if isinstance(example, dict) and example.get("synthetic") is True:
            synthetic += 1
        elif not found:
            counts[example["language"], example["channel"]] += 1
            cases.update((example["language"], tag) for tag in set(example.get("case_tags", [])))
    shortfalls = []
    for language in LANGUAGES:
        for channel, minimum in CHANNEL_MINIMUM.items():
            if counts[language, channel] < minimum:
                shortfalls.append(f"{language} {channel}: {counts[language, channel]}/{minimum}")
        missing = [c for c in REQUIRED_CASES if not cases[language, c]]
        if missing:
            shortfalls.append(f"{language} cases missing: {', '.join(missing)}")
    return errors, shortfalls, counts, synthetic


def init(data_dir, repo=REPO):
    data_dir = Path(data_dir)
    if data_dir.resolve().is_relative_to(Path(repo).resolve()):
        raise SystemExit("Choose a folder outside the repository.")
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
