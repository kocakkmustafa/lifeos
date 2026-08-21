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
# founder-run package (MANUAL-LIFEOS-BRAND-01), and the store-side facts this
# script compares against are pinned in tool/store_claims.json, which a human
# updates when the listing changes.
set -euo pipefail

LOCAL_FILES_ONLY=0
case "${1:-}" in
  "") ;;
  --local-files-only) LOCAL_FILES_ONLY=1 ;;
  *)
    echo "Usage: $0 [--local-files-only]" >&2
    exit 2
    ;;
esac

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$HERE"
CLAIMS="tool/store_claims.json"
FAIL=0
note() { echo "   $*"; }
bad()  { echo "❌ $*"; FAIL=1; }
ok()   { echo "✅ $*"; }

echo "🏪 Store metadata contract"

# ── 1. The listing's facts have to exist before anything can be checked ──────
if [ ! -f "$CLAIMS" ]; then
  bad "$CLAIMS is missing. It pins what the live listing says; without it this
      script would silently check nothing."
  exit 1
fi

VERSION_PUBSPEC="$(grep -E '^version:' pubspec.yaml | sed -E 's/version:[[:space:]]*([^+]+).*/\1/' | tr -d '[:space:]')"
VERSION_CLAIMED="$(python3 -c "import json;print(json.load(open('$CLAIMS'))['version'])")"
if [ "$VERSION_PUBSPEC" != "$VERSION_CLAIMED" ]; then
  bad "pubspec version $VERSION_PUBSPEC != store listing version $VERSION_CLAIMED.
      Either the build was bumped without the listing, or $CLAIMS is stale —
      both mean the metadata below is describing a different binary."
else
  ok "version $VERSION_PUBSPEC matches the pinned listing"
fi

# ── 2. Bundle identifiers ───────────────────────────────────────────────────
BUNDLE_CLAIMED="$(python3 -c "import json;print(json.load(open('$CLAIMS'))['bundleId'])")"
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

# ── 3. Version numbers must come FROM the build, not be retyped ─────────────
# A hardcoded MARKETING_VERSION is how a listing and a binary drift apart while
# every check that reads only one of them stays green.
for key in MARKETING_VERSION CURRENT_PROJECT_VERSION; do
  if ! grep -q "$key = \"\$(FLUTTER_BUILD_" ios/Runner.xcodeproj/project.pbxproj; then
    bad "iOS $key is not driven by the Flutter build variable — it can drift
        from pubspec silently."
  fi
done
ok "iOS version fields are driven by the Flutter build"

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
  done < <(python3 -c "import json;[print(u) for u in json.load(open('$CLAIMS'))['urls']]")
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
python3 - "$CLAIMS" <<'PY' || FAIL=1
import glob, io, json, os, plistlib, re, sys
claims = json.load(open(sys.argv[1]))
threshold = claims['localeCompleteThreshold']
complete_claimed = set(claims['completeLocales'])
base = json.load(io.open('lib/l10n/app_en.arb', encoding='utf-8'))
bkeys = {k for k in base if not k.startswith('@')}
shipped, failures = {}, []
for f in sorted(glob.glob('lib/l10n/app_*.arb')):
    loc = os.path.basename(f)[4:-4]
    d = json.load(io.open(f, encoding='utf-8'))
    k = {x for x in d if not x.startswith('@')}
    shipped[loc] = 100 * len(k & bkeys) // max(1, len(bkeys))
for loc in sorted(complete_claimed):
    if loc not in shipped:
        failures.append(f'{loc} is claimed complete but ships no ARB file')
    elif shipped[loc] < threshold:
        failures.append(
            f'{loc} is claimed complete but is {shipped[loc]}% translated')
for loc, pct in sorted(shipped.items()):
    if pct >= threshold and loc not in complete_claimed:
        failures.append(
            f'{loc} is {pct}% translated but the listing does not claim it — '
            'a finished language nobody is told about')
partial = {l: p for l, p in shipped.items() if p < threshold}
if partial and not claims.get('partialLocalesDisclosed'):
    failures.append(
        'these locales ship partially translated and the listing does not say '
        'so: ' + ', '.join(f'{l} {p}%' for l, p in sorted(partial.items())) +
        '. The app advertises them to the OS, so users see a mixture of their '
        'language and English.')

with open('ios/Runner/Info.plist', 'rb') as f:
    bundle_locales = set(plistlib.load(f).get('CFBundleLocalizations', []))

generated = io.open(
    'lib/l10n/app_localizations.dart', encoding='utf-8').read()
supported_match = re.search(
    r'static const List<Locale> supportedLocales\s*=\s*<Locale>\[(.*?)\];',
    generated,
    re.S,
)
if not supported_match:
    failures.append(
        'could not parse AppLocalizations.supportedLocales from generated Dart')
    runtime_locales = set()
else:
    runtime_locales = set(re.findall(
        r"Locale\('([^']+)'\)", supported_match.group(1)))

local_contracts = {
    'ARB files': set(shipped),
    'AppLocalizations.supportedLocales': runtime_locales,
    'Info.plist CFBundleLocalizations': bundle_locales,
}
for label, locales in local_contracts.items():
    if locales != complete_claimed:
        failures.append(
            f'{label}={sorted(locales)} != '
            f'completeLocales={sorted(complete_claimed)}')

store_localizations = set(claims.get('storeLocalizations', []))
missing_from_store = complete_claimed - store_localizations
unexpected_in_store = store_localizations - complete_claimed
if missing_from_store:
    failures.append(
        'missing from frozen ASC storeLocalizations: ' +
        str(sorted(missing_from_store)))
if unexpected_in_store:
    failures.append(
        'frozen ASC storeLocalizations absent from completeLocales: ' +
        str(sorted(unexpected_in_store)))

print('   locale completeness: ' +
      ', '.join(f'{l} {p}%' for l, p in sorted(shipped.items())))
print('   local locale contract: ' + '; '.join(
    f'{label}={sorted(locales)}'
    for label, locales in local_contracts.items()))
print('   pinned ASC localization records (read-only external fact): ' +
      str(sorted(store_localizations)))
for f in failures:
    print(f'❌ {f}')
sys.exit(1 if failures else 0)
PY
[ $FAIL -eq 0 ] && ok "shipped locales match the listing"

echo
if [ $FAIL -ne 0 ]; then
  echo "❌ Store metadata contract FAILED"
  exit 1
fi
if [ "$LOCAL_FILES_ONLY" -eq 1 ]; then
  echo "✅ Store metadata local-file contract clean (live gate not evaluated)"
else
  echo "✅ Store metadata contract clean"
fi
