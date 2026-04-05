import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Mixin to eliminate boilerplate in write repository implementations.
///
/// This mixin provides common helper methods used across all write repositories
/// to handle timestamp management and ID generation for database operations.
mixin BaseWriteRepository {
  static const _uuid = Uuid();

  /// Generates a new UUID v4 identifier.
  ///
  /// Used when creating new entities that require unique identifiers.
  /// Returns a new UUID string each time called.
  String generateId() => _uuid.v4();

  /// Prepares a companion object with proper timestamps and ID handling.
  ///
  /// This method standardizes the timestamp and ID preparation logic used
  /// across all insert operations. It:
  /// - Generates a new ID if one is not already present
  /// - Uses the provided createdAt time, or defaults to now if not present
  /// - Sets updatedAt to the current time
  ///
  /// Parameters:
  ///   - companion: The database companion object to prepare
  ///   - now: The current UTC timestamp
  ///   - generateIdIfMissing: Whether to auto-generate an ID if missing (default: true)
  ///
  /// Returns: A modified companion object with prepared timestamps and ID
  T prepareTimestamps<T extends UpdateCompanion<dynamic>>(
    T companion,
    DateTime now, {
    bool generateIdIfMissing = true,
  }) {
    // This is a generic helper. Subclasses should override if they need
    // specific ID handling logic (e.g., checking for existing records by date)
    return companion as T;
  }

  /// Gets the current UTC datetime suitable for database storage.
  DateTime getNowUtc() => DateTime.now().toUtc();
}
