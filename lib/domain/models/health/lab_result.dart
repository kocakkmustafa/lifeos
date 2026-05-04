/// A single blood lab analyte reading. References a marker definition from
/// `lib/core/libraries/lab_reference_ranges_library.dart` via [markerId].
///
/// Pure domain entity — no storage layer dependencies. Persistence is handled
/// by `LabResultsRepository` via Hive Map storage.
class LabResult {
  /// Stable UUID for this single reading.
  final String id;

  /// Date the blood was drawn (not the day it was entered).
  final DateTime sampleDate;

  /// Marker definition id — must match an entry in `kLabReferenceRanges`.
  /// Custom markers (not in library) are allowed; status will be null.
  final String markerId;

  /// Measured value in [unit].
  final double value;

  /// Unit as reported by the lab (e.g. "mg/dL", "mIU/L"). May differ from
  /// the library's canonical unit; conversion is the consumer's responsibility.
  final String unit;

  /// Lab-provided lower reference bound (optional). Captured at entry so the
  /// historical view reflects what the lab actually printed.
  final double? labRefLow;

  /// Lab-provided upper reference bound (optional).
  final double? labRefHigh;

  /// Cached status string (e.g. "normal", "high"). Computed at entry time
  /// using the user's age/sex against `kLabReferenceRanges`. Null when no
  /// matching band or when the marker is custom.
  final String? status;

  /// Optional grouping — points to a `LabPanel.id` if this reading is part
  /// of a multi-marker draw (e.g. lipid panel from one blood sample).
  final String? panelId;

  /// Free-text lab name (e.g. "Acıbadem Lab", "LabCorp", "Quest").
  final String? labName;

  /// User notes — symptoms, fasting status, medication, etc.
  final String? notes;

  /// Local file path to a PDF/image of the lab report (optional).
  final String? attachmentPath;

  /// Device that created this entry — used for sync conflict resolution.
  final String deviceId;

  final DateTime createdAt;
  final DateTime updatedAt;

  const LabResult({
    required this.id,
    required this.sampleDate,
    required this.markerId,
    required this.value,
    required this.unit,
    this.labRefLow,
    this.labRefHigh,
    this.status,
    this.panelId,
    this.labName,
    this.notes,
    this.attachmentPath,
    required this.deviceId,
    required this.createdAt,
    required this.updatedAt,
  });

  LabResult copyWith({
    String? id,
    DateTime? sampleDate,
    String? markerId,
    double? value,
    String? unit,
    double? labRefLow,
    double? labRefHigh,
    String? status,
    String? panelId,
    String? labName,
    String? notes,
    String? attachmentPath,
    String? deviceId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LabResult(
      id: id ?? this.id,
      sampleDate: sampleDate ?? this.sampleDate,
      markerId: markerId ?? this.markerId,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      labRefLow: labRefLow ?? this.labRefLow,
      labRefHigh: labRefHigh ?? this.labRefHigh,
      status: status ?? this.status,
      panelId: panelId ?? this.panelId,
      labName: labName ?? this.labName,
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
        'markerId': markerId,
        'value': value,
        'unit': unit,
        if (labRefLow != null) 'labRefLow': labRefLow,
        if (labRefHigh != null) 'labRefHigh': labRefHigh,
        if (status != null) 'status': status,
        if (panelId != null) 'panelId': panelId,
        if (labName != null) 'labName': labName,
        if (notes != null) 'notes': notes,
        if (attachmentPath != null) 'attachmentPath': attachmentPath,
        'deviceId': deviceId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static LabResult fromMap(Map<String, dynamic> m) => LabResult(
        id: m['id'] as String,
        sampleDate: DateTime.parse(m['sampleDate'] as String),
        markerId: m['markerId'] as String,
        value: (m['value'] as num).toDouble(),
        unit: m['unit'] as String,
        labRefLow: (m['labRefLow'] as num?)?.toDouble(),
        labRefHigh: (m['labRefHigh'] as num?)?.toDouble(),
        status: m['status'] as String?,
        panelId: m['panelId'] as String?,
        labName: m['labName'] as String?,
        notes: m['notes'] as String?,
        attachmentPath: m['attachmentPath'] as String?,
        deviceId: m['deviceId'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
        updatedAt: DateTime.parse(m['updatedAt'] as String),
      );
}
