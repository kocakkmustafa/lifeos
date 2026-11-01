import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release signing never silently falls back to debug', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, isNot(contains('signingConfigs.getByName("debug")')));
    expect(gradle, contains('LIFEOS_UNSIGNED_PREPARATION'));
    expect(gradle, contains('verifyReleaseSigningIntent'));
    expect(gradle, contains('preReleaseBuild'));
    expect(gradle, contains('unsignedPreparation -> null'));
  });

  test('CI smoke explicitly builds and labels an unsigned bundle', () {
    final ci = File('.github/workflows/ci.yml').readAsStringSync();
    expect(ci, isNot(contains('ci-stub')));
    expect(ci, isNot(contains('android/app/key.properties')));
    expect(ci, contains('LIFEOS_UNSIGNED_PREPARATION:'));
    expect(ci, contains('lifeos-unsigned-release-smoke-aab'));
    expect(ci, contains('tool/android_16kb_elf_check.py'));
  });

  test('verified unsigned bytes cannot lead to an implicit rebuild', () {
    final script = File('scripts/build_store.sh').readAsStringSync();
    expect(script, isNot(contains('flutter pub get')));
    expect(script, isNot(contains('exec flutter build')));
    expect(script, isNot(contains(r'${SENTRY_DSN:-YOK}')));
    expect(script, contains('IMMUTABLE_ARTIFACT_SIGNING_REQUIRED'));
    expect(script, contains('verify_provider_release_evidence'));
  });
}
