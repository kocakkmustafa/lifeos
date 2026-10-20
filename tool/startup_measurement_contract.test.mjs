// Pure source-boundary contract; it proves no startup latency or frame timing.
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const main = read('lib/main.dart').split('Future<void> main() async {')[1];
const boot = read('lib/features/system/recovery/boot_screen.dart');
const tracker = read('lib/core/utils/startup_tracker.dart');

test('bootstrap clock starts at main entry before async initialization', () => {
  const clock = main.indexOf('final bootstrapClock = Stopwatch()..start();');
  assert.ok(clock >= 0 && clock < main.indexOf('Future<void> bootstrap()'));
  assert.ok(clock < main.indexOf('await '));
  assert.doesNotMatch(read('lib/main.dart'), /kAppLaunchTime|difference\(kAppLaunchTime\)/);
});

test('bootstrap elapsed sample is logged before runApp with an honest boundary name', () => {
  assert.match(main, /final initDuration = bootstrapClock\.elapsedMilliseconds;/);
  const label = main.indexOf(".logDuration('Bootstrap before runApp', initDuration)");
  const call = main.indexOf('runApp(', label);
  assert.ok(label >= 0 && call > label);
  assert.match(main.slice(label, call), /T4: before runApp/);
  assert.doesNotMatch(main, /logDuration\([^\n]*(?:Cold Start|first frame|first useful)/i);
});

test('DB-ready callback is distinguished from first frame and precedes router refresh', () => {
  const ready = boot.indexOf('if (_status == DbBootStatus.success)');
  const callback = boot.indexOf('addPostFrameCallback', ready);
  const mark = boot.indexOf("T5: DB-ready post-frame callback", callback);
  const refresh = boot.indexOf('app_router.router.refresh()', mark);
  assert.ok(ready >= 0 && callback > ready && mark > callback && refresh > mark);
  assert.doesNotMatch(boot, /StartupTracker\.mark\('T5: first frame rendered'\)/);
});

test('debug tracker explicitly excludes launch/frame/useful-task acceptance', () => {
  assert.match(tracker, /Debug-only bootstrap milestones/);
  assert.match(tracker, /if \(kReleaseMode\) return;/);
  assert.match(tracker, /do not measure OS launch, the first presented frame/);
});
