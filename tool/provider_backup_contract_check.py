#!/usr/bin/env python3
import argparse
import collections
import pathlib
import sys
import xml.etree.ElementTree as ET

ANDROID = "http://schemas.android.com/apk/res/android"
REQUIRED_DOMAINS = {"database", "sharedpref", "file", "root", "external"}


def fail(message: str) -> None:
    print(f"provider backup contract rejected: {message}", file=sys.stderr)
    raise SystemExit(2)


def local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def parse(path: pathlib.Path) -> ET.Element:
    try:
        return ET.parse(path).getroot()
    except (OSError, ET.ParseError):
        fail("unreadable or malformed XML")


def require_scope(scope: ET.Element, expected_name: str) -> None:
    if local_name(scope.tag) != expected_name:
        fail(f"missing {expected_name}")
    if any(local_name(node.tag) == "include" for node in scope.iter()):
        fail(f"{expected_name} contains include")
    children = list(scope)
    if any(local_name(node.tag) != "exclude" for node in children):
        fail(f"{expected_name} contains unexpected child")
    domains = []
    for node in children:
        if set(node.attrib) != {"domain"}:
            fail(f"{expected_name} exclude attributes are not exact")
        domains.append(node.attrib["domain"])
    if collections.Counter(domains) != collections.Counter(REQUIRED_DOMAINS):
        fail(f"{expected_name} excludes are not exact")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", required=True)
    parser.add_argument("--backup", required=True)
    parser.add_argument("--extraction", required=True)
    args = parser.parse_args()

    manifest = parse(pathlib.Path(args.manifest))
    applications = [
        node for node in manifest.iter() if local_name(node.tag) == "application"
    ]
    if len(applications) != 1:
        fail("application element is not unique")
    application = applications[0]
    expected_manifest = {
        f"{{{ANDROID}}}allowBackup": "false",
        f"{{{ANDROID}}}fullBackupContent": "@xml/backup_rules",
        f"{{{ANDROID}}}dataExtractionRules": "@xml/data_extraction_rules",
    }
    for attribute, expected in expected_manifest.items():
        if application.attrib.get(attribute) != expected:
            fail("manifest backup attribute mismatch")

    backup = parse(pathlib.Path(args.backup))
    require_scope(backup, "full-backup-content")

    extraction = parse(pathlib.Path(args.extraction))
    if local_name(extraction.tag) != "data-extraction-rules":
        fail("missing data-extraction-rules")
    scope_nodes = list(extraction)
    scope_names = [local_name(node.tag) for node in scope_nodes]
    if collections.Counter(scope_names) != collections.Counter(
        {"cloud-backup", "device-transfer"}
    ):
        fail("extraction scopes are not exact")
    scopes = {local_name(node.tag): node for node in scope_nodes}
    require_scope(scopes["cloud-backup"], "cloud-backup")
    require_scope(scopes["device-transfer"], "device-transfer")
    print("PROVIDER_BACKUP_CONTRACT_OK")


if __name__ == "__main__":
    main()
