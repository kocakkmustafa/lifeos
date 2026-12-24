#!/usr/bin/env bash
# LIFEOS-P0-06 — the binary and the store listing must describe the same app.
#
# Roadmap §9 LIFEOS-P0-06: "Store adı, metadata, izinler ve beyanlar binary ile
# aynı; kullanıcı çalışan support/privacy URL bulur."
#
# What this gate is for: a store listing drifts silently. Nothing in a build
# fails when the description promises a language the binary does not really
# speak, or when a support URL starts 404ing. The listing is the only part of
# the product a reviewer reads before deciding, and the only part no test
# touches.
#
# Deliberately NOT in here: anything that needs App Store Connect credentials.
# A gate that skips when it cannot reach the API is worse than no gate — it
# reports success for a check it never ran. Live ASC assertions belong to the
# manually run package (MANUAL-LIFEOS-BRAND-01), and the store-side facts this
# script compares against are pinned in tool/store_claims.json, which a human
# updates when the listing changes.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_FILES_ONLY=0
REPO_ROOT="$HERE"
CLAIMS=""
CLAIMS_EXPLICIT=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --local-files-only)
      LOCAL_FILES_ONLY=1
      shift
      ;;
    --repo-root)
      [ "$#" -ge 2 ] || { echo "--repo-root requires a path" >&2; exit 2; }
      REPO_ROOT="$2"
      shift 2
      ;;
    --claims-file)
      [ "$#" -ge 2 ] || { echo "--claims-file requires a path" >&2; exit 2; }
      CLAIMS="$2"
      CLAIMS_EXPLICIT=1
      shift 2
      ;;
    *)
      echo "Usage: $0 [--local-files-only] [--repo-root PATH] [--claims-file PATH]" >&2
      exit 2
      ;;
  esac
done

cd "$REPO_ROOT"
[ -n "$CLAIMS" ] || CLAIMS="$REPO_ROOT/tool/store_claims.json"
FAIL=0
note() { echo "   $*"; }
bad()  { echo "❌ $*"; FAIL=1; }
ok()   { echo "✅ $*"; }

echo "🏪 Store metadata contract"

[ -x "$HERE/tool/provider_binary_secret_check.sh" ] || {
  bad "provider binary secret scanner is missing or not executable"
}
if ! grep -q 'PrivacyInfo.xcprivacy in Resources' \
    "$REPO_ROOT/ios/Runner.xcodeproj/project.pbxproj"; then
  bad "PrivacyInfo.xcprivacy is not bound to Runner resources"
else
  ok "PrivacyInfo.xcprivacy Runner resource membership"
fi

# ── 1. The listing's facts have to exist before anything can be checked ──────
if [ ! -f "$CLAIMS" ]; then
  bad "$CLAIMS is missing. It pins what the live listing says; without it this
      script would silently check nothing."
  exit 1
fi

SEALED_READBACK=1
if [ "$LOCAL_FILES_ONLY" -eq 1 ] && [ "$CLAIMS_EXPLICIT" -eq 0 ]; then
  SEALED_READBACK=0
  if ! LOCAL_CLAIMS_REPORT="$(python3 - "$CLAIMS" <<'PY'
import json
import re
import sys

try:
    claims = json.load(open(sys.argv[1]))
except (OSError, json.JSONDecodeError) as error:
    print(f'claims JSON is unreadable: {error}')
    raise SystemExit(1)

validators = {
    'version': lambda value: isinstance(value, str) and
        re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', value),
    'bundleId': lambda value: isinstance(value, str) and
        re.fullmatch(r'[A-Za-z0-9.-]+', value),
    'ascAppId': lambda value: isinstance(value, str) and value.isdigit(),
    'primaryLocale': lambda value: isinstance(value, str) and
        re.fullmatch(r'[a-z]{2}', value),
    'completeLocales': lambda value: isinstance(value, list) and bool(value) and
        all(isinstance(locale, str) and re.fullmatch(r'[a-z]{2}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?', locale)
            for locale in value) and len(value) == len(set(value)),
    'urls': lambda value: isinstance(value, list) and value and
        all(isinstance(url, str) and re.match(r'https://', url)
            for url in value),
    'localeCompleteThreshold': lambda value: isinstance(value, int) and
        0 <= value <= 100,
    'partialLocalesDisclosed': lambda value: isinstance(value, bool),
}
for field, validator in validators.items():
    if not validator(claims.get(field)):
        print(f'local claims schema invalid: {field}')
        raise SystemExit(1)

target = claims.get('localReleaseTarget')
if not isinstance(target, dict) or set(target) != {'version', 'buildNumber'}:
    print('local claims schema invalid: localReleaseTarget')
    raise SystemExit(1)
if not validators['version'](target['version']):
    print('local claims schema invalid: localReleaseTarget.version')
    raise SystemExit(1)
if (not isinstance(target['buildNumber'], str) or
        not re.fullmatch(r'[0-9]+', target['buildNumber'])):
    print('local claims schema invalid: localReleaseTarget.buildNumber')
    raise SystemExit(1)

