import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

const _keys = {
  'NSCameraUsageDescription',
  'NSMicrophoneUsageDescription',
  'NSPhotoLibraryUsageDescription',
  'NSSpeechRecognitionUsageDescription',
  'NSHealthShareUsageDescription',
  'NSHealthUpdateUsageDescription',
  'NSFaceIDUsageDescription',
};

/// FK7 Kısayollar/Siri eyleminin metinleri aynı tabloda (InfoPlist) durur:
/// izin değildir, ama Xcode projesine ek dosya eklemeden yerelleşir.
const _shortcutKeys = {
  'TellIntentTitle',
  'TellIntentDescription',
  'TellIntentShortTitle',
  // L2-164: Siri's save and memory question intents.
  'SaveIntentTitle',
  'SaveIntentDescription',
  'SaveIntentText',
  'SaveIntentShortTitle',
  'AskIntentTitle',
  'AskIntentDescription',
  'AskIntentQuestion',
  'AskIntentShortTitle',
};

void main() {
  // Every language the app ships has its own purpose texts (L2-178).
  for (final locale in [
    'en',
    'tr',
    'de',
    'fr',
    'es-419',
    'pt-BR',
    'it',
    'pl',
    'id',
    'ja',
    'ko',
    'zh-Hans',
    'hi',
    'ar',
  ]) {
    test('native permission keys are complete and non-empty ($locale)', () {
      final source = File(
        'ios/Runner/$locale.lproj/InfoPlist.strings',
      ).readAsStringSync();
      final values = RegExp(
        r'"([^"]+)"\s*=\s*"([^"]+)"\s*;',
      ).allMatches(source).map((m) => MapEntry(m[1]!, m[2]!.trim())).toList();
      final keys = values.map((v) => v.key).toSet();
      expect(keys.intersection(_keys), _keys);
      expect(keys.difference(_keys), _shortcutKeys);
      expect(
        values.length,
        _keys.length + _shortcutKeys.length,
        reason: 'No duplicate key',
      );
      expect(values.every((v) => v.value.isNotEmpty), isTrue);
      expect(source, isNot(contains('CFBundleIdentifier')));
    });
  }

  test(
    'permission variants are linked to Runner resources, not only present on disk',
    () {
      final project = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      String block(String id) => RegExp(
        '$id /\\*[^\\n]+\\*/ = \\{([\\s\\S]*?)\\n\\t\\t\\};',
      ).firstMatch(project)!.group(1)!;
      final variant = block('A09082026000000000000001');
      expect(variant, contains('isa = PBXVariantGroup;'));
      for (final pair in [
        ('en', 'A09082026000000000000002'),
        ('tr', 'A09082026000000000000003'),
      ]) {
        expect(variant, contains(pair.$2));
        expect(
          project,
          contains(
            '${pair.$2} /* ${pair.$1} */ = {isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = ${pair.$1}; path = ${pair.$1}.lproj/InfoPlist.strings;',
          ),
        );
      }
      expect(
        block('97C146F01CF9000F007C117D'),
        contains('A09082026000000000000001'),
      );
      expect(
        project,
        contains(
          'A09082026000000000000004 /* InfoPlist.strings in Resources */ = {isa = PBXBuildFile; fileRef = A09082026000000000000001',
        ),
      );
      expect(
        block('97C146EC1CF9000F007C117D'),
        contains('A09082026000000000000004'),
      );
      expect(
        RegExp(r'knownRegions = \(([\s\S]*?)\);').firstMatch(project)![1],
        contains('tr,'),
      );
    },
  );
}
