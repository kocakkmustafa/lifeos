#!/usr/bin/env bash
set -euo pipefail

scan_root="${BYOK_SCAN_ROOT:?set BYOK_SCAN_ROOT to a task-local evidence directory}"
test "${1:-}" = --inventory || { echo "usage: provider_binary_secret_check.sh --inventory FILE PATH..." >&2; exit 2; }
inventory="$2"
shift 2
test "$#" -ge 1 || { echo "no scan target" >&2; exit 2; }
mkdir -p "$scan_root/extracted" "$(dirname "$inventory")"
: > "$inventory"
pattern='hf_[A-Za-z0-9]{12,}|HUGGINGFACE_TOKEN|COINGECKO_API_KEY|FINNHUB_API_KEY|x-cg-demo-api-key.{0,24}[A-Za-z0-9_-]{12,}|x-finnhub-token.{0,24}[A-Za-z0-9_-]{12,}'
failed=0

scan_file() {
  local file="$1" label="$2" digest
  digest="$(shasum -a 256 "$file" | awk '{print $1}')"
  printf '%s  %s\n' "$digest" "$label" >> "$inventory"
  if rg -q "$pattern" < <(strings -a "$file"); then
    echo "provider credential material detected in payload: $label" >&2
    failed=1
  fi
}

for target in "$@"; do
  test -f "$target" && test ! -L "$target" || { echo "non-regular scan target" >&2; exit 2; }
  scan_file "$target" "outer/$(basename "$target")"
  case "$target" in
    *.aab|*.apk|*.ipa|*.zip)
      digest="$(shasum -a 256 "$target" | awk '{print $1}')"
      destination="$scan_root/extracted/$digest"
      mkdir -p "$destination"
      python3 - "$target" "$destination" <<'PY'
import pathlib, sys, zipfile
archive, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).resolve()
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
PY
      while IFS= read -r -d '' payload; do
        relative="${payload#"$destination"/}"
        scan_file "$payload" "extracted/$digest/$relative"
      done < <(find "$destination" -type f -print0 | sort -z)
      ;;
  esac
done
LC_ALL=C sort -o "$inventory" "$inventory"
exit "$failed"