print('completeLocales=' + str(sorted(set(claims['completeLocales']))))
PY
)"; then
    bad "$LOCAL_CLAIMS_REPORT"
    exit 1
  fi
  ok "local product-claim schema"
  note "$LOCAL_CLAIMS_REPORT"
  note "historical ASC snapshot is not current store proof; sealed ASC and Android store readback remain external gates"
else
  if ! CLAIMS_SEAL="$(python3 - "$CLAIMS" <<'PY'
import datetime as dt
import hashlib
import hmac
import json
import os
import re
import sys

try:
    claims = json.load(open(sys.argv[1]))
except (OSError, json.JSONDecodeError) as error:
    print(f'claims JSON is unreadable: {error}')
    raise SystemExit(1)

if claims.get('schemaVersion') != 1:
    print(f"unsupported claims schemaVersion: {claims.get('schemaVersion')!r}")
    raise SystemExit(1)

validators = {
    'version': lambda value: isinstance(value, str) and
        re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', value),
    'bundleId': lambda value: isinstance(value, str) and
        re.fullmatch(r'[A-Za-z0-9.-]+', value),
    'ascAppId': lambda value: isinstance(value, str) and value.isdigit(),
    'primaryLocale': lambda value: isinstance(value, str) and
        re.fullmatch(r'[a-z]{2}', value),
    'storeLocalizations': lambda value: isinstance(value, list) and
        all(isinstance(locale, str) and re.fullmatch(r'[a-z]{2}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?', locale)
            for locale in value),
    'completeLocales': lambda value: isinstance(value, list) and bool(value) and
        all(isinstance(locale, str) and re.fullmatch(r'[a-z]{2}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?', locale)
            for locale in value) and len(value) == len(set(value)),
    'urls': lambda value: isinstance(value, list) and value and
        all(isinstance(url, str) and re.match(r'https://', url)
            for url in value),
    'localeCompleteThreshold': lambda value: isinstance(value, int) and
        0 <= value <= 100,
    'partialLocalesDisclosed': lambda value: isinstance(value, bool),
}
for field, validator in validators.items():
    if not validator(claims.get(field)):
        print(f'claims schema invalid: {field}')
        raise SystemExit(1)

readback = claims.get('readback')
if not isinstance(readback, dict):
    print('readback authenticity metadata is missing')
    raise SystemExit(1)
if readback.get('source') != 'app-store-connect-signed-in-readback':
    print('readback source is not an App Store Connect signed-in readback')
    raise SystemExit(1)
receipt = readback.get('receiptSha256', '')
if not isinstance(receipt, str) or not re.fullmatch(r'[0-9a-f]{64}', receipt):
    print('readback receiptSha256 is invalid')
    raise SystemExit(1)

receipt_reference = readback.get('receiptPath')
if (not isinstance(receipt_reference, str) or not receipt_reference or
        os.path.isabs(receipt_reference)):
    print('readback receiptPath is invalid')
    raise SystemExit(1)
claims_directory = os.path.realpath(os.path.dirname(sys.argv[1]) or '.')
receipt_path = os.path.realpath(
    os.path.join(claims_directory, receipt_reference))
try:
    receipt_is_scoped = os.path.commonpath(
        [claims_directory, receipt_path]) == claims_directory
except ValueError:
    receipt_is_scoped = False
if not receipt_is_scoped:
    print('readback receiptPath escapes the claims directory')
    raise SystemExit(1)
if not os.path.isfile(receipt_path):
    print('readback receipt is missing')
    raise SystemExit(1)
try:
    with open(receipt_path, 'rb') as handle:
        receipt_bytes = handle.read()
except OSError as error:
    print(f'readback receipt is unreadable: {error}')
    raise SystemExit(1)
actual_receipt_sha256 = hashlib.sha256(receipt_bytes).hexdigest()
if not hmac.compare_digest(receipt, actual_receipt_sha256):
    print('readback receipt SHA-256 mismatch')
    raise SystemExit(1)
try:
    receipt_fields = json.loads(receipt_bytes)
except (UnicodeDecodeError, json.JSONDecodeError) as error:
    print(f'readback receipt JSON is invalid: {error}')
    raise SystemExit(1)
if not isinstance(receipt_fields, dict):
    print('readback receipt JSON must be an object')
    raise SystemExit(1)

raw_observed = readback.get('observedAtUtc')
try:
    observed = dt.datetime.fromisoformat(raw_observed.replace('Z', '+00:00'))
except (AttributeError, ValueError):
    print('readback observedAtUtc is invalid')
    raise SystemExit(1)
if observed.tzinfo is None:
    print('readback observedAtUtc must include a timezone')
    raise SystemExit(1)
now = dt.datetime.now(dt.timezone.utc)
observed = observed.astimezone(dt.timezone.utc)
if observed > now + dt.timedelta(minutes=5):
    print('readback timestamp is in the future')
    raise SystemExit(1)
