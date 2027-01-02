import 'package:flutter/foundation.dart';

/// Counts up when records were written beside the screens: another phone's
/// came with a sync run, or an open choice was settled. Who shows records
/// reads them again (`ownedRecordsProvider`).
final ValueNotifier<int> recordArrivals = ValueNotifier<int>(0);
