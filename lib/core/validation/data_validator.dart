/// Data validation guards for all write operations.
///
/// Call these BEFORE writing to DB to reject invalid data early.
/// All methods throw [ValidationException] on failure.
class DataValidator {
  const DataValidator();

  /// Validate a YYYY-MM-DD date string.
  static void date(String value, String fieldName) {
    final pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!pattern.hasMatch(value)) {
      throw ValidationException(
        '$fieldName must be YYYY-MM-DD format, got "$value"',
      );
    }
    // Verify it parses to a real date.
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw ValidationException('$fieldName is not a valid date: "$value"');
    }
  }

  /// Validate a non-negative integer.
  static void nonNegativeInt(int value, String fieldName) {
    if (value < 0) {
      throw ValidationException('$fieldName must be >= 0, got $value');
    }
  }

  /// Validate a non-negative double.
  static void nonNegativeDouble(double value, String fieldName) {
    if (value < 0) {
      throw ValidationException('$fieldName must be >= 0, got $value');
    }
  }

  /// Validate a non-empty string.
  static void nonEmpty(String value, String fieldName) {
    if (value.trim().isEmpty) {
      throw ValidationException('$fieldName must not be empty');
    }
  }

  /// Validate a percentage (0–100).
  static void percentage(double value, String fieldName) {
    if (value < 0 || value > 100) {
      throw ValidationException('$fieldName must be 0–100, got $value');
    }
  }

  // ─── Composite validators ──────────────────────────────────

  /// Validate health daily log fields.
  static void healthLog({
    required String date,
    required int calories,
    required int protein,
    required int carbs,
    required int fats,
    required int waterMl,
    required double sleepHours,
    required int cardioMinutes,
  }) {
    DataValidator.date(date, 'date');
    nonNegativeInt(calories, 'calories');
    nonNegativeInt(protein, 'protein');
    nonNegativeInt(carbs, 'carbs');
    nonNegativeInt(fats, 'fats');
    nonNegativeInt(waterMl, 'waterMl');
    nonNegativeDouble(sleepHours, 'sleepHours');
    nonNegativeInt(cardioMinutes, 'cardioMinutes');
  }

  /// Validate finance transaction fields.
  static void financeTransaction({
    required String date,
    required double amount,
    required String type,
    required String category,
  }) {
    DataValidator.date(date, 'date');
    nonNegativeDouble(amount, 'amount');
    nonEmpty(type, 'type');
    nonEmpty(category, 'category');
  }

  /// Validate education log fields.
  static void educationLog({
    required String date,
    required int minutesStudied,
  }) {
    DataValidator.date(date, 'date');
    nonNegativeInt(minutesStudied, 'minutesStudied');
  }
}

class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}