if now - observed > dt.timedelta(days=7):
    print('readback is stale')
    raise SystemExit(1)

build = claims.get('buildNumber')
if not isinstance(build, str) or not re.fullmatch(r'[0-9]+', build):
    print('sealed store buildNumber is missing or invalid')
    raise SystemExit(1)
android_locales = claims.get('androidStoreLocalizations')
if not isinstance(android_locales, list) or not all(
    isinstance(locale, str) and re.fullmatch(r'[a-z]{2}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?', locale)
    for locale in android_locales
):
    print('androidStoreLocalizations is missing or invalid')
    raise SystemExit(1)

expected_receipt_fields = {
    'source': readback['source'],
    'version': claims['version'],
    'buildNumber': build,
    'storeLocalizations': claims['storeLocalizations'],
    'androidStoreLocalizations': android_locales,
}
for field, expected in expected_receipt_fields.items():
    actual = receipt_fields.get(field)
    if field.endswith('Localizations'):
        if not isinstance(actual, list) or not all(
            isinstance(locale, str) for locale in actual
        ):
            print(f'readback receipt {field} mismatch')
            raise SystemExit(1)
        actual = sorted(actual)
        expected = sorted(expected)
    if actual != expected:
        print(f'readback receipt {field} mismatch')
        raise SystemExit(1)

print(observed.isoformat())
PY
)"; then
    bad "$CLAIMS_SEAL"
    exit 1
  fi
  ok "sealed store readback schema, freshness and receipt binding"
  note "readback observed at $CLAIMS_SEAL"
fi

VERSION_FULL="$(grep -E '^version:' pubspec.yaml | sed -E 's/version:[[:space:]]*//' | tr -d '[:space:]')"
VERSION_PUBSPEC="${VERSION_FULL%%+*}"
BUILD_PUBSPEC="${VERSION_FULL##*+}"
if [ "$SEALED_READBACK" -eq 1 ]; then
  VERSION_CLAIMED="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$CLAIMS")"
  BUILD_CLAIMED="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["buildNumber"])' "$CLAIMS")"
else
  VERSION_CLAIMED="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["localReleaseTarget"]["version"])' "$CLAIMS")"
  BUILD_CLAIMED="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["localReleaseTarget"]["buildNumber"])' "$CLAIMS")"
fi
if [ "$VERSION_PUBSPEC" != "$VERSION_CLAIMED" ]; then
  if [ "$SEALED_READBACK" -eq 1 ]; then
    bad "pubspec version $VERSION_PUBSPEC != store listing version $VERSION_CLAIMED.
      Either the build was bumped without the listing, or $CLAIMS is stale —
      both mean the metadata below is describing a different binary."
  else
    bad "pubspec version $VERSION_PUBSPEC != local release target version $VERSION_CLAIMED"
  fi
else
  if [ "$SEALED_READBACK" -eq 1 ]; then
    ok "version $VERSION_PUBSPEC matches the sealed listing"
  else
    ok "version $VERSION_PUBSPEC matches the canonical local release claim"
  fi
fi
if [ "$VERSION_FULL" = "$VERSION_PUBSPEC" ]; then
  bad "pubspec version has no +build number"
elif [ "$BUILD_PUBSPEC" != "$BUILD_CLAIMED" ]; then
  if [ "$SEALED_READBACK" -eq 1 ]; then
    bad "build number $BUILD_PUBSPEC != sealed store build $BUILD_CLAIMED"
  else
    bad "build number $BUILD_PUBSPEC != local release target build $BUILD_CLAIMED"
  fi
else
  if [ "$SEALED_READBACK" -eq 1 ]; then
    ok "build $BUILD_PUBSPEC matches the sealed listing"
  else
    ok "build $BUILD_PUBSPEC matches the canonical local release claim"
  fi
fi

# ── 2. Bundle identifiers ───────────────────────────────────────────────────
BUNDLE_CLAIMED="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["bundleId"])' "$CLAIMS")"
if ! grep -q "PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_CLAIMED;" ios/Runner.xcodeproj/project.pbxproj; then
  bad "iOS bundle id does not include $BUNDLE_CLAIMED"
else
  ok "iOS bundle id $BUNDLE_CLAIMED"
fi
if ! grep -q "applicationId = \"$BUNDLE_CLAIMED\"" android/app/build.gradle.kts 2>/dev/null \
   && ! grep -q "applicationId \"$BUNDLE_CLAIMED\"" android/app/build.gradle 2>/dev/null; then
  bad "Android applicationId is not $BUNDLE_CLAIMED"
else
  ok "Android applicationId $BUNDLE_CLAIMED"
fi

# ── 3. Runner version numbers must come FROM the build, not another target ──
# A project-wide grep can pass because a widget uses Flutter variables while
# Runner itself is hardcoded. Inspect only buildSettings blocks whose exact
# bundle identifier is the main application.
if RUNNER_VERSION_REPORT="$(python3 - "$BUNDLE_CLAIMED" <<'PY'
import io
import plistlib
import re
import sys

