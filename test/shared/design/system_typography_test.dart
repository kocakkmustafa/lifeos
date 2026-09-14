import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

Map<String, TextStyle> _roles(BuildContext context) => {
  'h1': LifeType.h1(context),
  'h2': LifeType.h2(context),
  'hero': LifeType.hero(context),
  'section': LifeType.sectionLabel(context),
  'body': LifeType.body(context),
  'caption': LifeType.caption(context),
  'aiVoice': LifeType.aiVoice(context),
  'numLarge': LifeType.numLarge(context),
  'numInline': LifeType.numInline(context),
  'numCaption': LifeType.numCaption(context),
};

void main() {
  test('UI source uses platform typography', () {
    final offenders = <String>[];
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      if (source.contains('GoogleFonts.') ||
          [
            'Fraunces',
            'Inter',
            'JetBrainsMono',
            'monospace',
          ].any((family) => source.contains("fontFamily: '$family'"))) {
        offenders.add(file.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'UI must inherit platform families; PDF assets are separate.',
    );
  });

  testWidgets(
    'theme and all LifeType roles use system families',
    (tester) async {
      final platform = defaultTargetPlatform;
      final theme = buildAppTheme();
      final display = platform == TargetPlatform.iOS
          ? 'CupertinoSystemDisplay'
          : 'Roboto';
      final body = platform == TargetPlatform.iOS
          ? 'CupertinoSystemText'
          : 'Roboto';
      late Map<String, TextStyle> roles;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                roles = _roles(context);
                return ListView(
                  children: roles.entries
                      .map((entry) => Text(entry.key, style: entry.value))
                      .toList(),
                );
              },
            ),
          ),
        ),
      );
      expect(theme.textTheme.displayLarge!.fontFamily, display);
      expect(theme.textTheme.bodyMedium!.fontFamily, body);
      for (final entry in roles.entries) {
        final isDisplay = ['h1', 'h2', 'hero', 'numLarge'].contains(entry.key);
        expect(
          entry.value.fontFamily,
          isDisplay ? display : body,
          reason: entry.key,
        );
      }
      for (final key in ['numLarge', 'numInline', 'numCaption']) {
        expect(roles[key]!.letterSpacing, 0, reason: key);
        expect(
          roles[key]!.fontFeatures,
          contains(const FontFeature.tabularFigures()),
          reason: key,
        );
      }
      final rendered = tester.widget<RichText>(
        find.descendant(of: find.text('hero'), matching: find.byType(RichText)),
      );
      expect(rendered.text.style!.fontFamily, display);
      final renderedNumber = tester.widget<RichText>(
        find.descendant(
          of: find.text('numLarge'),
          matching: find.byType(RichText),
        ),
      );
      expect(renderedNumber.text.style!.letterSpacing, 0);
      expect(roles['numLarge']!.fontSize, 36);
      expect(roles['numLarge']!.height, 1);
      expect(roles['numInline']!.fontSize, 15);
      expect(roles['numInline']!.height, 1.4);
      expect(roles['numCaption']!.fontSize, 12);
      expect(roles['numCaption']!.height, 1.4);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  for (final sample in [
    'Sağlık · Finans · Varlıklar · Eğitim · Yaşam / İı Şş Ğğ Çç Öö Üü',
    'Health · Finance · Assets · Education · Life / Daily records',
  ]) {
    testWidgets(
      'system typography scales at 320px: $sample',
      (tester) async {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: Builder(
                  builder: (context) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sample, style: LifeType.h1(context)),
                          Text(sample, style: LifeType.body(context)),
                          Text('1.450 ml', style: LifeType.numLarge(context)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        expect(find.text(sample), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
