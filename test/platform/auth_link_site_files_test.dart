// L2-119: the files for the links site (`docs/links`) and the app name the same
// team, bundle, package and path, and no link can send the user elsewhere.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/auth/auth_link.dart';

String _only(String path, RegExp pattern) {
  final found = {
    for (final m in pattern.allMatches(File(path).readAsStringSync()))
      m.group(1)!,
  };
  expect(found, hasLength(1), reason: '$path: $pattern');
  return found.single;
}

void main() {
  const project = 'ios/Runner.xcodeproj/project.pbxproj';

  /// Build settings of the app target: the ones that sign with its entitlements.
  Iterable<String> appSettings() =>
      RegExp(r'buildSettings = \{(.*?)\n\t\t\t\};', dotAll: true)
          .allMatches(File(project).readAsStringSync())
          .map((m) => m.group(1)!)
          .where((s) => s.contains('= Runner/Runner.entitlements;'));

  test('Apple: team, bundle and path are those of the app', () {
    final settings = appSettings();
    expect(settings, isNotEmpty);
    final bundles = {
      for (final s in settings)
        RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);').firstMatch(s)!.group(1),
    };
    // The release build of the app takes its team from here; the project file
    // names one for the widget only.
    final team = _only(
      'ios/Flutter/Release.xcconfig',
      RegExp(r'^DEVELOPMENT_TEAM\s*=\s*(\w+)\s*$', multiLine: true),
    );
    expect(
      settings.where((s) => s.contains('DEVELOPMENT_TEAM')),
      isEmpty,
      reason: 'a setting of the target would win over the file',
    );
    final widgetTeam = _only(project, RegExp(r'DEVELOPMENT_TEAM = "?(\w+)"?;'));
    final exportTeam = _only(
      'ios/ExportOptions.plist',
      RegExp(r'<key>teamID</key>\s*<string>(\w+)</string>'),
    );
    expect(widgetTeam, team);
    expect(exportTeam, team);
    expect(bundles, hasLength(1));

    final site = jsonDecode(
      File('docs/links/apple-app-site-association').readAsStringSync(),
    );
    expect(site, {
      'applinks': {
        'details': [
          {
            'appIDs': ['$team.${bundles.single}'],
            'components': [
              {'/': '$kAuthLinkPathPrefix*', 'comment': isA<String>()},
            ],
          },
        ],
      },
    });
  });

  test('Android: package is that of the app, fingerprint is one key', () {
    final site = jsonDecode(
      File('docs/links/assetlinks.json').readAsStringSync(),
    );
    expect(site, [
      {
        'relation': ['delegate_permission/common.handle_all_urls'],
        'target': {
          'namespace': 'android_app',
          'package_name': _only(
            'android/app/build.gradle.kts',
            RegExp(r'applicationId = "([^"]+)"'),
          ),
          // The app signing certificate of Play, not the upload one.
          'sha256_cert_fingerprints': [
            '9E:76:3F:E3:E4:84:AC:11:2B:3C:38:2C:0B:B6:91:FE:'
                '0D:82:20:42:F3:29:AD:F8:48:5B:97:26:5E:E2:1B:CE',
          ],
        },
      },
    ]);
  });

  test('no link decides where the app goes', () {
    const query = 'token_hash=abc&type=signup';
    const own = 'https://$kAuthLinkHost$kAuthLinkConfirmPath';
    const elsewhere = 'https%3A%2F%2Fevil.example%2F';
    // Ours: the link screen opens and reads the token itself. Not ours: refused.
    const open = kAuthLinkOpenPath;
    const refused = kAuthLinkRefusedPath;
    for (final (link, target) in [
      ('$own?$query', open),
      for (final name in ['redirect_to', 'redirect', 'next', 'url', 'continue'])
        ('$own?$query&$name=$elsewhere', open),
      ('$own?$query&next=%2Fsettings', open),
      ('$own?$query#https://evil.example/', open),
      ('$own//evil.example/?$query', open),
      ('$own/%2F%2Fevil.example?$query', open),
      (
        'https://$kAuthLinkHost$kAuthLinkPathPrefix../../settings?$query',
        refused,
      ),
      (
        'https://$kAuthLinkHost$kAuthLinkPathPrefix%2e%2e/%2e%2e/settings?$query',
        refused,
      ),
      (
        'https://$kAuthLinkHost@evil.example$kAuthLinkConfirmPath?$query',
        refused,
      ),
      (
        'https://$kAuthLinkHost.evil.example$kAuthLinkConfirmPath?$query',
        refused,
      ),
      ('https://evil.example$kAuthLinkConfirmPath?$query', refused),
      ('http://$kAuthLinkHost$kAuthLinkConfirmPath?$query', refused),
      ('https://$kAuthLinkHost:8443$kAuthLinkConfirmPath?$query', refused),
    ]) {
      expect(authLinkRedirect(Uri.parse(link)), target, reason: link);
    }
  });
}