source = io.open(
    'ios/Runner.xcodeproj/project.pbxproj', encoding='utf-8').read()
bundle = re.escape(sys.argv[1])
blocks = re.findall(r'buildSettings = \{(.*?)\n\s*\};', source, re.S)
runner = [
    block for block in blocks
    if re.search(rf'PRODUCT_BUNDLE_IDENTIFIER = {bundle};', block)
]
expected = {'CURRENT_PROJECT_VERSION': '"$(FLUTTER_BUILD_NUMBER)"'}
bad = []
for index, block in enumerate(runner, start=1):
    for key, value in expected.items():
        if not re.search(rf'{key}\s*=\s*{re.escape(value)};', block):
            bad.append(f'Runner config {index}: {key}')
with open('ios/Runner/Info.plist', 'rb') as handle:
    info = plistlib.load(handle)
if info.get('CFBundleShortVersionString') != '$(FLUTTER_BUILD_NAME)':
    bad.append('Runner Info.plist: CFBundleShortVersionString')
if info.get('CFBundleVersion') != '$(FLUTTER_BUILD_NUMBER)':
    bad.append('Runner Info.plist: CFBundleVersion')
if len(runner) != 3 or bad:
    detail = ', '.join(bad) if bad else f'expected 3 Runner configs, found {len(runner)}'
    print('Runner build configuration is not driven by Flutter version variables: ' + detail)
    raise SystemExit(1)
print(f'{len(runner)} Runner build configurations')
PY
)"; then
  ok "$RUNNER_VERSION_REPORT use Flutter version variables"
else
  bad "$RUNNER_VERSION_REPORT"
fi

# ── 4. Every URL the listing shows a user must actually answer ──────────────
# HTTP 200 ALONE PROVES NOTHING, and this check shipped believing it did. The
# live support URL in the listing returned 200 and rendered "404 Page not
# found": the origin is a client-rendered SPA that serves the same shell for
# every path. A status-code check blessed a page that does not exist.
#
# So each URL is compared against a control path on the same origin that
# certainly does not exist. If the origin 404s the control, its status codes
# mean something and 200 is real. If it answers 200 with the SAME body, the
# origin cannot distinguish — and this gate must say so rather than pass.
if [ "$LOCAL_FILES_ONLY" -eq 1 ]; then
  note "local-files-only mode: live listing URLs were NOT evaluated; this is
   not a store-ready PASS. Run the default command for the mandatory live gate."
else
  while IFS= read -r url; do
    [ -z "$url" ] && continue
    origin="$(printf '%s' "$url" | sed -E 's#^(https?://[^/]+).*#\1#')"
    control="$origin/__store-metadata-check-control-path__"
    code="$(curl -s -o /dev/null -w '%{http_code}' -L --max-time 25 "$url" || echo 000)"
    ccode="$(curl -s -o /dev/null -w '%{http_code}' -L --max-time 25 "$control" || echo 000)"
    if [ "$code" != "200" ]; then
      bad "listing URL returned $code: $url"
      continue
    fi
    # A bare origin has no path to be wrong about — its root exists by
    # definition, so the control comparison would flag every SPA homepage and say
    # nothing true. The failure this catches is "a PATH that does not exist
    # answers 200", so it only applies when there is a path.
    path="$(printf '%s' "$url" | sed -E 's#^https?://[^/]+##; s#[?#].*##')"
    if [ "$ccode" = "200" ] && [ -n "$path" ] && [ "$path" != "/" ]; then
      uhash="$(curl -s -L --max-time 25 "$url" | shasum | cut -d' ' -f1)"
      chash="$(curl -s -L --max-time 25 "$control" | shasum | cut -d' ' -f1)"
      if [ "$uhash" = "$chash" ]; then
        bad "$url answers 200 but so does a path that cannot exist, with an
        identical body. This origin serves one shell for every route, so its
        status code cannot tell you the page is real — render it and look.
        (Exactly how a support URL that shows '404 Page not found' passed.)"
        continue
      fi
    fi
    note "200  $url  (control $ccode)"
  done < <(python3 -c 'import json,sys;[print(u) for u in json.load(open(sys.argv[1]))["urls"]]' "$CLAIMS")
  [ $FAIL -eq 0 ] && ok "every listing URL answers 200 and its origin distinguishes real paths"
fi

# ── 5. Permission strings ───────────────────────────────────────────────────
# Apple rejects an empty or placeholder purpose string, and a capability the
# binary requests without one is a 5.1.1 finding.
MISSING_PURPOSE="$(python3 - <<'PY'
import plistlib, sys
with open('ios/Runner/Info.plist','rb') as f:
    p = plistlib.load(f)
bad = [k for k, v in p.items()
       if k.endswith('UsageDescription')
       and (not isinstance(v, str) or len(v.strip()) < 30
            or 'TODO' in v or 'lorem' in v.lower())]
