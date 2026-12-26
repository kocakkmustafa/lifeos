"""Tests with tiny synthetic fixtures. No line here is a person's data."""
import copy
import hashlib
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path

# `python3 -I` does not put the script folder on the path.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_capture_set as checker  # noqa: E402 (the path above must be set first)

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
        self.assertEqual(len(shortfalls), 14 * 5 + 2)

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
        self.example["final"].update(resolution="adjudicated", adjudicator_id="p-labellera")
        self.assert_error("needs a third person")
        self.example["final"]["adjudicator_id"] = "p-labellerc"
        self.assertEqual(self.run_check()[0], [])

    def test_equal_numbers_agree_whatever_their_spelling(self):
        def answer(value):
            return {"decision": "record", "events": [{"value": value}]}
        self.assertEqual(checker.comparable(answer(6)), checker.comparable(answer(6.0)))
        self.assertNotEqual(checker.comparable(answer(6)), checker.comparable(answer(6.5)))
        self.assertNotEqual(checker.comparable(answer(1)), checker.comparable(answer(True)))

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

    def test_mixed_needs_what_its_source_needs(self):
        media = self.data / "media/en/a.bin"
        media.write_bytes(b"synthetic")
        file = {"media_path": "media/en/a.bin",
                "media_sha256": hashlib.sha256(b"synthetic").hexdigest()}
        text = self.example["input"]
        self.example.update(channel="mixed")
        self.permissions["records"][0]["channels"] = ["mixed"]
        self.assertEqual(self.run_check()[0], [])  # written: text is enough
        self.example["source"]["origin"] = "spoken_by_contributor"
        self.permissions["records"][0]["channels"] = ["mixed", "voice"]
        self.assert_error("input.media_path: required for mixed")
        self.example["input"] = file
        self.assert_error("input.transcript: required for mixed")
        self.example["input"] = {**file, "transcript": "synthetic voice placeholder"}
        self.assertEqual(self.run_check()[0], [])
        self.example["source"]["origin"] = "image_by_contributor"
        self.example["input"] = text
        self.assert_error("input.media_path: required for mixed")
        (self.data / "media/en/a.jpg").write_bytes(b"synthetic")
        self.example["input"] = {**file, "media_path": "media/en/a.jpg"}
        self.assertEqual(self.run_check()[0], [])
        self.example["source"]["origin"] = "written_by_contributor"
        self.assert_error("input.text: required for mixed")

    def health_answer(self, risk=True):
        event = {"area": "health", "type": "measurement", "metric": "sleep_hours", "unit": "h",
                 "value": 7, "when": {"precision": "day", "date": "2000-01-02"}}
        for key in ("labeller_1", "labeller_2", "final"):
            self.example[key]["answer"] = {"decision": "record", "events": [event]}
        if risk:
            self.example["risk_group"] = "health"

    def test_health_field_is_required(self):
        del self.example["health"]
        self.assert_error("$.health: missing")

    def test_health_sample_needs_the_health_box(self):
        self.health_answer()
        self.example["health"] = True
        self.permissions["records"][0]["health_consent"] = False
        self.assert_error("permission: health box not ticked")
        del self.permissions["records"][0]["health_consent"]
        self.assert_error("permission: health box not ticked")
        self.permissions["records"][0]["health_consent"] = True
        self.assertEqual(self.run_check()[0], [])

    def test_health_answer_cannot_hide_behind_health_false(self):
        self.health_answer()
        self.example["health"] = False
        self.assert_error("health: marked false but a label or the risk group is about health")
        # Each half alone is enough: health events without the risk group, and the reverse.
        self.health_answer(risk=False)
        self.example["risk_group"] = "standard"
        self.assert_error("health: marked false but a label or the risk group is about health")
        self.example = template("example.template.json")
        self.example["risk_group"] = "health"
        self.assert_error("health: marked false but a label or the risk group is about health")

    def test_mixed_with_voice_needs_the_voice_box(self):
        media = self.data / "media/en/a.bin"
        media.write_bytes(b"synthetic")
        self.example.update(channel="mixed")
        self.example["source"]["origin"] = "spoken_by_contributor"
        self.example["input"] = {"media_path": "media/en/a.bin",
                                 "media_sha256": hashlib.sha256(b"synthetic").hexdigest(),
                                 "transcript": "synthetic voice placeholder"}
        self.permissions["records"][0]["channels"] = ["mixed"]
        self.assert_error("permission: voice box not ticked")
        self.permissions["records"][0]["channels"] = ["mixed", "voice"]
        self.assertEqual(self.run_check()[0], [])

    def test_sound_through_another_channel_needs_the_voice_box(self):
        media = self.data / "media/en/a.m4a"
        media.write_bytes(b"synthetic")
        self.example.update(channel="image")
        self.example["source"]["origin"] = "image_by_contributor"
        self.example["input"] = {"media_path": "media/en/a.m4a",
                                 "media_sha256": hashlib.sha256(b"synthetic").hexdigest()}
        self.permissions["records"][0]["channels"] = ["image"]
        self.assert_error("permission: voice box not ticked")
        # A transcript on a written sample is sound as well.
        self.example.update(channel="text")
        self.example["source"]["origin"] = "written_by_contributor"
        self.example["input"] = {"text": "synthetic placeholder qq", "transcript": "x"}
        self.permissions["records"][0]["channels"] = ["text"]
        self.assert_error("permission: voice box not ticked")
        self.permissions["records"][0]["channels"] = ["text", "voice"]
        self.assertEqual(self.run_check()[0], [])

    def life_measure(self, metric, unit, value):
        event = {"area": "life", "type": "measurement", "metric": metric, "unit": unit,
                 "value": value, "when": {"precision": "day", "date": "2000-01-02"}}
        for key in ("labeller_1", "labeller_2", "final"):
            self.example[key]["answer"] = {"decision": "record", "events": [event]}
        self.example["risk_group"] = "standard"

    def test_body_measure_counts_as_health_in_any_area(self):
        cases = (("sleep_hours", "h", 7), ("steps", "count", 8000),
                 ("workout_minutes", "min", 30), ("calories", "kcal", 600),
                 ("water_ml", "ml", 500), ("caffeine_count", "count", 2),
                 ("mood_score", "score5", 4), ("energy_score", "score5", 3))
        for metric, unit, value in cases:
            self.example = template("example.template.json")
            self.life_measure(metric, unit, value)
            self.example["health"] = False
            self.assert_error("health: marked false but a label or the risk group is about health")
            self.example["health"] = True
            self.permissions["records"][0]["health_consent"] = False
            self.assert_error("permission: health box not ticked")
            self.permissions["records"][0]["health_consent"] = True
        # Study time is not a body measure.
        self.example = template("example.template.json")
        self.life_measure("study_minutes", "min", 60)
        self.example["health"] = False
        self.assertEqual(self.run_check()[0], [])

    def test_any_unknown_file_name_counts_as_sound(self):
        for name in ("rec.bin", "rec.M4A", "rec.aiff", "rec.wmv", "rec.mov", "rec"):
            media = self.data / "media/en" / name
            media.write_bytes(b"synthetic")
            self.example.update(channel="image")
            self.example["source"]["origin"] = "image_by_contributor"
            self.example["input"] = {"media_path": f"media/en/{name}",
                                     "media_sha256": hashlib.sha256(b"synthetic").hexdigest()}
            self.permissions["records"][0]["channels"] = ["image"]
            self.assert_error("permission: voice box not ticked")
        (self.data / "media/en/p.PNG").write_bytes(b"synthetic")
        self.example["input"]["media_path"] = "media/en/p.PNG"
        self.assertEqual(self.run_check()[0], [])

    def test_register_boxes_must_have_the_right_type(self):
        record = self.permissions["records"][0]
        for bad in ({"channels": {"voice": False}}, {"channels": "novoice text"},
                    {"channels": None}, {"channels": ["text", "sound"]},
                    {"health_consent": "true"}):
            self.permissions["records"][0] = {**record, **bad}
            self.assert_error("permissions.json: perm-synthetic-1: channels must be a list")

    def when(self, **when):
        for key in ("labeller_1", "labeller_2", "final"):
            for event in self.example[key]["answer"]["events"]:
                event["when"] = when

    def test_date_that_does_not_exist(self):
        for day in ("2000-02-30", "2001-02-29", "2000-13-01", "2000-00-10"):
            self.when(precision="day", date=day)
            self.assert_error("when.date: no such date or time")
        self.when(precision="day", date="2000-02-29")
        self.assertEqual(self.run_check()[0], [])

    def test_clock_time_that_does_not_exist(self):
        for clock in ("29:99", "24:00", "12:60"):
            self.when(precision="minute", date="2000-01-01", time=clock)
            self.assert_error("when.time: no such date or time")
        self.when(precision="minute", date="2000-01-01", time="23:59")
        self.assertEqual(self.run_check()[0], [])

    def test_instants_and_permission_dates_exist(self):
        self.example["first_model_run_at"] = "2030-02-30T10:00Z"
        self.assert_error("$.first_model_run_at: no such date or time")
        self.example["first_model_run_at"] = "never"
        for day in ("1999-02-30", "1 January", None):
            self.permissions["records"][0]["granted_on"] = day
            self.assert_error("permission: not granted before collection")

    def test_duplicate_id(self):
        self.assert_error("used twice", self.example, copy.deepcopy(self.example))

    def answer(self, events, decision="record", risk="money", **extra):
        answer = {"decision": decision, "events": events, **extra}
        for key in ("labeller_1", "labeller_2", "final"):
            self.example[key]["answer"] = copy.deepcopy(answer)
        self.example["risk_group"] = risk

    def second(self, text):
        other = copy.deepcopy(self.example)
        other.update(id="ex-synthetic-0002", event_family="f-synthetic-2")
        other["input"]["text"] = text
        return other

    def voice(self):
        (self.data / "media/en/a.bin").write_bytes(b"synthetic")
        self.example.update(channel="voice")
        self.example["source"]["origin"] = "spoken_by_contributor"
        self.example["input"] = {"transcript": "synthetic voice placeholder",
                                 "media_path": "media/en/a.bin",
                                 "media_sha256": hashlib.sha256(b"synthetic").hexdigest()}

    def test_exact_and_near_duplicate_inside_the_set(self):
        text = self.example["input"]["text"]
        for duplicate in (text, text.upper().replace("12", "98")):
            self.assert_error("duplicate of example ex-synthetic-0001",
                              self.example, self.second(duplicate))
        self.assertEqual(self.run_check(self.example, self.second("another line kk vv"))[0], [])

    def test_same_recording_under_two_ids(self):
        self.voice()
        other = self.second("x")
        other["input"] = dict(self.example["input"], transcript="wholly different words here")
        self.assert_error("same media as example ex-synthetic-0001", self.example, other)

    def test_empty_or_missing_development_list_is_never_complete(self):
        for development in ({"person_ids": [], "event_families": ["f-x"]},
                            {"person_ids": ["p-x"]}, {}):
            self.development = development
            errors, shortfalls = self.run_check()[:2]
            self.assertEqual(errors, [])
            self.assertTrue(any("development list" in s for s in shortfalls), development)
        self.development = {"person_ids": ["p-x"], "event_families": ["f-x"]}
        self.assertFalse(any("development list" in s for s in self.run_check()[1]))
        shortfalls = checker.check(self.data, self.data / "absent.json", self.repo)[1]
        self.assertTrue(any("development list" in s for s in shortfalls))

    def test_first_model_run_is_stated(self):
        del self.example["first_model_run_at"]
        self.assert_error("$.first_model_run_at: missing")
        self.example["first_model_run_at"] = None
        self.assert_error("$.first_model_run_at: expected string")
        self.example["first_model_run_at"] = "2000-01-04T00:00Z"
        self.assertEqual(self.run_check()[0], [])

    def test_contributor_does_not_label_own_example(self):
        self.example["labeller_1"]["labeller_id"] = self.example["person_id"]
        self.assert_error("contributor")
        self.example["labeller_1"]["labeller_id"] = "p-labellera"
        self.example["labeller_2"]["answer"] = {"decision": "nothing", "events": []}
        self.example["final"].update(resolution="adjudicated",
                                     adjudicator_id=self.example["person_id"])
        self.assert_error("contributor")

    def test_risk_group_agrees_with_the_answer(self):
        events = self.example["final"]["answer"]["events"]
        self.answer(events, "ask", "standard", ask_about=["amount"])
        self.assert_error("risk_group")
        self.answer(events, "ask", "must_ask", ask_about=["amount"])
        self.assertEqual(self.run_check()[0], [])
        for risk in ("standard", "must_ask", "delete_or_overwrite"):
            self.answer(events, risk=risk)
            self.assert_error("risk_group")

    def test_measurement_agrees_with_the_app_registry(self):
        def measurement(metric, unit, value):
            return {"area": "life", "type": "measurement", "metric": metric, "unit": unit,
                    "value": value, "when": {"precision": "day", "date": "2000-01-02"}}

        for event, message in ((measurement("other", "km", 5), "not one of the allowed"),
                               (measurement("water_ml", "l", 1), "unit of water_ml"),
                               (measurement("sleep_hours", "h", 25), "out of range"),
                               (measurement("mood_score", "score5", 0), "out of range"),
                               (measurement("steps", "count", 1.5), "whole number")):
            self.answer([event], risk="standard")
            self.assert_error(message)
        self.answer([measurement("sleep_hours", "h", 7.5)], risk="standard")
        self.example["health"] = True  # a body measure is health in any area
        self.assertEqual(self.run_check()[0], [])

    def test_metric_table_matches_the_app(self):
        source = (checker.REPO / "lib/domain/narrative/narrative_item.dart").read_text("utf-8")
        table = source.split("kNarrativeKinds = {")[1].split("\n};")[0]
        app = {}
        for name, body in re.findall(r"'(\w+)': NarrativeKindSpec\((.*?)\)", table, re.S):
            fields = dict(re.findall(r"(\w+): ([^,\n]+)", body))
            if fields.get("textOnly") == "true" or fields["unit"] == "'money'":
                continue
            app[name] = (fields["unit"].strip("'"), float(fields["min"]), float(fields["max"]),
                         fields.get("integer") == "true")
        self.assertEqual(checker.METRICS, app)

    def test_fields_belong_to_their_type(self):
        self.answer([{"area": "life", "type": "event", "amount_minor": 5, "currency": "GBP",
                      "when": {"precision": "unknown"}}])
        self.assert_error("does not take")

    def test_movement_only_in_finance(self):
        events = copy.deepcopy(self.example["final"]["answer"]["events"])
        events[0]["area"] = "vehicle"
        self.answer(events)
        self.assert_error("movement belongs to finance")

    def test_language_and_channel_cases(self):
        self.assertIn("language_specific", checker.REQUIRED_CASES)
        self.example["synthetic"] = False
        self.example["case_tags"] = ["background_noise", "broken_image", "language_specific"]
        missing = next(s for s in self.run_check()[1] if s.startswith("en cases"))
        self.assertIn("background_noise", missing)
        self.assertIn("broken_image", missing)
        self.assertNotIn("language_specific", missing)
        self.voice()
        self.example["synthetic"] = False
        (self.data / "examples/en/text.jsonl").write_text("", encoding="utf-8")
        (self.data / "examples/en/voice.jsonl").write_text(
            json.dumps(self.example) + "\n", encoding="utf-8")
        shortfalls = checker.check(self.data, self.data / "dev.json", self.repo)[1]
        missing = next(s for s in shortfalls if s.startswith("en cases"))
        self.assertNotIn("background_noise", missing)
        self.assertIn("broken_image", missing)

    def test_duplicate_permission_id(self):
        self.permissions["records"].append(dict(self.permissions["records"][0]))
        self.assert_error("permission id used twice")

    def test_short_development_string_is_compared_exactly(self):
        (self.repo / "lib/l10n").mkdir(parents=True)
        (self.repo / "lib/l10n/app_ja.arb").write_text(
            json.dumps({"k": "水を飲んだ"}), encoding="utf-8")
        self.example["input"]["text"] = "水を飲んだ。"
        self.assert_error("near-duplicate of a sentence in lib/l10n/app_ja.arb")
        self.example["input"]["text"] = "お茶を飲んだ"
        self.assertEqual(self.run_check()[0], [])

    def test_data_inside_any_git_checkout_is_refused(self):
        other = self.data.parent / "elsewhere"
        (other / ".git").mkdir(parents=True)
        with self.assertRaises(SystemExit):
            checker.init(other / "set", self.repo)
        (self.data / ".git").write_text("gitdir: x", encoding="utf-8")
        self.assert_error("inside a git checkout")

    def test_data_inside_repository_is_refused(self):
        with self.assertRaises(SystemExit):
            checker.init(self.repo / "set", self.repo)


if __name__ == "__main__":
    unittest.main()
