/// L2-157 — the offsets of the zones an import names, from the time zone
/// database of the `timezone` package (its `latest_all` data, kept as the
/// asset [kZoneDataAsset]; a test holds it equal to the package's file).
///
/// Read only while an import runs and only for the zones it names: the
/// data's chunks are walked by their names and only the named ones are
/// turned into zones; nothing stays loaded after [ZoneOffsets.load].
library;

import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:timezone/timezone.dart' as tz;

const kZoneDataAsset = 'assets/tz/latest_all.tzf';

Future<Uint8List> _assetBytes() async {
  final b = await rootBundle.load(kZoneDataAsset);
  return b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes);
}

class TzZoneOffsets implements ZoneOffsets {
  const TzZoneOffsets({this.bytes = _assetBytes});

  /// The database bytes; tests give the package's file.
  final Future<Uint8List> Function() bytes;

  @override
  Future<ZoneTable> load(Set<String> zones) async {
    if (zones.isEmpty) return const _Table({});
    final Uint8List data;
    try {
      data = await bytes();
    } on Object catch (e) {
      throw ZoneDataUnreadable('$e');
    }
    final picked = pickZoneChunks(data, zones);
    final out = <String, tz.Location>{};
    try {
      // The package's own reader takes only the picked chunks; its database
      // is emptied again before anything else can run, so no zone stays
      // loaded and no other import sees these.
      tz.initializeDatabase(picked);
      out.addAll(tz.timeZoneDatabase.locations);
    } on Object catch (e) {
      throw ZoneDataUnreadable('$e');
    } finally {
      tz.timeZoneDatabase.clear();
    }
    return _Table(out);
  }
}

/// The chunks of [data] whose zone name is in [names], in their order, as a
/// database of their own. Throws [ZoneDataUnreadable] for data that is no
/// zone database.
Uint8List pickZoneChunks(Uint8List data, Set<String> names) {
  final bd = ByteData.sublistView(data);
  final out = BytesBuilder(copy: false);
  var offset = 0;
  while (offset < data.length) {
    if (data.length - offset < 8) {
      throw const ZoneDataUnreadable('truncated chunk header');
    }
    final length = bd.getUint32(offset);
    final body = offset + 8;
    if (length < 8 || length > data.length - body) {
      throw const ZoneDataUnreadable('chunk outside the data');
    }
    final nameOffset = bd.getUint32(body);
    final nameLength = bd.getUint32(body + 4);
    if (nameOffset > length || nameLength > length - nameOffset) {
      throw const ZoneDataUnreadable('name outside its chunk');
    }
    final name = String.fromCharCodes(
      data,
      body + nameOffset,
      body + nameOffset + nameLength,
    );
    if (names.contains(name)) {
      out.add(Uint8List.sublistView(data, offset, body + length));
    }
    offset = body + length;
  }
  return out.takeBytes();
}

class _Table implements ZoneTable {
  const _Table(this._zones);
  final Map<String, tz.Location> _zones;

  @override
  Duration? offsetAt(String zone, DateTime utc) =>
      _zones[zone]?.timeZone(utc.millisecondsSinceEpoch).offset;
}