print(','.join(bad))
PY
)"
if [ -n "$MISSING_PURPOSE" ]; then
  bad "purpose strings missing/placeholder/too short: $MISSING_PURPOSE"
else
  ok "every iOS usage description is present and substantive"
fi

# ── 6. Localization: what we SHIP must match what we CLAIM ──────────────────
# Flutter derives supportedLocales from whatever ARB files exist, so adding a
# half-finished translation silently advertises that language to the OS. The
# user then sees a mixture of their language and English, which is not what a
# listing saying "available in X" leads them to expect.
python3 - "$CLAIMS" "$SEALED_READBACK" <<'PY' || FAIL=1
import glob, io, json, os, plistlib, re, sys
claims = json.load(open(sys.argv[1]))
sealed_readback = sys.argv[2] == '1'
complete_claimed = set(claims['completeLocales'])
# This map is the canonical file/tag boundary, not a store-publication claim.
arb_tags = {'en': 'en', 'tr': 'tr', 'es_419': 'es-419', 'pt_BR': 'pt-BR',
            'de': 'de', 'fr': 'fr', 'ja': 'ja', 'ar': 'ar',
            'it': 'it', 'ko': 'ko', 'id': 'id', 'pl': 'pl', 'hi': 'hi',
            'zh_Hans': 'zh-Hans', 'es': 'es', 'pt': 'pt', 'zh': 'zh'}
alias_targets = {'es': 'es-419', 'pt': 'pt-BR', 'zh': 'zh-Hans'}
approved_product = set(arb_tags.values()) - set(alias_targets)
if complete_claimed - approved_product:
    print('product completeLocales contains unsupported/generated-only tags')
    raise SystemExit(1)
base = json.load(io.open('lib/l10n/app_en.arb', encoding='utf-8'))
bkeys = {k for k in base if not k.startswith('@')}
shipped, failures, arb_contents = {}, [], {}

# Parse braces and ICU branches, without treating translated branch text as
# argument names. Runtime ICU/gen-l10n acceptance remains a separate gate.
def icu_contract(text):
    args, controls = set(), {}
    def ws(i):
        while i < len(text) and text[i].isspace(): i += 1
        return i
    def message(i, nested=False):
        while i < len(text):
            if text[i] == '}':
                if not nested: raise ValueError('unexpected closing brace')
                return i + 1
            if text[i] != '{': i += 1; continue
            i = argument(i + 1)
        if nested: raise ValueError('unclosed ICU branch')
        return i
    def argument(i):
        i = ws(i)
        match = re.match(r'[A-Za-z_][A-Za-z0-9_]*', text[i:])
        if not match: raise ValueError('invalid argument name')
        name = match.group(); args.add(name); i = ws(i + len(name))
        if i >= len(text): raise ValueError('unclosed argument')
        if text[i] == '}': return i + 1
        if text[i] != ',': raise ValueError('expected argument comma')
        i = ws(i + 1); match = re.match(r'[A-Za-z]+', text[i:])
        if not match: raise ValueError('invalid argument type')
        kind = match.group(); i = ws(i + len(kind))
        if kind not in ('plural', 'select', 'selectordinal'):
            if kind not in ('number', 'date', 'time'):
                raise ValueError('unsupported ICU argument type')
            close = text.find('}', i)
            if close < 0 or '{' in text[i:close]: raise ValueError('bad format')
            return close + 1
        if i >= len(text) or text[i] != ',': raise ValueError('missing ICU body')
        i = ws(i + 1); categories = set()
        offset = re.match(r'offset:\s*\d+', text[i:])
        if offset: i = ws(i + len(offset.group()))
        while i < len(text) and text[i] != '}':
            match = re.match(r'(?:=\d+|[A-Za-z][A-Za-z0-9_]*)', text[i:])
            if not match: raise ValueError('invalid ICU selector')
            selector = match.group(); i = ws(i + len(selector))
            if selector in categories: raise ValueError('duplicate ICU selector')
            if kind != 'select' and not (selector.startswith('=') or selector in
                    {'zero', 'one', 'two', 'few', 'many', 'other'}):
                raise ValueError('invalid plural category')
            categories.add(selector)
            if i >= len(text) or text[i] != '{': raise ValueError('missing ICU branch')
            i = ws(message(i + 1, True))
        if i >= len(text) or 'other' not in categories:
            raise ValueError('unclosed ICU or missing other')
        if name in controls and controls[name] != (kind, categories):
            raise ValueError('inconsistent repeated ICU control')
        controls[name] = (kind, categories)
        return i + 1
    message(0)
    return args, controls

