#!/usr/bin/env python3
"""L2-199: feature switches, build settings and hidden routes against tool/policy/build_settings.json.

  build_settings.py source                      the list and the code agree in both directions (CI, local gate)
  build_settings.py build --mode M --platform P  settings of a running build (Gradle calls it; values from the environment)
  build_settings.py xcode                        the same for the Xcode phase "Run Script"
  build_settings.py write --channel C --out F    settings file for `flutter build ... --dart-define-from-file=F`
                                                 (C: closed_test or store; addresses and keys from the environment)

Exit: 0 fine, 1 stopped, 64 wrong call. No message repeats a value. Standard library only, Python 3.9 or newer.
"""
import argparse
import base64
import binascii
import functools
import json
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
LIST = 'tool/policy/build_settings.json'
CHANNELS = ('debug', 'smoke', 'closed_test', 'store')
RELEASE_CHANNELS = ('smoke', 'closed_test', 'store')
RULES = {'any', 'off', 'on', 'off-or-missing', 'set', 'empty', 'empty-or-missing'}
NAME = re.compile(r'[A-Za-z_][A-Za-z0-9_.]*\Z')  # with a dot: names of Flutter itself, allowed one by one in the list
PLAIN_NAME = re.compile(r'(?=.{1,48}\Z)[A-Z][A-Z0-9]*(_[A-Z0-9]+)*\Z')


def shown(name):
    """A name for a message. A key pasted without its name ends in `=` and looks like NAME=: not repeated."""
    return name if PLAIN_NAME.match(name) else 'a setting whose name is not shown'


def load(root):
    return json.loads((root / LIST).read_text(encoding='utf-8'))


# ── values ──────────────────────────────────────────────────────────────────
def _supabase_url(value):
    m = re.match(r'https://([a-z0-9-]+(?:\.[a-z0-9-]+)+)/?\Z', value)
    if not m or 'your-' in value:
        return False
    host = m.group(1)
    return not host.endswith('.supabase.co') or bool(re.match(r'[a-z0-9]{20}\.supabase\.co\Z', host))


def _supabase_publishable_key(value):
    return bool(re.match(r'sb_publishable_[A-Za-z0-9_-]{10,}\Z', value))


def _supabase_public_key(value):
    """The new kind, or the older one: a token with the role anon."""
    if _supabase_publishable_key(value):
        return True
    parts = value.split('.')
    if len(parts) != 3 or not all(re.match(r'[A-Za-z0-9_-]+\Z', p) for p in parts):
        return False
    try:
        body = json.loads(base64.urlsafe_b64decode(parts[1] + '=' * (-len(parts[1]) % 4)))
    except (binascii.Error, ValueError):
        return False
    return isinstance(body, dict) and body.get('role') == 'anon'


def _secret_key(value):
    """A key of the account service that opens everything, under whatever name it is passed."""
    if 'sb_secret_' in value:
        return True
    parts = value.strip().split('.')
    if len(parts) != 3:
        return False
    try:
        body = json.loads(base64.urlsafe_b64decode(parts[1] + '=' * (-len(parts[1]) % 4)))
    except (binascii.Error, ValueError):
        return False
    return isinstance(body, dict) and body.get('role') == 'service_role'


FORMS = {
    'supabase_url': _supabase_url,
    'supabase_public_key': _supabase_public_key,
    'supabase_publishable_key': _supabase_publishable_key,
    'sentry_dsn': lambda v: bool(re.match(r'https://[0-9a-f]{16,}@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+/[0-9]+\Z', v)),
}


