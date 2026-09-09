import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

(int, int, int) png(String path) {
  final data = File(path).readAsBytesSync();
  expect(data.take(8).toList(), [137, 80, 78, 71, 13, 10, 26, 10]);
  final bytes = ByteData.sublistView(data);
  return (bytes.getUint32(16), bytes.getUint32(20), data[25]);
}

void main() {
  test('icon generation preserves Xcode asset-symbol boolean settings', () {
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    final values = RegExp(
      r'ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS\s*=\s*(\w+);',
    ).allMatches(project).map((match) => match.group(1)).toList();
    expect(values, hasLength(3));
    expect(values, everyElement('YES'));
  });
  test('launcher master is the founder-selected dark folded L', () {
    expect(
      sha256
          .convert(
            File('assets/brand/aurora-dark-l-master.png').readAsBytesSync(),
          )
          .toString(),
      'b4bee9802cfd3fe817d77f5953997487c280b99562761123ce67de8e06071f55',
    );
  });
  test('all iOS declared icons exist at exact opaque RGB dimensions', () {
    const root = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final content =
        jsonDecode(File('$root/Contents.json').readAsStringSync()) as Map;
    final entries = content['images'] as List;
    expect(entries, isNotEmpty);
    for (final raw in entries) {
      final entry = raw as Map;
      final filename = entry['filename'] as String?;
      if (filename == null) continue;
      final size = double.parse((entry['size'] as String).split('x').first);
      final scale = double.parse(
        (entry['scale'] as String).replaceAll('x', ''),
      );
      final actual = png('$root/$filename');
      expect(actual.$1, (size * scale).round(), reason: filename);
      expect(actual.$2, actual.$1, reason: filename);
      expect(
        actual.$3,
        2,
        reason: 'Store icons must be RGB without alpha: $filename',
      );
    }
    expect(png('$root/Icon-App-1024x1024@1x.png').$1, 1024);
  });
  test('Android legacy densities and adaptive resource are present', () {
    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      final size = png(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      );
      expect((size.$1, size.$2), (entry.value, entry.value));
    }
    final xml = File(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(xml, contains('<adaptive-icon'));
    expect(xml, contains('ic_launcher_foreground'));
  });
}
