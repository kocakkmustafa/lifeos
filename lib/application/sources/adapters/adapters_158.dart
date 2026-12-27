/// L2-158 — the adapters of this row; only this row writes this file
/// (requests/L2-151.md section 1). Release off: nothing runs in the app.
library;

import 'package:lifeos/application/sources/mindsera_adapter.dart';
import 'package:lifeos/application/sources/stoic_adapter.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

const List<SourceAdapter> adapters158 = [MindseraAdapter(), StoicAdapter()];
