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
  final int notesCount;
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
    required this.notesCount,
    required this.invalidCount,
  });
}