# Narrow compatibility for existing Turkish grammar, not a waiver for new keys.
tr_legacy_plural = {
    'homeMetricHabits', 'lifeGoalsSummary', 'todayHydrationRecordCount',
    'lifeDashboardGoalsStreak', 'healthMealsCount', 'aiConfirmApplyActions',
    'educationPomodoroUnsavedBlocks', 'healthInsightScreeningOverdueTitle',
    'healthInsightScreeningOverdueReason', 'assetsHomeCount', 'assetsHomeDue',
    'assetsDueInDays', 'assetsKmRemaining', 'daySummaryLessons',
    'daySummaryRoutines', 'daySummaryWorkouts',
}
base_contracts = {}
for key in sorted(bkeys):
    try: base_contracts[key] = icu_contract(base[key])
    except (TypeError, ValueError) as error:
        failures.append(f'en {key}: invalid ICU: {error}')

for f in sorted(glob.glob('lib/l10n/app_*.arb')):
    suffix = os.path.basename(f)[4:-4]
    loc = arb_tags.get(suffix)
    if loc is None:
        failures.append(f'non-canonical or unsupported ARB filename: {os.path.basename(f)}')
        continue
    d = json.load(io.open(f, encoding='utf-8'))
    k = {x for x in d if not x.startswith('@')}
    arb_contents[loc] = d
    if loc not in alias_targets:
        shipped[loc] = 100 * len(k & bkeys) // max(1, len(bkeys))
    if k != bkeys:
        failures.append(f'{loc} ARB key parity failed: missing={sorted(bkeys-k)}, extra={sorted(k-bkeys)}')
    if str(d.get('@@locale', '')).replace('_', '-') != loc:
        failures.append(f'{loc} ARB @@locale does not match its canonical filename')
    for key in sorted(k & bkeys):
        if not isinstance(d[key], str) or not d[key].strip():
            failures.append(f'{loc} {key}: empty/non-string translation'); continue
        try:
            names, controls = icu_contract(d[key])
            base_names, base_controls = base_contracts[key]
            if names != base_names: raise ValueError('argument names differ')
            for name, (kind, selectors) in base_controls.items():
                actual = controls.get(name)
                legacy_plural = (loc == 'tr' and key in tr_legacy_plural
                                 and kind == 'plural')
                required = selectors - {'one', '=1'} if legacy_plural else selectors
                if actual is None:
                    if not (legacy_plural and required == {'other'}):
                        raise ValueError(f'ICU control/category lost: {name}')
                elif actual[0] != kind or not required <= actual[1]:
                    raise ValueError(f'ICU control/category lost: {name}')
                if kind == 'select' and actual is not None and actual[1] != selectors:
                    raise ValueError(f'select alternatives changed: {name}')
            for name, (kind, _) in controls.items():
                if name not in base_controls or base_controls[name][0] != kind:
                    raise ValueError(f'unexpected ICU control: {name}')
            meta = d.get('@' + key, {})
            base_meta = base.get('@' + key, {})
            if not isinstance(meta, dict): raise ValueError('metadata is not an object')
            source_defs = base_meta.get('placeholders', {})
            local_defs = meta.get('placeholders', source_defs)
            if not isinstance(local_defs, dict) or set(local_defs) != set(source_defs):
                raise ValueError('placeholder metadata names differ')
            for name, definition in source_defs.items():
                inferred = 'num' if base_controls.get(name, ('',))[0] in ('plural', 'selectordinal') else 'String'
                def signature(value):
                    if not isinstance(value, dict): raise ValueError('invalid placeholder metadata')
                    return (value.get('type', inferred), value.get('format'),
                            value.get('optionalParameters'), value.get('isCustomDateFormat'))
                if signature(local_defs[name]) != signature(definition):
                    raise ValueError(f'placeholder metadata contract differs: {name}')
        except (KeyError, TypeError, ValueError) as error:
            failures.append(f'{loc} {key}: ICU/metadata contract: {error}')

expected_aliases = {alias for alias, target in alias_targets.items()
                    if target in complete_claimed}
actual_aliases = set(arb_contents) & set(alias_targets)
if actual_aliases != expected_aliases:
    failures.append('generated-only ARB aliases differ: ' + str(sorted(actual_aliases)))
for alias in sorted(actual_aliases):
    target = alias_targets[alias]
    # The sole allowed difference is @@locale. IDs, messages and metadata all
    # derive byte-for-value from the regional translation, never a new language.
    without_locale = lambda data: {k: v for k, v in data.items() if k != '@@locale'}
    if target not in arb_contents or without_locale(arb_contents[alias]) != without_locale(arb_contents[target]):
        failures.append(f'generated alias {alias} differs from {target} content/metadata')
with open('ios/Runner/Info.plist', 'rb') as f:
    declared_bundle = plistlib.load(f).get('CFBundleLocalizations', [])
bundle_locales = set(declared_bundle)
if len(bundle_locales) != len(declared_bundle): failures.append('duplicate bundle locale')

