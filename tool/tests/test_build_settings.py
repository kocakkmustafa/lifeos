#!/usr/bin/env python3
"""L2-199: every stop of tool/build_settings.py, each proved with a deliberate break in a copy of the tree.

Usage: python3 -I tool/tests/test_build_settings.py   (standard library, bash and sh; no Flutter, no network)
"""
import base64
import contextlib
import importlib.util
import io
import json
import os
import pathlib
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('build_settings', ROOT / 'tool/build_settings.py')
bs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bs)
POLICY = bs.load(ROOT)


def jwt(role):
    """Made at run time, so that no key-like text stands in the file."""
    part = lambda d: base64.urlsafe_b64encode(json.dumps(d).encode()).decode().rstrip('=')
    return '.'.join([part({'alg': 'HS256'}), part({'role': role}), 'c2ln'])


SERVICES = {
    'SUPABASE_URL': 'https://%s.supabase.co' % ('abcde' * 4),
    'SUPABASE_ANON_KEY': 'sb_' + 'publishable_' + 'a' * 20,
    'SENTRY_DSN': 'https://%s@o1.ingest.example.io/42' % ('0a' * 16),
}
FLUTTER = {n: 'x' for n in POLICY['added_by_flutter']}


def good(channel):
    if channel == 'debug':
        return dict(FLUTTER)
    if channel == 'smoke':
        return dict(FLUTTER, BUILD_ENV='smoke')
    off = {n: 'true' if d[channel] == 'on' else 'false' for n, d in POLICY['defines'].items() if d['type'] == 'switch'}
    marker = {'closed_test': 'closed_test', 'store': 'production'}[channel]
    return dict(FLUTTER, BUILD_ENV=marker, TURNSTILE_SITE_KEY='', **off, **SERVICES)


def encode(values):
    pairs = values.items() if isinstance(values, dict) else values
    return ','.join(base64.b64encode(f'{k}={v}'.encode()).decode() for k, v in pairs)


def run_build(values, mode='release', **kw):
    return bs.check_build(POLICY, mode, values if isinstance(values, str) else encode(values), **kw)[1]


