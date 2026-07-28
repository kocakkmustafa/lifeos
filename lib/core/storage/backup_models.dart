enum RestoreMode { replace, merge }

class BackupPreview {
  final int schemaVersion;
  final String exportedAt;
  final String? appVersion;
  final String? platform;
  final String? deviceId;
  final int categoriesCount;
  final int entriesCount;
  final int plansCount;

  /// v2 L-089: legacy "not" kavramı kalktı — yedek gerçek günlüğü taşır.
  /// Eski yedeklerin 'notes' bölümü de bu sayıya katılır (restore'da
  /// journal girdisine çevrildikleri için).
  final int journalCount;
  final int invalidCount;

  const BackupPreview({
    required this.schemaVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.platform,
    required this.deviceId,
    required this.categoriesCount,
    required this.entriesCount,
    required this.plansCount,
    required this.journalCount,
    required this.invalidCount,
  });
}
