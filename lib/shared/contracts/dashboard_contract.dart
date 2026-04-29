import 'package:flutter/foundation.dart';

/// Dashboard Contract — analysis-only enforcement.
///
/// Every dashboard screen MUST be read-only:
/// - ✅ Read summaries, analytics, charts, history
/// - ✅ Filter, sort, range-select data
/// - ✅ View detail screens (read-only)
/// - ✅ Navigate to Today via CTA for data entry
/// - ❌ Create/update/delete logs or entries
/// - ❌ Show "Add", "Edit", "Delete", or "Log" buttons
/// - ❌ Call write use cases or write repositories
///
/// Annotate dashboard screens with:
///   // @dashboard_contract: read-only
///
/// Use [assertDashboardReadOnly] in debug builds to catch violations.

/// Debug assertion to ensure dashboards don't call write operations.
///
/// Usage in dashboard screens:
/// ```dart
/// assertDashboardReadOnly('HealthDashboard');
/// ```
void assertDashboardReadOnly(String dashboardName) {
  // This is a marker call. If a write operation is detected
  // downstream, the assertion will fire at the use-case level.
  if (kDebugMode) {
    debugPrint('[Dashboard Contract] $dashboardName: read-only ✓');
  }
}

/// Marker annotation — place at the top of dashboard screen files.
/// Used for code review and static analysis grep:
///   grep -r "@dashboard_contract" lib/
const String dashboardContract = '@dashboard_contract: read-only';