def check_value(name, entry, channel, value):
    """Reason for a stop, or None. `value` is None when the setting is missing."""
    rule = entry[channel]
    form = (channel == 'store' and entry.get('store_form')) or entry.get('form')
    kind, _, wanted = rule.partition(':')
    if value is None:
        return None if kind in ('any', 'off-or-missing', 'empty-or-missing', 'is-or-missing') else f'{name}: missing'
    if entry['type'] == 'switch':
        if value not in ('true', 'false'):
            return f'{name}: must be exactly true or false'
        if kind in ('off', 'off-or-missing') and value != 'false':
            return f'{name}: must be off'
        if kind == 'on' and value != 'true':
            return f'{name}: must be on'
        return None
    if kind in ('empty', 'empty-or-missing'):
        return f'{name}: must be empty' if value else None
    if kind in ('is', 'is-or-missing'):
        return None if value == wanted else f'{name}: must be {wanted}'
    if kind == 'set' and not value.strip():
        return f'{name}: empty'
    # A secret key must not reach a debug package either.
    if value and form and not FORMS[form](value):
        if kind == 'set' or form == 'supabase_public_key':
            return f'{name}: not in the expected form ({form})'
    return None


def check_values(policy, channel, values):
    return [e for e in (check_value(n, d, channel, values.get(n)) for n, d in policy['defines'].items()) if e]


# ── a running build ─────────────────────────────────────────────────────────
def parse_defines(encoded, errors):
    """Flutter hands settings on as base64(NAME=value), separated by commas."""
    pairs = []
    for part in filter(None, encoded.split(',')):
        try:
            text = base64.b64decode(part, validate=True).decode('utf-8')
        except (binascii.Error, ValueError):
            errors.append('a setting is not readable (not base64)')
            continue
        name, sep, value = text.partition('=')
        if not sep or not NAME.match(name):
            errors.append('a setting has no proper NAME=value form')  # may be a pasted key: not shown
            continue
        pairs.append((name, value))
    return pairs


def check_build(policy, mode, encoded, front_end='', target='', unsigned=None, root=ROOT, archive=False):
    """`unsigned`: True, False, or None when the platform cannot tell."""
    errors = []
    if mode not in ('debug', 'profile', 'release'):
        return None, [f'unknown build mode {mode!r}']
    pairs = parse_defines(encoded, errors)
    values = {}
    for name, value in pairs:
        if name in values and values[name] != value:
            errors.append(f'{shown(name)}: passed twice with different values')
        if _secret_key(value):
            errors.append(f'{shown(name)}: holds a secret key')
        values[name] = value
    marker = policy['channel_marker']
    if mode != 'release':
        channel = 'debug'
        if archive:
            errors.append('an archive must be a Release build')
    else:
        rules = {policy['defines'][marker][c].partition(':')[2]: c for c in RELEASE_CHANNELS}
        channel = rules.get(values.get(marker))
        if channel is None:
            state = 'missing' if marker not in values else 'unknown value'
            errors.append(f'{marker}: {state}; a release build names its channel ({", ".join(rules)})')
    known = set(policy['defines']) | set(policy['added_by_flutter'])
    if channel == 'debug':
        known |= set(policy['added_by_flutter_debug_only'])
    for n in sorted(set(values) - known):
        if n in policy['added_by_flutter_debug_only']:
            errors.append(f'{n}: only for debug and profile builds')
        else:
            errors.append(f'{shown(n if values[n].strip("=") else "")}: not in {LIST}')
    if channel:
        errors += check_values(policy, channel, values)
    if re.search(r'(^|[\s,=\'"])(-D|--define)', front_end):
        errors.append('settings may not be passed through the front end options')
    if channel == 'smoke' and unsigned is False:
        errors.append('a smoke build must be unsigned')
    if channel == 'smoke' and archive:
        errors.append('a smoke build is not archived')
    if mode == 'release' and target:
        path = pathlib.Path(target)
        path = path if path.is_absolute() else root / path
        if path.resolve() != (root / policy['entry_point']).resolve():
            errors.append(f'entry point must be {policy["entry_point"]}')
    return channel, errors


def report(where, errors):
    for e in errors:
        # Xcode shows lines that start with "error:".
        print(f'error: build settings ({where}): {e}', file=sys.stderr)
    if errors:
        print(f'error: build settings: stopped before compiling. The list is {LIST}; README "Build" has the commands.',
              file=sys.stderr)
    return 1 if errors else 0


