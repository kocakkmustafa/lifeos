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
    final team = _only(project, RegExp(r'DEVELOPMENT_TEAM = "?(\w+)"?;'));
    final exportTeam = _only(
      'ios/ExportOptions.plist',
      RegExp(r'<key>teamID</key>\s*<string>(\w+)</string>'),
    );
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
          'sha256_cert_fingerprints': [
            matches(
              RegExp(
                r'^(<PLAY_APP_SIGNING_SHA256>|[0-9A-F]{2}(:[0-9A-F]{2}){31})$',
              ),
            ),
          ],
        },
      },
    ]);
  });

  test('no link decides where the app goes', () {
    const query = 'token_hash=abc&type=signup';
    const own = 'https://$kAuthLinkHost$kAuthLinkConfirmPath';
    const elsewhere = 'https%3A%2F%2Fevil.example%2F';
    for (final link in [
      '$own?$query',
      for (final name in ['redirect_to', 'redirect', 'next', 'url', 'continue'])
        '$own?$query&$name=$elsewhere',
      '$own?$query&next=%2Fsettings',
      '$own?$query#https://evil.example/',
      '$own//evil.example/?$query',
      '$own/%2F%2Fevil.example?$query',
      'https://$kAuthLinkHost$kAuthLinkPathPrefix../../settings?$query',
      'https://$kAuthLinkHost$kAuthLinkPathPrefix%2e%2e/%2e%2e/settings?$query',
      'https://$kAuthLinkHost@evil.example$kAuthLinkConfirmPath?$query',
      'https://$kAuthLinkHost.evil.example$kAuthLinkConfirmPath?$query',
      'https://evil.example$kAuthLinkConfirmPath?$query',
      'http://$kAuthLinkHost$kAuthLinkConfirmPath?$query',
      'https://$kAuthLinkHost:8443$kAuthLinkConfirmPath?$query',
    ]) {
      expect(
        authLinkRedirect(Uri.parse(link)),
        anyOf(kAuthLinkOpenPath, kAuthLinkRefusedPath),
        reason: link,
      );
    }
  });
}