class Build(unittest.TestCase):
    def stops(self, errors, text):
        self.assertTrue(any(text in e for e in errors), f'{text!r} not in {errors}')

    def test_expected_settings_pass(self):
        for channel in bs.CHANNELS:
            for mode in ('debug', 'profile') if channel == 'debug' else ('release',):
                got, errors = bs.check_build(POLICY, mode, encode(good(channel)), unsigned=channel == 'smoke')
                self.assertEqual((got, errors), (channel, []))

    def test_debug_may_open_every_switch(self):
        on = {n: 'true' for n, d in POLICY['defines'].items() if d['type'] == 'switch'}
        self.assertEqual(run_build(on, 'debug'), [])

    def test_release_without_or_with_unknown_channel(self):
        self.stops(run_build(''), 'BUILD_ENV: missing')
        for wrong in ('development', 'store', '', 'Production'):
            self.stops(run_build(dict(good('store'), BUILD_ENV=wrong)), 'BUILD_ENV: unknown value')
        self.stops(run_build({'BUILD_ENV': 'production'}, 'debug'), 'BUILD_ENV: must be development')

    def test_each_listed_setting_missing(self):
        for channel in ('closed_test', 'store'):
            for name in POLICY['defines']:
                values = good(channel)
                del values[name]
                self.stops(run_build(values), f'{name}: missing')

    def test_each_switch_wrong(self):
        for channel in ('smoke', 'closed_test', 'store'):
            for name, d in POLICY['defines'].items():
                if d['type'] == 'switch':
                    wrong, word = ('false', 'on') if d[channel] == 'on' else ('true', 'off')
                    self.stops(run_build(dict(good(channel), **{name: wrong})), f'{name}: must be {word}')
                    for odd in ('TRUE', '1', '', 'yes', ' true'):
                        self.stops(run_build(dict(good(channel), **{name: odd})), f'{name}: must be exactly')

    def test_unknown_setting_stops_in_every_channel(self):
        for channel in bs.CHANNELS:
            mode = 'debug' if channel == 'debug' else 'release'
            self.stops(run_build(dict(good(channel), ENABLE_NEW_THING='false'), mode), 'ENABLE_NEW_THING: not in')
        # An editor adds this one by itself to a debug run.
        self.assertIn('flutter.inspector.structuredErrors', POLICY['added_by_flutter_debug_only'])
        for name in POLICY['added_by_flutter_debug_only']:
            for value in ('true', 'false'):
                for mode in ('debug', 'profile'):
                    self.assertEqual(run_build({name: value}, mode), [])
                for channel in bs.RELEASE_CHANNELS:
                    self.stops(run_build(dict(good(channel), **{name: value})), f'{name}: only for debug')
        self.stops(run_build({'flutter.inspector.other': 'true'}, 'debug'), 'name is not shown: not in')

    def test_wrong_services(self):
        for name, wrong in [
            ('SUPABASE_URL', ''), ('SUPABASE_URL', '  '), ('SUPABASE_URL', 'http://localhost:54321'),
            ('SUPABASE_URL', 'https://your-project.supabase.co'),
            ('SUPABASE_ANON_KEY', jwt('service_role')), ('SUPABASE_ANON_KEY', 'sb_' + 'secret_' + 'a' * 20),
            ('SUPABASE_ANON_KEY', 'a.b.c'), ('SUPABASE_ANON_KEY', 'your_key_here'),
            ('SENTRY_DSN', ''), ('SENTRY_DSN', 'https://example.io/42'), ('TURNSTILE_SITE_KEY', '0x1'),
        ]:
            for channel in ('closed_test', 'store'):
                self.stops(run_build(dict(good(channel), **{name: wrong})), name)
        self.stops(run_build({'SUPABASE_ANON_KEY': jwt('service_role')}, 'debug'), 'SUPABASE_ANON_KEY')
        for name, value in SERVICES.items():
            self.stops(run_build(dict(good('smoke'), **{name: value})), f'{name}: must be empty')

    def test_store_takes_only_the_new_kind_of_public_key(self):
        old = {'SUPABASE_ANON_KEY': jwt('anon')}
        self.assertEqual(run_build(dict(good('store'), **old)),
                         ['SUPABASE_ANON_KEY: not in the expected form (supabase_publishable_key)'])
        self.assertEqual(run_build(dict(good('closed_test'), **old)), [])
        self.assertEqual(run_build(old, 'debug'), [])

    def test_other_ways_in(self):
        ok = good('store')
        self.stops(run_build(list(ok.items()) + [('E2E', 'true')]), 'E2E: passed twice')
        self.stops(run_build(ok, front_end='-DE2E=true'), 'front end options')
        self.stops(run_build(ok, front_end='--enable-experiment=x,--define=E2E=true'), 'front end options')
        self.stops(run_build(ok, target='integration_test/app_test.dart'), 'entry point')
        self.assertEqual(run_build(ok, target='lib/main.dart'), [])
        self.assertEqual(run_build(ok, target=str(ROOT / 'lib/main.dart')), [])
        self.stops(run_build(good('smoke'), unsigned=False), 'must be unsigned')
        self.stops(run_build(good('debug'), 'debug', archive=True), 'archive')
        self.stops(run_build(good('smoke'), unsigned=True, archive=True), 'not archived')
        for name in ('SUPABASE_URL', 'SENTRY_DSN', 'TURNSTILE_SITE_KEY'):
            for key in (jwt('service_role'), 'sb_' + 'secret_' + 'a' * 20):
                self.stops(run_build({name: key}, 'debug'), f'{name}: holds a secret key')
        self.stops(run_build('%%%'), 'not base64')
        self.stops(bs.check_build(POLICY, 'jit_release', '')[1], 'unknown build mode')

    def test_no_message_repeats_a_value(self):
        secret = 'q7' * 12
        values = {n: secret for n in POLICY['defines']}
        lines = run_build(values) + run_build(values, 'debug') + run_build(dict(good('store'), **{
            n: secret for n in POLICY['defines'] if n != 'BUILD_ENV'}))
        bare = base64.b64encode(secret.encode()).decode()
        odd = base64.b64encode(f'{secret}-x=1'.encode()).decode()
        lines += run_build(bare) + run_build(odd)
        for end in ('=', '=='):  # a pasted key with padding looks like a name without a value
            for mode in ('debug', 'release'):
                lines += run_build(base64.b64encode((secret + end).encode()).decode(), mode)
        lines += run_build([(secret, 'a'), (secret, 'b')])
        capitals = secret.upper()
        lines += run_build(base64.b64encode((capitals + '==').encode()).decode(), 'debug')
        self.assertNotIn(capitals, '\n'.join(lines))
        self.assertGreater(len(lines), 10)
        self.assertNotIn(secret, '\n'.join(lines))


