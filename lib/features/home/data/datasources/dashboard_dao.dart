import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'dashboard_dao.g.dart';

@DriftAccessor(tables: [Dashboards, DashboardWidgets])
class DashboardDao extends DatabaseAccessor<AppDatabase>
    with _$DashboardDaoMixin {
  DashboardDao(super.db);

  // ── Dashboards ──

  Future<List<Dashboard>> getDashboards(int userId) =>
      (select(dashboards)
            ..where((t) => t.userId.equals(userId) & t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();

  Future<Dashboard?> getDashboard(int id) =>
      (select(dashboards)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertDashboard(DashboardsCompanion dashboard) =>
      into(dashboards).insert(dashboard);

  Future<bool> updateDashboard(DashboardsCompanion dashboard, int id) =>
      (update(dashboards)..where((t) => t.id.equals(id)))
          .write(dashboard)
          .then((rows) => rows > 0);

  Future<int> deleteDashboard(int id) =>
      (delete(dashboards)..where((t) => t.id.equals(id))).go();

  // ── Dashboard Widgets ──

  Future<List<DashboardWidget>> getWidgets(int dashboardId) =>
      (select(dashboardWidgets)
            ..where((t) =>
                t.dashboardId.equals(dashboardId) & t.isVisible.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();

  Future<int> insertWidget(DashboardWidgetsCompanion widget) =>
      into(dashboardWidgets).insert(widget);

  Future<bool> updateWidget(DashboardWidgetsCompanion widget, int id) =>
      (update(dashboardWidgets)..where((t) => t.id.equals(id)))
          .write(widget)
          .then((rows) => rows > 0);

  Future<int> deleteWidget(int id) =>
      (delete(dashboardWidgets)..where((t) => t.id.equals(id))).go();

  Future<void> reorderWidgets(List<int> widgetIds) async {
    for (int i = 0; i < widgetIds.length; i++) {
      await (update(dashboardWidgets)
            ..where((t) => t.id.equals(widgetIds[i])))
          .write(DashboardWidgetsCompanion(
              orderIndex: Value(i)));
    }
  }
}
