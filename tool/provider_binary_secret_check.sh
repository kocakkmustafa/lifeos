#!/usr/bin/env bash
set -euo pipefail

scan_root="${BYOK_SCAN_ROOT:?set BYOK_SCAN_ROOT to a task-local evidence directory}"
scan_engine="${BYOK_SCAN_ENGINE:-python3}"
test "${1:-}" = --inventory || { echo "usage: provider_binary_secret_check.sh --inventory FILE PATH..." >&2; exit 2; }
inventory="$2"
shift 2
test "$#" -ge 1 || { echo "no scan target" >&2; exit 2; }
command -v "$scan_engine" >/dev/null 2>&1 || {
  echo "scan engine unavailable" >&2
  exit 2
}
mkdir -p "$scan_root/extracted" "$(dirname "$inventory")"
: > "$inventory"
failed=0

scan_file() {
  local file="$1" label="$2" digest scan_status
  digest="$(shasum -a 256 "$file" | awk '{print $1}')"
  printf '%s  %s\n' "$digest" "$label" >> "$inventory"
  scan_status=0
  "$scan_engine" - "$file" <<'PY' || scan_status=$?
import base64
import re
import sys

# LIFE-150: besides the market-data provider keys, the payload must not carry
# an Anthropic key, a Supabase secret key, a JWT whose role is service_role, or
# a PEM private key block. The PEM marker is written with a character class so
# this file itself never holds a literal private-key header.
pattern = re.compile(
    br'hf_[A-Za-z0-9]{12,}'
    br'|HUGGINGFACE_TOKEN|COINGECKO_API_KEY|FINNHUB_API_KEY'
    br'|x-cg-demo-api-key.{0,24}[A-Za-z0-9_-]{12,}'
    br'|x-finnhub-token.{0,24}[A-Za-z0-9_-]{12,}'
    br'|sk-ant-[A-Za-z0-9_-]{20,}'
    br'|sb_secret_[A-Za-z0-9_-]{20,}'
    br'|-----BEGIN [A-Z ]{0,24}PRIVATE[ ]KEY-----'
)
# A JWT is flagged only when its decoded payload names the service_role; the
# public anon key the app ships is also a JWT and must stay allowed.
# Bounded segments keep a long dot-free base64 run from backtracking badly.
jwt = re.compile(
    br'eyJ[A-Za-z0-9_-]{8,1024}\.(eyJ[A-Za-z0-9_-]{8,2048})\.[A-Za-z0-9_-]{8,1024}'
)


def service_role_jwt(data):
    for match in jwt.finditer(data):
        body = match.group(1)
        try:
            claims = base64.urlsafe_b64decode(body + b'=' * (-len(body) % 4))
        except Exception:
            continue
        if re.search(br'"role"\s*:\s*"service_role"', claims):
            return True
    return False


# The carried tail must hold a whole token that straddles a chunk boundary;
# Supabase JWTs are a few hundred bytes, so 4 KiB leaves ample margin.
tail = b''
found = False
try:
    with open(sys.argv[1], 'rb') as source:
        while chunk := source.read(1024 * 1024):
            data = tail + chunk
            if pattern.search(data) or service_role_jwt(data):
                found = True
                break
            tail = data[-4096:]
except Exception:
    raise SystemExit(2)
raise SystemExit(0 if found else 1)
PY
  case "$scan_status" in
    0)
      echo "provider credential material detected in payload: $label" >&2
      failed=1
      ;;
    1) ;;
    *)
      echo "scan engine runtime failure: $label" >&2
      return 2
      ;;
  esac
}

for target in "$@"; do
  test -f "$target" && test ! -L "$target" || { echo "non-regular scan target" >&2; exit 2; }
  scan_file "$target" "outer/$(basename "$target")"
  case "$target" in
    *.aab|*.apk|*.ipa|*.zip)
      digest="$(shasum -a 256 "$target" | awk '{print $1}')"
      destination="$scan_root/extracted/$digest"
      payload_list="$scan_root/payloads-$digest.list"
      mkdir -p "$destination"
      "$scan_engine" - "$target" "$destination" "$payload_list" <<'PY'
import os, pathlib, sys, zipfile
archive, root, payload_list = (
    pathlib.Path(sys.argv[1]),
    pathlib.Path(sys.argv[2]).resolve(),
    pathlib.Path(sys.argv[3]),
)
payloads = []
with zipfile.ZipFile(archive) as z:
    for member in z.infolist():
        out = (root / member.filename).resolve()
        if root not in out.parents and out != root:
            raise SystemExit('unsafe archive member')
        if member.is_dir():
            out.mkdir(parents=True, exist_ok=True)
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
            with z.open(member) as src, out.open('wb') as dst:
                while chunk := src.read(1024 * 1024):
                    dst.write(chunk)
            payloads.append(member.filename)
with payload_list.open('wb') as manifest:
    for relative in sorted(payloads):
        manifest.write(os.fsencode(relative) + b'\0')
PY
      while IFS= read -r -d '' relative; do
        scan_file "$destination/$relative" "extracted/$digest/$relative"
      done < "$payload_list"
      ;;
  esac
done
LC_ALL=C sort -o "$inventory" "$inventory"
exit "$failed"