class Commands(unittest.TestCase):
    """The commands as Gradle, Xcode and the scripts call them."""

    def setUp(self):
        self.dir = pathlib.Path(tempfile.mkdtemp(prefix='lifeos-build-settings-'))
        self.addCleanup(shutil.rmtree, self.dir)
        self.env = {'PATH': os.environ['PATH'], 'HOME': str(self.dir)}

    def tool(self, *args, **env):
        return subprocess.run([sys.executable, '-I', str(ROOT / 'tool/build_settings.py'), *args],
                              env=dict(self.env, **env), capture_output=True, text=True)

    def test_gradle_call(self):
        def call(values, **env):
            return self.tool('build', '--platform', 'android', '--mode', 'release',
                             LIFEOS_DART_DEFINES=encode(values), **env)
        self.assertEqual(call(good('store')).returncode, 0)
        self.assertEqual(call(good('smoke'), LIFEOS_UNSIGNED_PREPARATION='1').returncode, 0)
        self.assertEqual(call(good('smoke')).returncode, 1)
        self.assertEqual(call(good('store'), LIFEOS_UNSIGNED_PREPARATION='yes').returncode, 1)
        r = call({})
        self.assertEqual(r.returncode, 1)
        self.assertIn('BUILD_ENV: missing', r.stderr)

    def test_xcode_phase_stops_before_flutter(self):
        """Runs the phase text of the project itself, with a stand-in for Flutter's script."""
        project = (ROOT / 'ios/Runner.xcodeproj/project.pbxproj').read_text(encoding='utf-8')
        line = next(l for l in project.splitlines() if 'shellScript' in l and 'xcode_backend.sh\\" build' in l)
        phase = json.loads(line.strip()[len('shellScript = '):-1])
        backend = self.dir / 'packages/flutter_tools/bin/xcode_backend.sh'
        backend.parent.mkdir(parents=True)
        backend.write_text('touch "$COMPILED"\n')
        compiled = self.dir / 'compiled'

        def run(values, configuration='Release', **env):
            compiled.unlink(missing_ok=True)
            r = subprocess.run(['/bin/sh', '-c', phase], capture_output=True, text=True, env=dict(
                self.env, FLUTTER_ROOT=str(self.dir), COMPILED=str(compiled), SRCROOT=str(ROOT / 'ios'),
                CONFIGURATION=configuration, DART_DEFINES=encode(values), **env))
            self.assertEqual(r.returncode == 0, compiled.exists(), r.stderr)
            self.message = r.stderr
            return r.returncode

        self.assertEqual(run(good('store')), 0)
        self.assertEqual(run(good('smoke'), CODE_SIGNING_ALLOWED='NO'), 0)
        self.assertEqual(run({}, 'Debug'), 0)
        for channel in bs.RELEASE_CHANNELS:  # Debug Run in Xcode after a release build
            self.assertNotEqual(run(good(channel), 'Debug'), 0)
            self.assertIn('flutter build ios --config-only --no-codesign --debug', self.message)
        self.assertNotEqual(run(good('smoke'), CODE_SIGNING_ALLOWED='YES'), 0)
        self.assertNotEqual(run({}), 0)
        self.assertNotEqual(run(dict(good('store'), ENABLE_MCP='true')), 0)
        self.assertNotEqual(run(dict(good('store'), NEW='1')), 0)
        self.assertNotEqual(run({}, 'Debug', ACTION='install'), 0)
        self.assertNotEqual(run(good('store'), 'Debug', FLUTTER_BUILD_MODE='release'), 0)
        self.assertIn('FLUTTER_BUILD_MODE and CONFIGURATION differ', self.message)
        self.assertNotEqual(run({}, 'Other'), 0)

    def test_write(self):
        out = self.dir / 'new/settings.json'
        for channel in ('closed_test', 'store'):
            r = self.tool('write', '--channel', channel, '--out', str(out), **SERVICES)
            self.assertEqual(r.returncode, 0, r.stderr)
            values = json.loads(out.read_text())
            self.assertEqual(run_build(values), [])
            self.assertEqual(set(values), set(POLICY['defines']))
            self.assertEqual(stat.S_IMODE(out.stat().st_mode), 0o600)
            for v in SERVICES.values():
                self.assertNotIn(v, r.stdout + r.stderr)
        out.unlink()
        for name in SERVICES:
            r = self.tool('write', '--channel', 'store', '--out', str(out), **dict(SERVICES, **{name: ''}))
            self.assertEqual((r.returncode, out.exists()), (1, False))
        old = dict(SERVICES, SUPABASE_ANON_KEY=jwt('anon'))
        r = self.tool('write', '--channel', 'store', '--out', str(out), **old)
        self.assertEqual((r.returncode, out.exists()), (1, False))
        self.assertIn('supabase_publishable_key', r.stderr)
        self.assertNotIn(old['SUPABASE_ANON_KEY'], r.stdout + r.stderr)
        self.assertEqual(self.tool('write', '--channel', 'closed_test', '--out', str(out), **old).returncode, 0)
        self.assertEqual(self.tool('write', '--channel', 'smoke', '--out', str(out)).returncode, 64)

    def test_ios_script_stops_before_it_removes_or_builds(self):
        app = self.dir / 'app'
        for f in ('ci_scripts/lifeos_ios_ci_build.sh', 'tool/build_settings.py', bs.LIST):
            (app / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(ROOT / f, app / f)
        (app / 'build').mkdir()
        calls = self.dir / 'calls'
        fake = self.dir / 'bin'
        fake.mkdir()
        for name in ('flutter', 'xcodebuild'):
            (fake / name).write_text('#!/bin/sh\necho "%s $*" >> "%s"\n' % (name, calls))
            (fake / name).chmod(0o755)

        def run(**env):
            return subprocess.run(['bash', str(app / 'ci_scripts/lifeos_ios_ci_build.sh')], capture_output=True,
                                  text=True, env=dict(self.env, PATH=f'{fake}:{os.environ["PATH"]}',
                                                      APPLE_KEY_ID='k', APPLE_ISSUER_ID='i', **env))
        for env in ({}, SERVICES, dict(SERVICES, LIFEOS_BUILD_CHANNEL='smoke'), {'LIFEOS_BUILD_CHANNEL': 'store'}):
            self.assertNotEqual(run(**env).returncode, 0)
            self.assertFalse(calls.exists())
            self.assertFalse((app / 'build').is_symlink())
        r = run(LIFEOS_BUILD_CHANNEL='store', **SERVICES)
        self.assertRegex(calls.read_text(), r'^flutter build ios --release --config-only --dart-define-from-file=')
        self.assertNotIn(SERVICES['SUPABASE_ANON_KEY'], r.stdout + r.stderr)


class Source(unittest.TestCase):
    """The list and the code, both directions. One copy of the tree; each case breaks one thing in it."""

    @classmethod
    def setUpClass(cls):
        cls.root = pathlib.Path(tempfile.mkdtemp(prefix='lifeos-build-settings-src-'))
        cls.addClassCleanup(shutil.rmtree, cls.root)
        for d in ('scripts', 'ci_scripts', '.github/workflows', 'tool', 'lib'):
            shutil.copytree(ROOT / d, cls.root / d, ignore=shutil.ignore_patterns('l10n', '__pycache__', '*.freezed.dart', '*.g.dart'))
        for f in ('android/app/build.gradle.kts', 'ios/Runner.xcodeproj/project.pbxproj'):
            (cls.root / f).parent.mkdir(parents=True)
            shutil.copy(ROOT / f, cls.root / f)

    def errors(self):
        return bs.check_source(bs.load(self.root), self.root)

    def broken(self, path, change, expected):
        file = self.root / path
        before = file.read_text(encoding='utf-8') if file.exists() else None
        after = change(before or '')
        self.assertNotEqual(before, after, 'the break changed nothing')
        file.write_text(after, encoding='utf-8')
        try:
            errors = self.errors()
        finally:
            file.write_text(before, encoding='utf-8') if before is not None else file.unlink()
        self.assertTrue(any(expected in e for e in errors), f'{expected!r} not in {errors}')

    def policy(self, change, expected):
        def edit(text):
            data = json.loads(text)
            change(data)
            return json.dumps(data)
        self.broken(bs.LIST, edit, expected)

    def test_tree_as_it_is(self):
        self.assertEqual(self.errors(), [])
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(bs.main(['source', '--root', str(ROOT)]), 0)

    def test_switch_in_code_not_in_list(self):
        new = 'lib/core/config/new_flag.dart'
        self.broken(new, lambda _: "const bool kNew = bool.fromEnvironment('ENABLE_NEW');\n", 'ENABLE_NEW is read but not')
        self.broken(new, lambda _: "const n = 'ENABLE_NEW';\nconst bool kNew = bool.fromEnvironment(n);\n", 'plain name')
        self.broken(new, lambda _: "const bool kNew = bool.hasEnvironment('E2E');\n", 'plain name')
        self.broken(new, lambda _: 'const bool kNew = true;\n', 'kNew is a fixed switch')
        self.broken(new, lambda _: 'class A {\n  static const showNew = false;\n}\n', 'showNew is a fixed switch')
        self.broken(new, lambda _: 'const bool kNew = !kReleaseMode;\n', 'kNew is built from a switch')
        self.broken(new, lambda _: 'const bool kNew = kE2E || kNehirPrototype;\n', 'kNew is built from a switch')

    def test_switch_is_the_setting_itself(self):
        mcp = 'lib/features/settings/domain/mcp_connect_service.dart'
        call = "bool.fromEnvironment('ENABLE_MCP')"
        for other in (f'!{call}', f'{call} || true', f'{call} || kReleaseMode', f'kReleaseMode || {call}',
                      f'{call} ? false : true', f'({call}) == false'):
            self.broken(mcp, lambda t, o=other: t.replace(call, o), 'ENABLE_MCP must be held as it is')

    def test_comment_is_not_code(self):
        file = self.root / 'lib/core/config/new_flag.dart'
        file.write_text("// bool.fromEnvironment('ENABLE_NEW')\n/* const bool kNew = true; */\nconst a = 'http://x';\n")
        try:
            self.assertEqual(self.errors(), [])
        finally:
            file.unlink()

    def test_listed_but_nobody_reads(self):
        def add(d):
            d['defines']['ENABLE_OLD'] = dict(d['defines']['E2E'], read_as='kOld')
        self.policy(add, 'ENABLE_OLD is in the list, but no code reads it')
        self.policy(lambda d: d['constants'].update(kOld={'file': 'x', 'value': False}), 'kOld is in the list, but not')
        self.policy(lambda d: d['environment'].update(OLD_NAME='x'), 'OLD_NAME is in the list, but no')
        self.policy(lambda d: d['stored'].update(oldHook={'file': 'x', 'value': False}), 'oldHook is in the list')
        self.broken('lib/app/di/ai_gateway_providers.dart',
                    lambda t: t.replace('AiConfig.gatewayEnabled', 'false'), 'nobody uses AiConfig.gatewayEnabled')

    def test_value_in_code_differs(self):
        premium = 'lib/core/services/premium_service.dart'
        self.broken(premium, lambda t: t.replace('kDevMode = false', 'kDevMode = true'), 'kDevMode differs')
        self.broken(premium, lambda t: t.replace('kPremiumGatingEnabled = true', 'kPremiumGatingEnabled = false'),
                    'kPremiumGatingEnabled differs')
        flags = 'lib/core/config/runtime_flags.dart'
        self.broken('lib/core/config/ai_config.dart',
                    lambda t: t.replace('defaultValue: false', 'defaultValue: true'), 'must be off when')
        self.broken(flags, lambda t: t.replace('= !kReleaseMode', '= true'), 'kUnlinkedScreens')
        self.broken('lib/main.dart', lambda t: t + '\nvoid x() => HiveService.writeDebugPremiumOverride(true);\n',
                    'must stay unused')

    def test_encrypted_sync_is_turned_on_in_one_place(self):
        call = '\nvoid x() => EncryptedSyncFlags.setEnabled(true);\n'
        place = 'lib/app/di/sync_keys_binding.dart'
        self.broken('lib/main.dart', lambda t: t + call, 'which must stay unused outside ' + place)
        self.broken(place, lambda t: t + call, 'exactly once')
        self.broken(place, lambda t: t.replace('EncryptedSyncFlags.setEnabled(', 'x('), 'exactly once')
        self.policy(lambda d: d['stored']['EncryptedSyncFlags.setEnabled'].pop('only_in'), 'must stay unused')

    def test_list_must_be_definite(self):
        for rule in ('any', 'off-or-missing', 'sometimes', ''):
            self.policy(lambda d, r=rule: d['defines']['E2E'].update(store=r), 'E2E')
        self.policy(lambda d: d['defines']['E2E'].update(store='set'), 'does not fit its type')
        self.policy(lambda d: d['defines']['E2E'].pop('routes'), 'needs "routes"')
        for field in ('form', 'store_form'):
            self.policy(lambda d, f=field: d['defines']['SUPABASE_ANON_KEY'].update({f: 'odd'}), 'unknown form')

    def test_every_switch_held_off_says_why(self):
        """What the store build leaves off is named with its reason, the condition and the moment (L2-231)."""
        on = {n for n, d in POLICY['defines'].items() if d['type'] == 'switch' and d['store'] == 'on'}
        on |= {n for n, c in POLICY['constants'].items() if c['value']}
        off = {n for n, d in POLICY['defines'].items() if d['type'] == 'switch' and d['store'] == 'off'}
        off |= {n for n, c in POLICY['constants'].items() if not c['value']} | set(POLICY['stored'])
        self.assertEqual(set(POLICY['store_off']['switches']), off)
        self.assertEqual(on, {
            'ENABLE_CASHFLOW_FORECAST', 'kMemoryChatCommands', 'kProgressiveStart', 'kPremiumGatingEnabled',
            'captureFillsPastWeekday', 'kExperiment'})
        # Held by a law or a contract: turned on here only together with that condition.
        law = {n for n, h in POLICY['store_off']['switches'].items() if h['held_by'] == 'outside condition'}
        self.assertLessEqual({'ENABLE_AI_GATEWAY', 'ENABLE_MCP', 'ENABLE_CLOUD_SYNC', 'kMeaningRemote',
                              'ENABLE_USAGE_COUNTING', 'kMcpHealthOpen', 'EncryptedSyncFlags.setEnabled'}, law)
        held = lambda d: d['store_off']['switches']
        self.policy(lambda d: held(d).pop('kRitual'), 'kRitual is off in the store build without a reason')
        self.policy(lambda d: held(d).pop('ENABLE_MCP'), 'ENABLE_MCP is off in the store build without a reason')
        self.policy(lambda d: held(d).pop('EncryptedSyncFlags.setEnabled'), 'setEnabled is off in the store build')
        self.policy(lambda d: d['defines']['ENABLE_MCP'].update(store='on'), 'ENABLE_MCP is on, but has a reason')
        self.policy(lambda d: held(d).update(kOld=held(d)['kRitual']), 'kOld has a reason to stay off, but is no switch')
        self.policy(lambda d: held(d)['kRitual'].update(held_by='later'), 'kRitual: "held_by"')
        for field in ('reason', 'until', 'moment'):
            self.policy(lambda d, f=field: held(d)['kRitual'].update({f: ' '}), f'kRitual: "{field}" is empty')
            self.policy(lambda d, f=field: held(d)['kRitual'].pop(f), f'kRitual: "{field}" is empty')
        self.policy(lambda d: d.pop('store_off'), 'kRitual is off in the store build without a reason')

    def test_testers_and_the_store_get_the_same_features(self):
        for name, d in POLICY['defines'].items():
            if d['type'] == 'switch':
                self.assertEqual(d['closed_test'], d['store'], name)

    def test_routes(self):
        self.policy(lambda d: d['defines']['ENABLE_MCP'].update(routes=['/gone']), 'route /gone is in the list')
        self.broken('lib/app/routes/life_routes.dart', lambda t: t.replace(
            "  GoRoute(path: '/life/breathing'", "  GoRoute(path: '/life/secret', builder: (_, _) => const X()),\n"
            "  GoRoute(path: '/life/breathing'", 1), 'route /life/secret: no screen links to it')
        for path, expected in ((":'/life/secret'", 'route /life/secret'), (': kSecretPath', 'route /life/secret'),
                               (': "/life/secret"', 'route /life/secret'), (': Paths.secret', 'no plain text'),
                               (": '/life/$secret'", 'no plain text'), (': secretPath()', 'no plain text')):
            self.broken('lib/app/routes/life_routes.dart', lambda t, p=path: t.replace(
                "  GoRoute(path: '/life/breathing'",
                f"  GoRoute(name: 's', path{p}, builder: (_, _) => const X()),\n  GoRoute(path: '/life/breathing'", 1)
                + "\nconst kSecretPath = '/life/secret';\n" * ('kSecretPath' in p), expected)

    def test_scripts_and_platforms(self):
        run = 'scripts/run_device.sh'
        self.broken(run, lambda t: t + 'flutter run --dart-define=OLD_KEY=x\n', 'passes OLD_KEY')
        self.broken(run, lambda t: t + 'flutter run -D OLD_KEY=x\n', 'passes OLD_KEY')
        self.broken(run, lambda t: t + 'echo "${NEW_NAME:-}"\n', 'NEW_NAME: a build script reads it')
        ci = '.github/workflows/ci.yml'
        self.broken(ci, lambda t: t.replace(' --dart-define=BUILD_ENV=smoke', '', 1), 'a release build without')
        gradle = 'android/app/build.gradle.kts'
        self.broken(gradle, lambda t: t.replace('gradle.taskGraph.whenReady {', 'run {'), 'does not call this check')
        self.broken(gradle, lambda t: re.sub(r'^gradle\.taskGraph', '// gradle.taskGraph', t, flags=re.M),
                    'does not call this check')
        for part, other in (('"dart-defines"', '"dart-definez"'), ('waitFor() != 0', 'waitFor() > 9'),
                            ('compileFlutterBuild|pre', 'nothing')):
            self.broken(gradle, lambda t, a=part, b=other: t.replace(a, b), 'does not call this check')
        self.broken(gradle, lambda t: re.sub(r'^flutter \{', 'flutter {\n    target = "lib/x.dart"', t, flags=re.M),
                    'entry point of its own')
        self.broken(gradle, lambda t: t + '\nflutter.target = "lib/x.dart"\n', 'entry point of its own')
        self.broken('ios/Runner.xcodeproj/project.pbxproj', lambda t: t.replace(' xcode || exit 1', ' xcode'),
                    'does not call this check')


if __name__ == '__main__':
    unittest.main()