def cmd_build(args, env):
    policy = load(ROOT)
    flag = env.get('LIFEOS_UNSIGNED_PREPARATION', '')
    channel, errors = check_build(policy, args.mode, env.get('LIFEOS_DART_DEFINES', ''),
                                  env.get('LIFEOS_FRONT_END_OPTIONS', ''), env.get('LIFEOS_TARGET', ''),
                                  unsigned=flag == '1')
    if flag not in ('', '0', '1'):
        errors.append('LIFEOS_UNSIGNED_PREPARATION: must be 0 or 1')
    return report(f'{args.platform}, {args.mode}, {channel or "no channel"}', errors)


def cmd_xcode(_args, env):
    configuration = env.get('CONFIGURATION', '')
    # The same reading as Flutter's own script: the mode name may be part of the configuration name.
    found = [m for m in ('debug', 'profile', 'release') if m in configuration.lower()]
    wanted = env.get('FLUTTER_BUILD_MODE', '').lower()
    mode = wanted or (found[0] if len(found) == 1 else '')
    if wanted and found != [wanted]:
        return report('ios', ['FLUTTER_BUILD_MODE and CONFIGURATION differ'])
    channel, errors = check_build(load(ROOT), mode, env.get('DART_DEFINES', ''),
                                  env.get('EXTRA_FRONT_END_OPTIONS', ''), env.get('FLUTTER_TARGET', ''),
                                  unsigned=env.get('CODE_SIGNING_ALLOWED') == 'NO',
                                  archive=env.get('ACTION') == 'install')
    if channel == 'debug' and any(e.startswith('BUILD_ENV:') for e in errors):
        errors.append(f'the settings of a release build are left over; run `flutter build ios --config-only --no-codesign --{mode}`')
    return report(f'ios, {mode or "no mode"}, {channel or "no channel"}', errors)


