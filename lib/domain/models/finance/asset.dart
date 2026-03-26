class Asset {
  final String id;
  final String assetName;
  final String assetType;
  final double quantity;
  final double avgPrice;
  final double? currentValueOverride;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Asset({
    required this.id,
    required this.assetName,
    required this.assetType,
    required this.quantity,
    required this.avgPrice,
    this.currentValueOverride,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
