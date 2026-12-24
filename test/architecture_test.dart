import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Architecture & Compute Isolation Enforcements', () {
    final libDir = Directory('lib');

    test('Presentation layer MUST NEVER import Data layer directly', () {
      final targetModules = [
        'features/today',
        'features/life',
        'features/finance',
      ];
      final presentationFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => targetModules.any((m) => f.path.contains(m)))
          .where(
            (f) =>
                f.path.contains('presentation/') ||
                f.path.contains('/screens/') ||
                f.path.contains('/widgets/'),
          )
          .where((f) => f.path.endsWith('.dart'));

      final violations = <String>[];

      for (final file in presentationFiles) {
        final content = file.readAsStringSync();
        final lines = content.split('\n');
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.startsWith('import ') &&
              line.contains('package:lifeos/data/')) {
            violations.add('${file.path}:${i + 1} -> $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Presentation files must not directly import data repositories. Found:\n${violations.join('\n')}',
      );
    });

    test('Domain layer Calculators MUST NEVER import Flutter UI elements', () {
      final domainFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => f.path.contains('/domain/') && f.path.contains('compute'),
          )
          .where((f) => f.path.endsWith('.dart'));

      final violations = <String>[];

      for (final file in domainFiles) {
        final content = file.readAsStringSync();
        final lines = content.split('\n');
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.startsWith('import ') && line.contains('package:flutter/')) {
            violations.add('${file.path}:${i + 1} -> $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Pure domain calculators must not depend on Flutter SDK directly. Found:\n${violations.join('\n')}',
      );
    });

    test('Widgets MUST NEVER reduce/fold raw arrays in the build method', () {
      // Note: This is a heuristic test to prevent regression.
      // It scans presentation files for forbidden raw aggregator methods on arrays.
      final uiFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) =>
                f.path.contains('presentation') || f.path.contains('widgets'),
          )
          .where((f) => f.path.endsWith('.dart'));

      final violations = <String>[];
      final forbiddenRegex = RegExp(r'\.(fold|reduce)\(');

      for (final file in uiFiles) {
        // Skip providers where mapping might temporarily exist before refactor completion
        if (file.path.endsWith('_provider.dart') ||
            file.path.endsWith('_controller.dart'))
          continue;

        final content = file.readAsStringSync();
        if (forbiddenRegex.hasMatch(content)) {
          violations.add(file.path);
        }
      }

      // We expect this to be true AFTER the refactor phase.
      expect(
        violations,
        isEmpty,
        reason:
            'UI components must not contain raw aggregations (.fold, .reduce). Found violations in:\n${violations.join('\n')}',
      );
    });
  });
}
