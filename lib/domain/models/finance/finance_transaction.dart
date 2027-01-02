class FinanceTransaction {
  final String id;
  final String date;
  final String type;
  final double amount;
  final String category;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// What a new entry names beside the columns of the table: the holding it
  /// was told for. Only the writer of a new entry reads it.
  final String? targetAssetId;

  const FinanceTransaction({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.targetAssetId,
  });
}
