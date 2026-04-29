import 'package:drift/drift.dart';

/// Computes the foreign-key dependency graph for a set of Drift tables
/// and provides a topological sort for FK-safe copy ordering.
///
/// Parents are always copied before children.
class FkDependencyGraph {
  /// Build a DAG from the Drift table list.
  /// Returns tables in topological order (parents first).
  ///
  /// Throws [StateError] if a cycle is detected.
  static List<TableInfo> topoSort(Iterable<TableInfo> tables) {
    // 1. Build adjacency: child → set of parent table names
    final tableByName = <String, TableInfo>{};
    final parentEdges = <String, Set<String>>{}; // child → {parents}

    for (final table in tables) {
      final name = table.actualTableName;
      tableByName[name] = table;
      parentEdges.putIfAbsent(name, () => <String>{});
    }

    // 2. Discover FK edges by inspecting column references
    //    Drift's GeneratedColumn has a `references` that returns a
    //    reference to the parent table. We use `$columns` to iterate.
    for (final table in tables) {
      final childName = table.actualTableName;
      for (final col in table.$columns) {
        // Drill into custom constraints to find FK references
        // Drift stores FK info in GeneratedColumn's internal state.
        // We use the table's $customConstraints or the column metadata.
        _discoverReferences(col, childName, parentEdges, tableByName);
      }
    }

    // 3. Kahn's algorithm (topological sort)
    final inDegree = <String, int>{};
    final childEdges = <String, Set<String>>{}; // parent → {children}

    for (final name in tableByName.keys) {
      inDegree[name] = 0;
      childEdges[name] = <String>{};
    }

    for (final entry in parentEdges.entries) {
      final child = entry.key;
      for (final parent in entry.value) {
        if (tableByName.containsKey(parent)) {
          inDegree[child] = (inDegree[child] ?? 0) + 1;
          childEdges[parent]!.add(child);
        }
      }
    }

    final queue = <String>[];
    for (final entry in inDegree.entries) {
      if (entry.value == 0) queue.add(entry.key);
    }

    final sorted = <String>[];
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      sorted.add(current);

      for (final child in childEdges[current]!) {
        inDegree[child] = inDegree[child]! - 1;
        if (inDegree[child] == 0) {
          queue.add(child);
        }
      }
    }

    if (sorted.length != tableByName.length) {
      final missing = tableByName.keys.toSet().difference(sorted.toSet());
      throw StateError(
        'FK dependency cycle detected involving tables: '
        '${missing.join(", ")}. '
        'Cannot determine safe copy order.',
      );
    }

    return sorted.map((name) => tableByName[name]!).toList();
  }

  /// Returns the dependency edges as a map of child → {parents}.
  /// Useful for debugging and the health panel.
  static Map<String, Set<String>> buildGraph(Iterable<TableInfo> tables) {
    final tableByName = <String, TableInfo>{};
    final parentEdges = <String, Set<String>>{};

    for (final table in tables) {
      final name = table.actualTableName;
      tableByName[name] = table;
      parentEdges.putIfAbsent(name, () => <String>{});
    }

    for (final table in tables) {
      final childName = table.actualTableName;
      for (final col in table.$columns) {
        _discoverReferences(col, childName, parentEdges, tableByName);
      }
    }

    return parentEdges;
  }

  /// Inspects a column for FK references.
  /// We use column SQL generation to find REFERENCES clauses.
  static void _discoverReferences(
    GeneratedColumn col,
    String childTable,
    Map<String, Set<String>> parentEdges,
    Map<String, TableInfo> tableByName,
  ) {
    try {
      // Use GenerationContext to extract the column's SQL constraints
      final ctx = GenerationContext(const DriftDatabaseOptions(), null);
      col.writeColumnDefinition(ctx);
      final sql = ctx.sql;

      if (sql.contains('REFERENCES')) {
        // Extract table name from "REFERENCES tablename (col)"
        final match = RegExp(r'REFERENCES\s+"?(\w+)"?\s*\(').firstMatch(sql);
        if (match != null) {
          final parentTable = match.group(1)!;
          if (tableByName.containsKey(parentTable) &&
              parentTable != childTable) {
            parentEdges[childTable]!.add(parentTable);
          }
        }
      }
    } catch (_) {
      // Column may not support writeColumnDefinition in some edge cases
    }
  }
}
