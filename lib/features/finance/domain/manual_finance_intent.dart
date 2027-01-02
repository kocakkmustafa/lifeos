import 'dart:convert';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';

final class ManualFinanceConflict implements Exception {
  const ManualFinanceConflict();
  @override
  String toString() => 'Manual finance entry requires review';
}

/// A handle is captured synchronously, before the first IO or queued await.
/// Its ID and resolved payload never change when a save is resumed.
final class ManualFinanceIntent {
  ManualFinanceIntent.capture(this.entry, {this.durable = true})
    : scope = ScopeService.currentScope(),
      revision = BackupLifecycle.revision,
      _started = false {
    if (!entry.createdAt.isUtc || !entry.amount.isFinite) {
      throw ArgumentError(
        'New manual intent needs a finite amount and UTC time',
      );
    }
  }

  ManualFinanceIntent.reopened(this.entry, this.scope)
    : revision = BackupLifecycle.revision,
      durable = true,
      _started = true;

  static const metadataKey = '_manualFinanceV1';
  final DailyFinanceEntry entry;
  final String scope;
  final int revision;
  final bool durable;
  bool _started;

  /// One-way claim; a failed initial attempt can only resume, never recreate.
  bool claimInitialAttempt() {
    final initial = !_started;
    _started = true;
    return initial;
  }

  String get id => entry.id;
  String get payload => jsonEncode(entry.toJson());

  void checkCurrent() {
    if (BackupLifecycle.isWiping ||
        revision != BackupLifecycle.revision ||
        scope != ScopeService.currentScope()) {
      throw const BackupOperationCancelled();
    }
  }

  Map<String, dynamic> metadata(String state) => {
    'version': 1,
    'scope': scope,
    if (state == 'pending') 'payload': payload,
    'state': state,
  };

  FinanceTransaction get transaction {
    final day = entry.date;
    return FinanceTransaction(
      id: entry.id,
      date:
          '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}',
      type: entry.type,
      amount: entry.amount,
      category: entry.category ?? 'general',
      note: entry.note ?? '',
      createdAt: entry.createdAt,
      updatedAt: entry.createdAt,
      targetAssetId: entry.targetAssetId,
    );
  }

  /// A present reserved key is managed even when corrupt. Only absence of
  /// the key is legacy; unknown versions/fields never authorize REPLACE.
  static Map<dynamic, dynamic> envelope(Map<dynamic, dynamic> row) {
    final raw = row[metadataKey];
    if (!row.containsKey(metadataKey) || raw is! Map) {
      throw const ManualFinanceConflict();
    }
    final fields = raw['state'] == 'pending'
        ? const {'version', 'scope', 'state', 'payload'}
        : const {'version', 'scope', 'state'};
    if (raw.length != fields.length ||
        !fields.every(raw.containsKey) ||
        raw['version'] is! int ||
        raw['version'] != 1 ||
        raw['scope'] is! String ||
        (raw['scope'] as String).isEmpty ||
        !const {
          'pending',
          'complete',
          'cancelled',
          'superseded',
        }.contains(raw['state']) ||
        (raw['state'] == 'pending' && raw['payload'] is! String)) {
      throw const ManualFinanceConflict();
    }
    return raw;
  }

  /// Reject malformed data with a typed conflict, without a legacy fallback.
  static ManualFinanceIntent decode(Map<dynamic, dynamic> row, String scope) {
    try {
      return _decode(row, scope);
    } on FormatException {
      throw const ManualFinanceConflict();
    } on TypeError {
      throw const ManualFinanceConflict();
    } on ArgumentError {
      throw const ManualFinanceConflict();
    }
  }

  static ManualFinanceIntent _decode(Map<dynamic, dynamic> row, String scope) {
    final raw = envelope(row);
    if (raw['scope'] != scope) throw const ManualFinanceConflict();
    const businessKeys = [
      'id',
      'date',
      'type',
      'amount',
      'category',
      'targetAssetId',
      'note',
      'createdAt',
    ];
    if (!businessKeys.every(row.containsKey)) {
      throw const ManualFinanceConflict();
    }
    // The immutable snapshot is needed only while pending. Completed/inactive
    // receipts keep no hidden copy of an old amount/note after a user edit.
    final decoded = raw['state'] == 'pending'
        ? jsonDecode(raw['payload'] as String)
        : (Map<String, dynamic>.from(row)..remove(metadataKey));
    if (decoded is! Map<String, dynamic> ||
        !businessKeys.every(decoded.containsKey) ||
        decoded['id'] is! String ||
        decoded['date'] is! String ||
        decoded['type'] is! String ||
        decoded['amount'] is! num ||
        !(decoded['amount'] as num).toDouble().isFinite ||
        decoded['createdAt'] is! String ||
        (decoded['category'] != null && decoded['category'] is! String) ||
        (decoded['note'] != null && decoded['note'] is! String) ||
        (decoded['targetAssetId'] != null &&
            decoded['targetAssetId'] is! String)) {
      throw const ManualFinanceConflict();
    }
    final entry = DailyFinanceEntry.fromJson(decoded);
    if (raw['state'] == 'pending' && !entry.createdAt.isUtc) {
      throw const ManualFinanceConflict();
    }
    final intent = ManualFinanceIntent.reopened(entry, scope);
    final expectedRow = intent.entry.toJson();
    if (row['id'] != intent.id ||
        (raw['state'] == 'pending' &&
            (intent.payload != raw['payload'] ||
                businessKeys.any((key) => row[key] != expectedRow[key])))) {
      throw const ManualFinanceConflict();
    }
    return intent;
  }

  static String state(Map<dynamic, dynamic> row) =>
      (row[metadataKey] as Map)['state'] as String;

  /// Model serialization is also the whitelist: local metadata never enters
  /// the Drift projection or a DailyFinanceEntry DTO/export representation.
  static String rowPayload(Map<dynamic, dynamic> row) => jsonEncode(
    DailyFinanceEntry.fromJson(Map<String, dynamic>.from(row)).toJson(),
  );
}
