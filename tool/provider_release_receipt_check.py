#!/usr/bin/env python3
import argparse
import datetime
import hashlib
import json
import pathlib
import re
import sys
import zipfile

PROVIDERS = {"huggingFace", "coinGecko", "finnhub"}
SECRET_FIELD = re.compile(r"(secret|token|credential|api.?key|private.?key)", re.I)
SECRET_VALUE = re.compile(
    r"(?:hf_[A-Za-z0-9]{12,}|(?:HUGGINGFACE_TOKEN|COINGECKO_API_KEY|FINNHUB_API_KEY)\s*[:=]\s*\S+|"
    r"x-cg-demo-api-key.{0,24}[A-Za-z0-9_-]{12,}|x-finnhub-token.{0,24}[A-Za-z0-9_-]{12,}|"
    r"Bearer\s+[A-Za-z0-9._~+/=-]{12,}|(?:sk|pk)[_-][A-Za-z0-9_-]{16,})",
    re.I,
)
HEX64 = re.compile(r"^[0-9a-f]{64}$")
HEX40 = re.compile(r"^[0-9a-f]{40}$")
UTC_TIMESTAMP = re.compile(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$")
ROTATION_REFERENCE = re.compile(r"^ROT-[A-Z0-9-]{8,64}$")
ROTATION_TOP_LEVEL = {"schemaVersion", "providers"}
ROTATION_ROW = {"provider", "actorRole", "confirmationReference", "revokedAt", "replacementDisposition", "historicalCredentialRevoked"}
SCAN_TOP_LEVEL = {"scanVerdict", "inventoryPath", "inventorySha256", "requiredInnerPaths", "artifacts"}

def fail():
    print("provider release evidence rejected", file=sys.stderr)
    raise SystemExit(2)

def digest(path):
    value = hashlib.sha256()
    try:
        with pathlib.Path(path).open("rb") as handle:
            for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                value.update(chunk)
    except OSError:
        fail()
    return value.hexdigest()

def load_object(path):
    try:
        value = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError):
        fail()
    if type(value) is not dict:
        fail()
    return value

def reject_secret_material(value):
    if isinstance(value, dict):
        for key, child in value.items():
            text = str(key)
            if ((text != "historicalCredentialRevoked" and SECRET_FIELD.search(text)) or SECRET_VALUE.search(text)):
                fail()
            reject_secret_material(child)
    elif isinstance(value, list):
        for child in value:
            reject_secret_material(child)
    elif isinstance(value, str) and SECRET_VALUE.search(value):
        fail()

def valid_utc(value):
    if type(value) is not str or UTC_TIMESTAMP.fullmatch(value) is None:
        return False
    try:
        return datetime.datetime.fromisoformat(value.replace("Z", "+00:00")).tzinfo == datetime.timezone.utc
    except ValueError:
        return False

def parse_inventory(path):
    rows = {}
    try:
        for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines():
            match = re.fullmatch(r"([0-9a-f]{64})  ([^\0]+)", line)
            if match is None or match.group(2) in rows:
                fail()
            rows[match.group(2)] = match.group(1)
    except (OSError, UnicodeError):
        fail()
    if not rows:
        fail()
    return rows

def derive_inventory(artifacts):
    rows = {}
    for artifact in artifacts:
        outer_hash = digest(artifact)
        rows[f"outer/{artifact.name}"] = outer_hash
        try:
            with zipfile.ZipFile(artifact) as archive:
                for member in archive.infolist():
                    if member.is_dir():
                        continue
                    name = pathlib.PurePosixPath(member.filename)
                    if name.is_absolute() or ".." in name.parts:
                        fail()
                    label = f"extracted/{outer_hash}/{name.as_posix()}"
                    if label in rows:
                        fail()
                    rows[label] = hashlib.sha256(archive.read(member)).hexdigest()
        except (OSError, zipfile.BadZipFile, RuntimeError):
            fail()
    return rows

def main():
    parser = argparse.ArgumentParser(add_help=False)
    for name in ("rotation", "scan", "privacy", "independent-r2", "commit", "tree"):
        parser.add_argument(f"--{name}", required=True)
    parser.add_argument("--artifact", action="append", required=True)
    args = parser.parse_args()
    if len(args.artifact) != 2 or not HEX40.fullmatch(args.commit) or not HEX40.fullmatch(args.tree):
        fail()
    rotation, scan = load_object(args.rotation), load_object(args.scan)
    privacy, r2 = load_object(args.privacy), load_object(args.independent_r2)
    for value in (rotation, scan, privacy, r2):
        reject_secret_material(value)
    if set(rotation) != ROTATION_TOP_LEVEL or rotation.get("schemaVersion") != 1 or set(scan) != SCAN_TOP_LEVEL:
        fail()
    if privacy != {"verdict": "PRIVACY_PARITY_ACCEPTED", "commit": args.commit, "providers": ["huggingFace", "coinGecko", "finnhub"], "dataSafety": "DEVICE_LOCAL_BYOK_DIRECT_TO_SELECTED_PROVIDER"}:
        fail()
    if set(r2) != {"verdict", "commit", "tree", "manifestSha256"} or r2["verdict"] != "ACCEPTED_PROVIDER_BYOK_LOCAL_R2" or r2["commit"] != args.commit or r2["tree"] != args.tree or not HEX64.fullmatch(str(r2["manifestSha256"])):
        fail()
    rows = rotation.get("providers")
    if type(rows) is not list or len(rows) != 3:
        fail()
    seen = set()
    for row in rows:
        if type(row) is not dict or set(row) != ROTATION_ROW:
            fail()
        provider = row["provider"]
        if provider not in PROVIDERS or provider in seen or row["actorRole"] != "FOUNDER_ACCOUNT_HOLDER" or not ROTATION_REFERENCE.fullmatch(str(row["confirmationReference"])) or not valid_utc(row["revokedAt"]) or row["replacementDisposition"] not in {"NOT_CREATED", "CREATED_PROVIDER_SIDE_NOT_COLLECTED"} or row["historicalCredentialRevoked"] is not True:
            fail()
        seen.add(provider)
    if seen != PROVIDERS or scan.get("scanVerdict") != "CLEAN":
        fail()
    inventory_path = scan.get("inventoryPath")
    if type(inventory_path) is not str or not HEX64.fullmatch(str(scan.get("inventorySha256"))) or digest(inventory_path) != scan["inventorySha256"]:
        fail()
    inventory = parse_inventory(inventory_path)
    artifacts = [pathlib.Path(path) for path in args.artifact]
    if inventory != derive_inventory(artifacts):
        fail()
    required = scan.get("requiredInnerPaths")
    if type(required) is not list or len(required) != 2 or any(type(path) is not str or not path.startswith("extracted/") or path not in inventory for path in required):
        fail()
    declared = scan.get("artifacts")
    if type(declared) is not dict or set(declared) != set(args.artifact):
        fail()
    for raw, artifact in zip(args.artifact, artifacts):
        expected = declared.get(raw)
        if not HEX64.fullmatch(str(expected)) or digest(artifact) != expected or inventory.get(f"outer/{artifact.name}") != expected or not any(path.startswith(f"extracted/{expected}/") for path in required):
            fail()
    print("PROVIDER_RELEASE_RECEIPT_OK")

if __name__ == "__main__":
    main()
