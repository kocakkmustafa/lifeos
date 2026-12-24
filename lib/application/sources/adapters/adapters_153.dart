/// L2-153 — the adapters of this row; only this row writes this file
/// (requests/L2-151.md section 1). Release off: nothing runs in the app.
library;

import 'package:lifeos/data/sources/health_connect_adapter.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

const List<SourceAdapter> adapters153 = [
  HealthSourceAdapter(
    sourceId: kHealthConnectSourceId,
    platform: HealthPlatform.healthConnect,
  ),
];
