/// A grouping of [LabResult] entries that share a single blood draw.
/// Optional — single-marker entries can omit the panel and stand alone.
///
/// Pure domain entity — no storage layer dependencies.
class LabPanel {
  /// Stable UUID for this panel.
  final String id;

  /// Date the blood was drawn.
  final DateTime sampleDate;

  /// Panel category — matches `LabReferenceRange.panel` values:
  /// 'lipid', 'metabolic', 'cbc', 'thyroid', 'vitamins', 'inflammation',
  /// 'hormones', 'insulin', or 'custom' for user-defined groupings.
  final String panelType;

  /// Free-text lab name.
  final String? labName;

  /// Order ids of [LabResult] entries that belong to this panel.
  /// Order is preserved for display purposes.
  final List<String> resultIds;

  /// Free-text notes for the whole panel (e.g. "fasting 12h, post-flu").
  final String? notes;

  /// Local file path to a PDF/image of the full lab report (optional).
  final String? attachmentPath;

  final String deviceId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LabPanel({
    required this.id,
    required this.sampleDate,
    required this.panelType,
    this.labName,
    this.resultIds = const [],
    this.notes,
    this.attachmentPath,
    required this.deviceId,
    required this.createdAt,
    required this.updatedAt,
  });

  LabPanel copyWith({
    String? id,
    DateTime? sampleDate,
    String? panelType,
    String? labName,
    List<String>? resultIds,
    String? notes,
    String? attachmentPath,
    String? deviceId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LabPanel(
      id: id ?? this.id,
      sampleDate: sampleDate ?? this.sampleDate,
      panelType: panelType ?? this.panelType,
      labName: labName ?? this.labName,
      resultIds: resultIds ?? this.resultIds,
      notes: notes ?? this.notes,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'sampleDate': sampleDate.toIso8601String(),
        'panelType': panelType,
        if (labName != null) 'labName': labName,
        'resultIds': resultIds,
        if (notes != null) 'notes': notes,
        if (attachmentPath != null) 'attachmentPath': attachmentPath,
        'deviceId': deviceId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static LabPanel fromMap(Map<String, dynamic> m) => LabPanel(
        id: m['id'] as String,
        sampleDate: DateTime.parse(m['sampleDate'] as String),
        panelType: m['panelType'] as String,
        labName: m['labName'] as String?,
        resultIds: (m['resultIds'] as List?)?.cast<String>() ?? const [],
        notes: m['notes'] as String?,
        attachmentPath: m['attachmentPath'] as String?,
        deviceId: m['deviceId'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
        updatedAt: DateTime.parse(m['updatedAt'] as String),
      );
}