def cmd_write(args, env):
    policy = load(ROOT)
    values = {}
    for name, entry in policy['defines'].items():
        kind, _, wanted = entry[args.channel].partition(':')
        if entry['type'] == 'switch':
            values[name] = 'true' if kind == 'on' else 'false'
        elif kind == 'is':
            values[name] = wanted
        elif kind == 'empty':
            values[name] = ''
        elif env.get(name):
            values[name] = env[name]
    errors = check_values(policy, args.channel, values)
    if errors:
        return report(f'write, {args.channel}', errors)
    out = pathlib.Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.exists() or out.is_symlink():
        out.unlink()
    with os.fdopen(os.open(out, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w', encoding='utf-8') as f:
        json.dump(values, f, indent=1)
    print(f'build settings: {len(values)} settings for {args.channel}')
    return 0


# ── the code ────────────────────────────────────────────────────────────────
DART_TOKEN = re.compile(
    r"r?'''.*?'''|r?\"\"\".*?\"\"\"|r'[^'\n]*'|r\"[^\"\n]*\"|'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\""
    r"|//[^\n]*|/\*.*?\*/", re.S)


@functools.lru_cache(maxsize=None)
def strip_dart(text):
    """Code without comments; line breaks and strings stay."""
    return DART_TOKEN.sub(
        lambda m: re.sub(r'[^\n]', ' ', m.group(0)) if m.group(0)[:2] in ('//', '/*') else m.group(0), text)


def count(word, texts):
    """How often `word` stands as a whole word in `texts`."""
    pattern = re.compile(r'(?<![\w$])%s\b' % re.escape(word))
    return sum(len(pattern.findall(t)) for t in texts if word in t)


def strip_hash(text):
    return '\n'.join('' if l.lstrip().startswith('#') else l for l in text.splitlines())


def check_list(policy):
    errors = []
    for name, d in policy['defines'].items():
        if d.get('type') not in ('switch', 'text'):
            errors.append(f'list: {name} has no type')
        if not isinstance(d.get('routes'), list) or not d.get('why'):
            errors.append(f'list: {name} needs "routes" (may be empty) and "why"')
        if any(d.get(key) and d[key] not in FORMS for key in ('form', 'store_form')):
            errors.append(f'list: {name} has an unknown form')
        for c in CHANNELS:
            rule = d.get(c, '')
            kind, sep, wanted = rule.partition(':')
            if not (rule in RULES or (kind in ('is', 'is-or-missing') and sep and wanted)):
                errors.append(f'list: {name} has no known rule for {c}')
            elif c in ('closed_test', 'store') and kind not in ('off', 'on', 'set', 'empty', 'is'):
                errors.append(f'list: {name} needs one definite value for {c}')
            elif (d.get('type') == 'switch') != (kind in ('on', 'off', 'off-or-missing')) and kind != 'any':
                errors.append(f'list: {name} has a rule for {c} that does not fit its type')
    return errors


HELD_BY = ('outside condition', 'on sale', 'not finished', 'given up', 'test only')


def check_store_off(policy):
    """L2-231: a feature is on in the store build, or its reason, condition and moment are written down."""
    state = {n: d.get('store') == 'on' for n, d in policy['defines'].items() if d.get('type') == 'switch'}
    state.update({n: c['value'] for n, c in policy['constants'].items()})
    state.update({n: d['value'] for n, d in policy['stored'].items()})
    held = policy.get('store_off', {}).get('switches', {})
    errors = [f'list: {n} is off in the store build without a reason in "store_off"'
              for n, on in state.items() if not on and n not in held]
    for name, h in held.items():
        if name not in state:
            errors.append(f'list: {name} has a reason to stay off, but is no switch')
        elif state[name]:
            errors.append(f'list: {name} is on, but has a reason to stay off')
        if h.get('held_by') not in HELD_BY:
            errors.append(f'list: {name}: "held_by" is none of {", ".join(HELD_BY)}')
        errors += [f'list: {name}: "{f}" is empty' for f in ('reason', 'until', 'moment') if not str(h.get(f, '')).strip()]
    return errors


def check_source(policy, root):
    errors = check_list(policy)
    if errors:
        return errors
    errors += check_store_off(policy)
    dart = {p.relative_to(root).as_posix(): strip_dart(p.read_text(encoding='utf-8'))
            for p in sorted((root / 'lib').rglob('*.dart'))
            if 'l10n' not in p.relative_to(root).parts}  # generated texts, large
    defines = policy['defines']

    # 1. compile-time settings, both directions
    read = {}
    for path, text in dart.items():
        for m in re.finditer(r'\b(fromEnvironment|hasEnvironment)\b', text):
            call = re.match(r'(fromEnvironment|hasEnvironment)\s*\(\s*([\'"])([A-Za-z0-9_]+)\2\s*(,[^;]*?)?\)',
                            text[m.start():], re.S)
            line = text.count('\n', 0, m.start()) + 1
            if not call or call.group(1) == 'hasEnvironment':
                errors.append(f'{path}:{line}: read a setting as fromEnvironment with a plain name')
                continue
            name = call.group(3)
            if name not in defines:
                errors.append(f'{path}:{line}: {name} is read but not in the list')
                continue
            if name in read:
                errors.append(f'{path}:{line}: {name} is read in two places')
            read[name] = (path, m.start())
            # The switch is the setting itself: `!`, `|| x` or `? :` around it would turn a checked value into another.
            if defines[name]['type'] == 'switch' and not (
                    re.search(r'\bconst\s+(?:bool\s+)?\w+\s*=\s*(?:const\s+)?bool\s*\.\s*$', text[:m.start()])
                    and re.match(r'\s*;', text[m.start() + call.end():])):
                errors.append(f'{path}:{line}: {name} must be held as it is, "const NAME = bool.fromEnvironment(...);"')
            kind = re.search(r'(\w+)\s*\.\s*$', text[:m.start()])
            if (kind and kind.group(1)) != ('bool' if defines[name]['type'] == 'switch' else 'String'):
                errors.append(f'{path}:{line}: {name} is read with another type than in the list')
            if defines[name]['type'] == 'switch' and re.search(r'defaultValue\s*:(?!\s*false\b)', call.group(4) or ''):
                errors.append(f'{path}:{line}: {name} must be off when it is missing')
    for name, d in defines.items():
        if name not in read:
            errors.append(f'{name} is in the list, but no code reads it')
            continue
        path, at = read[name]
        if path != d['file']:
            errors.append(f'{name} is read in {path}, the list says {d["file"]}')
        last = d['read_as'].split('.')[-1]
        declared = [m for m in re.finditer(r'\b%s\b\s*=' % re.escape(last), dart[path][:at])
                    if ';' not in dart[path][m.end():at]]
        if not declared:
            errors.append(f'{name}: {d["read_as"]} does not hold it in {path}')
            continue
        # A plain name also matches its own declaration, `Class.name` does not.
        if count(d['read_as'], dart.values()) <= (0 if '.' in d['read_as'] else 1):
            errors.append(f'{name}: nobody uses {d["read_as"]}')

    # 2. fixed switches: every literal true/false constant is named, with its value
    fixed = {n: (c['value'], c['file']) for n, c in policy['constants'].items()}
    facts = policy['facts']['names']
    seen = {}
    for path, text in dart.items():
        for m in re.finditer(r'^(?:  static const|const)\s+(?:bool\s+)?(\w+)\s*=\s*(true|false)\s*;', text, re.M):
            name, value = m.group(1), m.group(2) == 'true'
            if name in seen:
                errors.append(f'{path}: {name} exists twice')
            seen[name] = path
            if name in fixed:
                if value != fixed[name][0] or path != fixed[name][1]:
                    errors.append(f'{path}: {name} differs from the list')
                if count(name, dart.values()) < 2:
                    errors.append(f'{name}: nobody uses it')
            elif name in facts:
                if value != facts[name]:
                    errors.append(f'{path}: {name} differs from the list')
            else:
                errors.append(f'{path}: {name} is a fixed switch, but not in the list')
    errors += [f'{n} is in the list, but not in the code' for n in sorted((set(fixed) | set(facts)) - set(seen))]
    for name, d in policy['derived'].items():
        text = dart.get(d['file'], '')
        if not re.search(r'\bconst bool %s\s*=\s*%s\s*;' % (re.escape(name), re.escape(d['is'])), text):
            errors.append(f'{d["file"]}: {name} is not {d["is"]}')
        if count(name, dart.values()) < 2:
            errors.append(f'{name}: nobody uses it')
    # A const built from another switch would be a new name for it.
    names = [d['read_as'] for d in defines.values() if d['type'] == 'switch']
    names += ['kReleaseMode', 'kDebugMode', 'kProfileMode']
    alias = re.compile(r'^(?:  static const|const)\s+(?:bool\s+)?(\w+)\s*=\s*[^;]*\b(?:%s)\b[^;]*;'
                       % '|'.join(map(re.escape, names)), re.M)
    held = {d['read_as'].split('.')[-1] for d in defines.values()}
    for path, text in dart.items():
        if not any(n in text for n in names):
            continue
        for m in alias.finditer(re.sub(r"'[^'\n]*'", "''", text)):
            if m.group(1) not in policy['derived'] and m.group(1) not in held:
                errors.append(f'{path}: {m.group(1)} is built from a switch, but not in the list')
    for call, d in policy['stored'].items():
        last = call.split('.')[-1]
        if not re.search(r'\b%s\s*\(' % last, dart.get(d['file'], '')):
            errors.append(f'{call} is in the list, but not in the code')
        # `Class.method`: the class name marks the call. A bare name is unique in the code.
        users = [p for p, t in dart.items()
                 if count(call, [t]) > (0 if '.' in call or p != d['file'] else 1)]
        # `only_in`: the one file that may call it, once. Every other use stays refused.
        allowed = d.get('only_in')
        if allowed and count(call, [dart.get(allowed, '')]) != 1:
            errors.append(f'{allowed}: must use {call} exactly once')
        errors += [f'{p}: uses {call}, which must stay unused' + (f' outside {allowed}' if allowed else '')
                   for p in users if p != allowed]

    # 3. routes
    hidden = {r for d in list(defines.values()) + list(policy['derived'].values()) for r in d['routes']}
    hidden |= {r for c in policy['constants'].values() for r in c.get('routes', [])}
    route_files = [p for p in dart if p.startswith('lib/app/routes/') or p == 'lib/app/router.dart']
    built, named = set(), {}
    for p in route_files:
        for chunk in re.split(r'\bGoRoute\s*\(', dart[p])[1:]:
            first = re.search(r'\bpath:', chunk)
            m = first and re.match(r"path:\s*(?:'([^'$]+)'|\"([^\"$]+)\"|(\w+))\s*,", chunk[first.start():])
            route = m and (m.group(1) or m.group(2))
            if m and m.group(3):
                held = [v for t in dart.values() if m.group(3) in t for v in re.findall(
                    r"\bconst\s+(?:String\s+)?%s\s*=\s*'([^'$]+)'\s*;" % re.escape(m.group(3)), t)]
                route = held[0] if len(held) == 1 else None
                named[route] = m.group(3)
            if not route:
                errors.append(f'{p}: a route whose path is no plain text and no constant with plain text')
            elif re.search(r'\b(page)?[bB]uilder\s*:', chunk):
                built.add(route)
    errors += [f'route {r} is in the list, but not in the code' for r in sorted(hidden - built)]
    # Every address in the code, without the routes themselves and the table of the dock, which opens nothing.
    links = '\n'.join(x for p, t in dart.items() if p != 'lib/app/shell/dock_sections.dart'
                      for x in re.findall(r"['\"]/[^'\"\n]*['\"]", re.sub(r"\bpath:\s*(?:'[^'\n]*'|\"[^\"\n]*\")", '', t)))
    for r in sorted(built - hidden):
        stem = re.escape(r.split('/:')[0])
        if r in named:  # used outside the routes, apart from its declaration
            declaration = r'\bconst\s+(?:String\s+)?%s\s*=' % re.escape(named[r])
            linked = count(named[r], [re.sub(declaration, '', t) for p, t in dart.items() if p not in route_files]) > 0
        else:
            linked = re.search(r"['\"]%s['\"?/$]" % stem, links)
        if not linked:
            errors.append(f'route {r}: no screen links to it and it is not in the list')

    # 4. what scripts and workflows pass
    scripts = [p for d in ('scripts', 'ci_scripts', 'tool', '.github/workflows') if (root / d).is_dir()
               for p in sorted((root / d).rglob('*')) if p.suffix in ('.sh', '.yml', '.yaml')
               and 'tests' not in p.relative_to(root).parts]
    for p in scripts:
        rel, text = p.relative_to(root).as_posix(), strip_hash(p.read_text(encoding='utf-8'))
        for name in re.findall(r'(?:--dart-define[= ]|(?<!\S)-D ?)["\']?([A-Za-z0-9_]+)=', text):
            if name not in defines:
                errors.append(f'{rel}: passes {name}, which is not in the list')
        joined = re.sub(r'\\\n', ' ', text)
        for line in joined.splitlines():
            if re.search(r'\bbuild (apk|appbundle|aar|ios|ipa|macos)\b', line) \
                    and not re.search(r'--(debug|profile)\b', line) \
                    and not re.search(r'--dart-define=["\']?%s=|--dart-define-from-file=' % policy['channel_marker'], line):
                errors.append(f'{rel}: a release build without {policy["channel_marker"]}')

    # 5. environment names of the build scripts, both directions
    used = set()
    for d in ('scripts', 'ci_scripts'):
        for p in sorted((root / d).glob('*.sh')):
            text = strip_hash(p.read_text(encoding='utf-8'))
            own = set(re.findall(r'(?:^|[\s;(])([A-Z][A-Z0-9_]*)=', text, re.M))
            asked = set(re.findall(r'\$\{([A-Z][A-Z0-9_]*):?[-?]', text))
            used |= asked | set(re.findall(r'\$\{?([A-Z][A-Z0-9_]*)', text)) - own
            if re.search(r'\bLIFEOS_UNSIGNED_PREPARATION=', text):
                used.add('LIFEOS_UNSIGNED_PREPARATION')
    gradle = root / 'android/app/build.gradle.kts'
    gradle_text = strip_dart(gradle.read_text(encoding='utf-8'))
    used |= set(re.findall(r'(?:environmentVariable|getenv)\("(\w+)"\)', gradle_text))
    used -= {'HOME', 'PATH', 'PWD', 'BASH_SOURCE', 'LANG', 'LC_ALL'}
    listed = set(policy['environment'])
    errors += [f'{n}: a build script reads it, but it is not in the list' for n in sorted(used - listed)]
    errors += [f'{n} is in the list, but no build script reads it' for n in sorted(listed - used)]

    # 6. both platforms really ask before they compile
    hook = re.search(r'^gradle\.taskGraph\.whenReady\s*\{.*?^\}', gradle_text, re.S | re.M)
    needed = (r'"tool/build_settings\.py",\s*"build"', r'findProperty\("dart-defines"\)',
              r'findProperty\("extra-front-end-options"\)', r'findProperty\("target"\)',
              r'waitFor\(\) != 0\) throw GradleException')
    if not hook or not all(re.search(n, hook.group(0)) for n in needed) \
            or 'Regex("(?:compileFlutterBuild|pre)(Debug|Profile|Release)(?:Build)?")' not in gradle_text:
        errors.append('android/app/build.gradle.kts does not call this check')
    if re.search(r'\bflutter\s*\{[^}]*\btarget\b|\bflutter\s*\.\s*target\b', gradle_text):
        errors.append('android/app/build.gradle.kts names an entry point of its own')
    project = (root / 'ios/Runner.xcodeproj/project.pbxproj').read_text(encoding='utf-8')
    phases = [l for l in project.splitlines() if 'shellScript' in l and 'xcode_backend.sh\\" build' in l]
    if len(phases) != 1 or not re.search(
            r'shellScript = "[^"]*python3 -I \\"\$SRCROOT/\.\./tool/build_settings\.py\\" xcode \|\| exit 1\\n', phases[0]):
        errors.append('ios: the phase "Run Script" does not call this check')
    return errors


def cmd_source(args, _env):
    root = pathlib.Path(args.root).resolve() if args.root else ROOT
    errors = check_source(load(root), root)
    for e in errors:
        print(f'build settings: {e}', file=sys.stderr)
    if not errors:
        print('build settings: list and code agree')
    return 1 if errors else 0


def main(argv=None, env=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest='command', required=True)
    p = sub.add_parser('source')
    p.add_argument('--root')
    p.set_defaults(run=cmd_source)
    p = sub.add_parser('build')
    p.add_argument('--mode', required=True)
    p.add_argument('--platform', required=True)
    p.set_defaults(run=cmd_build)
    sub.add_parser('xcode').set_defaults(run=cmd_xcode)
    p = sub.add_parser('write')
    p.add_argument('--channel', required=True, choices=('closed_test', 'store'))
    p.add_argument('--out', required=True)
    p.set_defaults(run=cmd_write)
    try:
        args = parser.parse_args(argv)
    except SystemExit as e:
        return 0 if e.code == 0 else 64
    return args.run(args, os.environ if env is None else env)


if __name__ == '__main__':
    sys.exit(main())
