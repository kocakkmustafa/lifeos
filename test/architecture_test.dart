import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Architecture Tests', () {
    test('Presentation layer must not access the database or write repositories directly', () async {
      final presentationDir = Directory('lib/features');
      // If we also have a dedicated lib/presentation folder, we can check it
      final dirsToCheck = [
        Directory('lib/features'),
        Directory('lib/screens'), // From earlier files
      ];

      final List<String> forbiddenImports = [
        'lib/data/database/',
        'package:drift/',
        'data/database/',
        'app_database.dart', // direct database access
        'lib/data/repositories/write/',
        'domain/repositories/write/', // UI shouldn't use write repos directly
        'data/repositories/write/'
      ];

      int violationCount = 0;
      List<String> violations = [];

      for (var dir in dirsToCheck) {
        if (!dir.existsSync()) continue;

        final files = dir.listSync(recursive: true)
          .whereType<File>()
          .where((f) {
            final path = f.path;
            // Only check presentation layer files
            return path.endsWith('.dart') && 
                   (path.contains('/presentation/') || 
                    path.contains('/screens/') || 
                    path.contains('/widgets/'));
          });

        for (var file in files) {
          final lines = await file.readAsLines();
          for (int i = 0; i < lines.length; i++) {
            final line = lines[i].trim();
            if (line.startsWith('import')) {
              for (var forbidden in forbiddenImports) {
                if (line.contains(forbidden)) {
                  violations.add('${file.path}:${i + 1} -> $line');
                  violationCount++;
                }
              }
            }
          }
        }
      }

      if (violationCount > 0) {
        print('ARCHITECTURE VIOLATIONS FOUND ($violationCount):');
        for (var v in violations) {
          print(v);
        }
        fail('Presentation layer contains forbidden database or write repository imports.');
      } else {
        expect(violationCount, 0);
      }
    });
  });
}
