// L2-157 — the zone port: only the named zones of the database are turned
// into zones, only while a load runs, and nothing stays loaded after it; the
// app's asset is the package's own file.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/tz_zone_offsets.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:timezone/timezone.dart' as tz;

/// The package's own `latest_all` data, found through the package config
/// (the test runner cannot resolve package URIs itself).
Future<Uint8List> packageZoneData() async {
  final config = File('.dart_tool/package_config.json').absolute;
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final pkg = (json['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'timezone');
  final root = config.uri.resolve('${pkg['rootUri']}/');
  final lib = root.resolve(pkg['packageUri'] as String);
  return File.fromUri(lib.resolve('data/latest_all.tzf')).readAsBytesSync();
}

void main() {
  test('the asset is the package\'s latest_all data, byte for byte', () async {
    final asset = File(kZoneDataAsset).readAsBytesSync();
    expect(asset, await packageZoneData());
  });

  test('only the named zones are picked; the rest of the data is never '
      'turned into zones', () async {
    final data = await packageZoneData();
    final picked = pickZoneChunks(data, {
      'Europe/Istanbul',
      'Asia/Calcutta',
      'Nowhere/Land',
    });
    expect(picked.length, lessThan(data.length ~/ 50));
    tz.initializeDatabase(picked);
    expect(tz.timeZoneDatabase.locations.keys.toSet(), {
      'Europe/Istanbul',
      'Asia/Calcutta',
    });
    tz.timeZoneDatabase.clear();
  });

  test('a load gives the offsets at the moment asked, with summer time, and '
      'leaves no zone loaded', () async {
    var reads = 0;
    final port = TzZoneOffsets(
      bytes: () async {
        reads++;
        return packageZoneData();
      },
    );
    expect(reads, 0, reason: 'nothing is read before a load');
    final t = await port.load({'America/New_York', 'Europe/Istanbul'});
    expect(reads, 1);
    expect(tz.timeZoneDatabase.locations, isEmpty);
    expect(
      t.offsetAt('America/New_York', DateTime.utc(2026, 1, 10, 12)),
      const Duration(hours: -5),
    );
    expect(
      t.offsetAt('America/New_York', DateTime.utc(2026, 7, 10, 12)),
      const Duration(hours: -4),
    );
    expect(
      t.offsetAt('Europe/Istanbul', DateTime.utc(2026, 7, 10, 12)),
      const Duration(hours: 3),
    );
    expect(t.offsetAt('Europe/Paris', DateTime.utc(2026, 7, 10)), isNull);
  });

  test('no zone named: the data is not read at all', () async {
    var reads = 0;
    final port = TzZoneOffsets(
      bytes: () async {
        reads++;
        return Uint8List(0);
      },
    );
    final t = await port.load({});
    expect(reads, 0);
    expect(t.offsetAt('Europe/Istanbul', DateTime.utc(2026)), isNull);
  });

  test('data that is no zone database, or that cannot be read, is '
      'unreadable and gives no zone', () async {
    for (final bad in [
      Uint8List.fromList([0, 0, 0, 200, 0, 0, 0, 0, 1, 2]),
      Uint8List.fromList([0, 0, 0]),
      Uint8List.fromList([0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 99, 0, 0, 0, 9]),
    ]) {
      final port = TzZoneOffsets(bytes: () async => bad);
      await expectLater(
        port.load({'Europe/Istanbul'}),
        throwsA(isA<ZoneDataUnreadable>()),
      );
    }
    // A chunk whose name is asked but whose body is broken: the package's
    // reader fails, and its database is emptied all the same.
    final body = TzZoneOffsets(
      bytes: () async =>
          Uint8List.fromList([0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
    );
    await expectLater(body.load({''}), throwsA(isA<ZoneDataUnreadable>()));
    expect(tz.timeZoneDatabase.locations, isEmpty);
    final broken = TzZoneOffsets(bytes: () async => throw StateError('gone'));
    await expectLater(
      broken.load({'Europe/Istanbul'}),
      throwsA(isA<ZoneDataUnreadable>()),
    );
    expect(tz.timeZoneDatabase.locations, isEmpty);
  });
}
