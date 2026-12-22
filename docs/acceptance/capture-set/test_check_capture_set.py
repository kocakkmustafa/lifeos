"""Tests with tiny synthetic fixtures. No line here is a person's data."""
import copy
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path

# `python3 -I` does not put the script folder on the path.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_capture_set as checker  # noqa: E402

TEMPLATES = Path(__file__).resolve().parent / "templates"


def template(name):
    return json.loads((TEMPLATES / name).read_text(encoding="utf-8"))


class CheckerTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.data = Path(temp.name) / "data"
        self.repo = Path(temp.name) / "repo"
        corpus = self.repo / "rust/crate/tests/fixtures/corpus.json"
        corpus.parent.mkdir(parents=True)
        corpus.write_text(json.dumps([{"text": "zebra lantern cost 40 units"}]), encoding="utf-8")
        checker.init(self.data, self.repo)
        self.example = template("example.template.json")
        self.permissions = template("permissions.template.json")
        self.development = template("development-list.json")

    def run_check(self, *examples):
        (self.data / "permissions.json").write_text(json.dumps(self.permissions), encoding="utf-8")
        development = self.data / "dev.json"
        development.write_text(json.dumps(self.development), encoding="utf-8")
        lines = "".join(json.dumps(e) + "\n" for e in examples or [self.example])
        (self.data / "examples/en/text.jsonl").write_text(lines, encoding="utf-8")
        return checker.check(self.data, development, self.repo)

    def assert_error(self, part, *examples):
        errors = self.run_check(*examples)[0]
        self.assertTrue(any(part in e for e in errors), errors)

    def test_empty_structure_is_incomplete_not_wrong(self):
        errors, shortfalls, counts, synthetic = checker.check(
            self.data, TEMPLATES / "development-list.json", self.repo)
        self.assertEqual((errors, sum(counts.values()), synthetic), ([], 0, 0))
        self.assertEqual(len(shortfalls), 14 * 5)

    def test_valid_synthetic_example_is_not_counted(self):
        errors, _, counts, synthetic = self.run_check()
        self.assertEqual((errors, sum(counts.values()), synthetic), ([], 0, 1))

    def test_non_synthetic_example_is_counted(self):
        # Counter example for the rule above; the line is still test filler.
        self.example["synthetic"] = False
        errors, _, counts, _ = self.run_check()
        self.assertEqual((errors, counts["en", "text"]), ([], 1))

    def test_schema(self):
        del self.example["risk_group"]
        self.example["extra"] = 1
        self.assert_error("$.risk_group: missing")
        self.assert_error("$.extra: unknown field")

    def test_permission_present(self):
        self.permissions["records"] = []
        self.assert_error("permission: no record")

    def test_permission_withdrawn_or_for_someone_else(self):
        self.permissions["records"][0].update(withdrawn_on="2000-02-01", person_id="p-other")
        self.assert_error("permission: withdrawn")
        self.assert_error("permission: belongs to another person")

    def test_two_different_labellers(self):
        self.example["labeller_2"]["labeller_id"] = self.example["labeller_1"]["labeller_id"]
        self.assert_error("same person")

    def test_disagreement_needs_third_person(self):
        self.example["labeller_2"]["answer"] = {"decision": "nothing", "events": []}
        self.assert_error("marked agreed but the answers differ")
        self.example["final"].update(resolution="adjudicated", adjudicator_id="l-a")
        self.assert_error("needs a third person")
        self.example["final"]["adjudicator_id"] = "l-c"
        self.assertEqual(self.run_check()[0], [])

    def test_unresolved_is_ask(self):
        self.example["labeller_2"]["answer"] = {"decision": "nothing", "events": []}
        self.example["final"]["resolution"] = "unresolved"
        self.assert_error("unresolved example must be ask")

    def test_model_must_not_see_example_first(self):
        self.example["first_model_run_at"] = "2000-01-01T00:00Z"
        self.assert_error("a model saw the example")

    def test_shared_person_and_event_family(self):
        self.development["person_ids"] = [self.example["person_id"]]
        self.development["event_families"] = [self.example["event_family"]]
        self.assert_error("person is on the development list")
        self.assert_error("event family is on the development list")

    def test_near_duplicate_of_development_corpus(self):
        self.example["input"]["text"] = "Zebra lantern cost 75 units!"
        self.assert_error("near-duplicate of a sentence in rust/crate/tests/fixtures")

    def test_voice_needs_the_recording(self):
        audio = self.data / "media/en/a.bin"
        audio.write_bytes(b"synthetic")
        self.example.update(channel="voice")
        self.example["source"]["origin"] = "spoken_by_contributor"
        self.example["input"] = {"transcript": "synthetic voice placeholder",
                                 "media_path": "media/en/a.bin",
                                 "media_sha256": hashlib.sha256(b"synthetic").hexdigest()}
        self.assertEqual(self.run_check()[0], [])
        audio.write_bytes(b"changed")
        self.assert_error("does not match the file")

    def test_duplicate_id(self):
        self.assert_error("used twice", self.example, copy.deepcopy(self.example))

    def test_data_inside_repository_is_refused(self):
        with self.assertRaises(SystemExit):
            checker.init(self.repo / "set", self.repo)


if __name__ == "__main__":
    unittest.main()
