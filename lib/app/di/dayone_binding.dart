/// L2-157 — binds the zone port of the Day One source: the time zone data
/// of the app's asset, read only while a read runs and only for the zones
/// the file names. Called where the strip opens, when `kSourceStrip` opens;
/// until then a Day One file with a zone name answers
/// `zone_data_unreadable`, and nothing is guessed.
library;

import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/data/sources/tz_zone_offsets.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';

/// Binds the port; [zones] only for tests.
void bindDayOnePorts({ZoneOffsets? zones}) {
  DayOnePorts.zones = zones ?? const TzZoneOffsets();
}
