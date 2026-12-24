/// L2-153 — Health Connect as a source of the strip (requests/L2-151.md
/// sections 4, 5 and 10). The same reading as Apple Health
/// ([HealthSourceAdapter]) over the port of L2-152, with Health Connect's own
/// differences:
///
/// - Access is told per type: a type allowed in the system sheet is read, a
///   refused one gives no record while the others still come (partial).
/// - A type taken back in the system settings between two reads is shown
///   revoked at the next read (`withRevoked`); its earlier records stay.
/// - Sleep apps may write a session without stages: the session counts
///   only when no asleep stage lies inside it.
/// - Only types the app already asks for in its manifest are read; no new
///   permission.
library;

import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/story/story_types.dart' show KindRelease;

const kHealthConnectSourceId = 'health_connect';

/// The Health Connect source; [port] for tests, else the bound one.
HealthSourceAdapter healthConnectAdapter({
  KindRelease release = KindRelease.off,
  DateTime Function()? now,
  HealthReadPort? port,
}) => HealthSourceAdapter(
  sourceId: kHealthConnectSourceId,
  platform: HealthPlatform.healthConnect,
  release: release,
  now: now ?? DateTime.now,
  port: port,
);
