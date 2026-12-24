/// L2-156 — the adapters of this row; only this row writes this file
/// (requests/L2-151.md section 1). Release off: nothing runs in the app.
library;

import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

const List<SourceAdapter> adapters156 = [
  DaylioAdapter(),
  LoopAdapter(),
  FuelioAdapter(),
  BankStatementAdapter(sourceId: kTableSourceId),
];