def parse_locales(source, field):
    pattern = rf'static const (?:List<Locale> )?{field}\s*=\s*<Locale>\[(.*?)\];'
    supported_match = re.search(pattern, source, re.S)
    result = set()
    if not supported_match:
        failures.append('could not parse ' + field + ' Locale list'); return result
    body = re.sub(r'//[^\n]*', '', supported_match.group(1))
    expressions = re.findall(r'Locale(?:\.fromSubtags)?\([^)]*\)', body)
    remaining = re.sub(r'Locale(?:\.fromSubtags)?\([^)]*\)', '', body)
    if remaining.strip(' ,\r\n\t'): failures.append('unsupported Locale expression')
    for expression in expressions:
        simple = re.fullmatch(r"Locale\(\s*'([a-z]{2})'\s*(?:,\s*'([A-Z]{2}|[0-9]{3})'\s*)?,?\)", expression)
        named = re.fullmatch(r"Locale\.fromSubtags\((.*?)\)", expression, re.S)
        if simple:
            tag = '-'.join(x for x in simple.groups() if x)
        elif named:
            fields, tail = {}, named.group(1).strip()
            while tail:
                pair = re.match(r"(languageCode|scriptCode|countryCode)\s*:\s*'([A-Za-z0-9]+)'\s*(?:,\s*|$)", tail)
                if not pair or pair.group(1) in fields:
                    fields = {}; break
                fields[pair.group(1)] = pair.group(2)
                tail = tail[pair.end():]
            valid = re.fullmatch('[a-z]{2}', fields.get('languageCode', ''))
            valid = valid and ('scriptCode' not in fields or re.fullmatch('[A-Z][a-z]{3}', fields['scriptCode']))
            valid = valid and ('countryCode' not in fields or re.fullmatch('[A-Z]{2}|[0-9]{3}', fields['countryCode']))
            if not valid:
                failures.append('unsupported Locale expression: ' + expression); continue
            tag = '-'.join(fields[key] for key in ('languageCode', 'scriptCode', 'countryCode') if key in fields)
        else:
            failures.append('unsupported Locale expression: ' + expression); continue
        if tag in result: failures.append('duplicate Locale: ' + tag)
        result.add(tag)
    return result

generated = io.open('lib/l10n/app_localizations.dart', encoding='utf-8').read()
generated_locales = parse_locales(generated, 'supportedLocales')
expected_generated = complete_claimed | expected_aliases
if generated_locales != expected_generated:
    failures.append(f'generated AppLocalizations.supportedLocales={sorted(generated_locales)} != product+aliases={sorted(expected_generated)}')
product = io.open('lib/core/localization/app_locale.dart', encoding='utf-8').read()
runtime_locales = parse_locales(product, 'supported')
application = io.open('lib/app/app.dart', encoding='utf-8').read()
if not re.search(r'supportedLocales:\s*AppLocale\.supported\b', application):
    failures.append('MaterialApp must expose AppLocale.supported, not generated aliases')
if not re.search(r'localeListResolutionCallback:\s*AppLocale\.resolve\b', application):
    failures.append('MaterialApp must resolve base es/pt through AppLocale.resolve')
local_contracts = {'product ARB files': set(shipped),
    'AppLocale.supported': runtime_locales,
    'Info.plist CFBundleLocalizations': bundle_locales}
for label, locales in local_contracts.items():
    if locales != complete_claimed:
        failures.append(f'{label}={sorted(locales)} != completeLocales={sorted(complete_claimed)}')
print('   generated-only aliases=' + str(sorted(expected_aliases)) +
      '; generated locales=' + str(sorted(generated_locales)))

store_localizations = set(claims.get('storeLocalizations', []))
android_store_localizations = set(claims.get('androidStoreLocalizations', []))
if sealed_readback:
    for label, locales in [('sealed ASC storeLocalizations', store_localizations),
                          ('Android storeLocalizations', android_store_localizations)]:
        if complete_claimed - locales:
            failures.append('missing from ' + label + ': ' + str(sorted(complete_claimed-locales)))
        if locales - complete_claimed:
            failures.append(label + ' absent from completeLocales: ' + str(sorted(locales-complete_claimed)))

native_android_locales = set()
for directory in glob.glob('android/app/src/main/res/values-*'):
    qualifier = os.path.basename(directory)[len('values-'):]
    simple = re.fullmatch(r'([a-z]{2})(?:-r([A-Z]{2}|[0-9]{3}))?', qualifier)
    bcp47 = re.fullmatch(r'b\+([a-z]{2})(?:\+([A-Z][a-z]{3}))?(?:\+([A-Z]{2}|[0-9]{3}))?', qualifier)
    match = simple or bcp47
    if match: native_android_locales.add('-'.join(x for x in match.groups() if x))
unsupported_native = native_android_locales - complete_claimed
if unsupported_native:
    failures.append('Android native resource locales absent from completeLocales: ' + str(sorted(unsupported_native)))
# Key coverage is a structural guard, never linguistic, visual or store acceptance.
print('   locale key coverage (not linguistic acceptance): ' +
      ', '.join(f'{l} {p}%' for l, p in sorted(shipped.items())))
print('   local locale contract: ' + '; '.join(
    f'{label}={sorted(locales)}'
    for label, locales in local_contracts.items()))
