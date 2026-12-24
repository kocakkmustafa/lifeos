/// L2-157 — the adapters of this row; only this row writes this file
/// (requests/L2-151.md section 1). Release off: nothing runs in the app.
library;

import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

const List<SourceAdapter> adapters157 = [DayOneAdapter()];