if sealed_readback:
    print('   sealed ASC storeLocalizations=' + str(sorted(store_localizations)))
    print('   Android storeLocalizations=' +
          str(sorted(android_store_localizations)))
else:
    print('   external ASC and Android store localization readback not evaluated')
print('   Android native resource locales=' +
      str(sorted(native_android_locales)) +
      ' (Flutter ARB/runtime locale set remains authoritative)')
for f in failures:
    print(f'❌ {f}')
sys.exit(1 if failures else 0)
PY
if [ $FAIL -eq 0 ]; then
  if [ "$SEALED_READBACK" -eq 1 ]; then
    ok "shipped locales match the sealed store readback"
  else
    ok "shipped locales match the canonical local claim"
  fi
fi

echo
if python3 - "$REPO_ROOT" <<'PY'
from pathlib import Path
import re
import sys

root = Path(sys.argv[1]).resolve()
service = (root / "lib/core/services/subscription_service.dart").read_text()
paywall = (root / "lib/features/paywall/paywall_screen.dart").read_text()
review = (root / "docs/store/review-notes-template.md").read_text()
symbols = {
    "kPremiumMonthlyId": "lifeos.premium.monthly",
    "kPremiumYearlyId": "lifeos.premium.yearly",
    "_kPlusMonthlyId": "com.mustafakaankocak.lifeos.plus.monthly",
    "_kPlusYearlyId": "com.mustafakaankocak.lifeos.plus.yearly",
    "_kProMonthlyId": "com.mustafakaankocak.lifeos.pro.monthly",
    "_kProYearlyId": "com.mustafakaankocak.lifeos.pro.yearly",
    "_kProLifetimeId": "com.mustafakaankocak.lifeos.pro.lifetime",
}

def ids(name):
    match = re.search(
        rf"static const Set<String> {name} = \{{(?P<body>.*?)\}};",
        service,
        re.DOTALL,
    )
    if match is None:
        raise ValueError(f"missing set: {name}")
    names = {token.strip() for token in match.group("body").split(",")
             if token.strip()}
    if names - symbols.keys():
        raise ValueError(f"unknown identifier in {name}")
    return {symbols[token] for token in names}

failures = []
for name in ("kPremiumMonthlyId", "kPremiumYearlyId"):
    match = re.search(rf"static const {name}\s*=\s*'([^']+)';", service)
    if match is None or match.group(1) != symbols[name]:
        failures.append(f"actual product constant mismatch: {name}")
try:
    new_sale = ids("kNewSaleProductIds")
    legacy = ids("kLegacyRestoreProductIds")
except ValueError as error:
    failures.append(str(error))
else:
    if new_sale != {"lifeos.premium.monthly"}:
        failures.append("new-sale set is not exact Premium monthly")
    if legacy != {
        "lifeos.premium.yearly",
        "com.mustafakaankocak.lifeos.plus.monthly",
        "com.mustafakaankocak.lifeos.plus.yearly",
        "com.mustafakaankocak.lifeos.pro.lifetime",
        "com.mustafakaankocak.lifeos.pro.monthly",
        "com.mustafakaankocak.lifeos.pro.yearly",
    }:
        failures.append("legacy restore/migration set changed")
    if new_sale & legacy:
        failures.append("new-sale and legacy sets overlap")

for marker in ("_storeQuery(kNewSaleProductIds)",
               "if (!isNewSaleProductId(product.id))",
               "Legacy product cannot be converted for new sale."):
    if marker not in service:
        failures.append("missing fail-closed service boundary")
if not re.search(r"_planHeader\(\s*context,\s*'Premium'", paywall):
    failures.append("Premium paywall header missing")
if re.search(r"_planHeader\(\s*context,\s*'(?:Plus|Pro)'", paywall):
    failures.append("legacy plan header remains on paywall")
for statement in (
    "New sales use one Premium subscription with one monthly store product.",
    "Yearly and legacy Plus/Pro products are restore/migration-only and are not offered for new sale.",
):
    if statement not in review:
        failures.append("review-notes Premium/legacy statement drifted")

if failures:
    for failure in sorted(set(failures)):
        print(f"FAIL: {failure}")
    raise SystemExit(1)
print("PASS: Premium-only new-sale and legacy restore/migration contract")
PY
then
  ok "Premium-only new-sale IAP truth"
else
  bad "Premium-only new-sale IAP truth drift"
fi

echo
for secret_name in HUGGINGFACE_TOKEN COINGECKO_API_KEY FINNHUB_API_KEY; do
  if rg -n --glob '!docs/**' --glob '!test/**' "$secret_name" scripts lib ios android; then
    bad "provider credential compile channel remains: $secret_name"
  fi
done

if [ $FAIL -ne 0 ]; then
  echo "❌ Store metadata contract FAILED"
  exit 1
fi
if [ "$LOCAL_FILES_ONLY" -eq 1 ]; then
  echo "✅ Store metadata local-file contract clean (live gate not evaluated)"
else
  echo "✅ Store metadata contract clean"
fi
