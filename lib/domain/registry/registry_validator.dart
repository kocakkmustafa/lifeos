/// Saf kayıt defteri doğrulayıcısı (LIFE-101a). Rust doğrulayıcının (LIFE-203/204)
/// sözleşme eşidir; şema JSON dosyası sonraki dilimdedir.
///
/// Saat enjekte edilir ([now]); I/O, Flutter, Drift, Hive yok.
library;

import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

enum RegistryViolation {
  invalidId,
  emptyOwnerRef,
  unknownKind,
  unknownKindVersion,
  invalidRevision,
  invalidTimestamp,
  recordedInFuture,
  invalidUtcOffset,
  invalidLocalDay,
  localDayMismatch,
  missingPayloadField,
  wrongPayloadType,
  invalidPayload,
  invalidMoney,
  revisionNotIncrement,
  identityChanged,
}

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

class RegistryValidator {
  /// Şimdiki UTC anı (ms); `recordedAt` gelecekte olamaz denetimi için.
  final int Function() nowMs;

  const RegistryValidator({required this.nowMs});

  /// Boş liste = geçerli.
  List<RegistryViolation> validate(RegistryEnvelope e) {
    final v = <RegistryViolation>[];
    if (!_uuidPattern.hasMatch(e.id)) v.add(RegistryViolation.invalidId);
    // Boş ownerRef geçersiz; sahipsiz veri açıkça `guest` yazılır.
    if (e.ownerRef.isEmpty) v.add(RegistryViolation.emptyOwnerRef);
    if (e.revision < 1) v.add(RegistryViolation.invalidRevision);

    if (e.occurredAt < 0 ||
        e.recordedAt < 0 ||
        (e.deletedAt != null && e.deletedAt! < 0)) {
      v.add(RegistryViolation.invalidTimestamp);
    }
    if (e.recordedAt > nowMs()) v.add(RegistryViolation.recordedInFuture);

    _checkLocalDay(e, v);

    if (!kKindRegistry.containsKey(e.kind)) {
      v.add(RegistryViolation.unknownKind);
    } else {
      final spec = lookupKind(e.kind, e.kindVersion);
      if (spec == null) {
        v.add(RegistryViolation.unknownKindVersion);
      } else {
        _checkPayload(e, spec, v);
      }
    }
    return v;
  }

  bool isValid(RegistryEnvelope e) => validate(e).isEmpty;

  /// Aynı kaydın önceki → sonraki sürümü: kimlik/sahip/tür sabit, revizyon +1.
  List<RegistryViolation> validateTransition(
    RegistryEnvelope previous,
    RegistryEnvelope next,
  ) {
    final v = <RegistryViolation>[];
    if (previous.id != next.id ||
        previous.ownerRef != next.ownerRef ||
        previous.kind != next.kind) {
      v.add(RegistryViolation.identityChanged);
    }
    if (next.revision != previous.revision + 1) {
      v.add(RegistryViolation.revisionNotIncrement);
    }
    return v;
  }

  void _checkLocalDay(RegistryEnvelope e, List<RegistryViolation> v) {
    if (!isValidUtcOffsetMinutes(e.utcOffsetMinutes)) {
      v.add(RegistryViolation.invalidUtcOffset);
      return;
    }
    final day = LocalDay.tryParse(e.localDay);
    if (day == null) {
      v.add(RegistryViolation.invalidLocalDay);
      return;
    }
    if (e.occurredAt < 0) return; // zaten invalidTimestamp
    if (LocalDay.fromUtc(e.occurredAt, e.utcOffsetMinutes) != day) {
      v.add(RegistryViolation.localDayMismatch);
    }
  }

  void _checkPayload(
    RegistryEnvelope e,
    KindSpec spec,
    List<RegistryViolation> v,
  ) {
    final p = e.payload;
    for (final f in spec.fields) {
      final value = p[f.name];
      if (value == null) {
        if (f.required) v.add(RegistryViolation.missingPayloadField);
        continue;
      }
      if (!_typeMatches(f.type, value)) {
        v.add(RegistryViolation.wrongPayloadType);
      }
    }
    // Şemada olmayan alan reddedilir (sıkı yük).
    for (final k in p.keys) {
      if (spec.field(k) == null) v.add(RegistryViolation.invalidPayload);
    }
    if (v.any(
      (x) =>
          x == RegistryViolation.missingPayloadField ||
          x == RegistryViolation.wrongPayloadType,
    )) {
      return; // tür bazlı kurallar tip güvenli değil
    }
    switch (e.kind) {
      case kKindMovement:
        _checkMovement(p, v);
      case kKindMeasurement:
        if (p['value'] == null && p['absent'] != true) {
          v.add(RegistryViolation.invalidPayload);
        }
        if (p['value'] != null && p['absent'] == true) {
          v.add(RegistryViolation.invalidPayload);
        }
      case kKindAsset:
        if ((p['amountMinor'] == null) != (p['currency'] == null)) {
          v.add(RegistryViolation.invalidMoney);
        } else if (p['amountMinor'] != null) {
          _checkMoney(p, v);
        }
      case kKindInference:
        final c = p['confidence']! as num;
        if (c < 0 || c > 1 || c.isNaN) v.add(RegistryViolation.invalidPayload);
    }
  }

  /// Movement: Money zorunlu; tutar > 0 (yön ayrı alan, eksi tutar yok).
  void _checkMovement(Map<String, Object?> p, List<RegistryViolation> v) {
    if (!kMovementDirections.contains(p['direction'])) {
      v.add(RegistryViolation.invalidPayload);
    }
    _checkMoney(p, v);
    if ((p['amountMinor']! as int) <= 0) v.add(RegistryViolation.invalidMoney);
  }

  void _checkMoney(Map<String, Object?> p, List<RegistryViolation> v) {
    try {
      Money.fromJson(p);
    } on MoneyException {
      v.add(RegistryViolation.invalidMoney);
    }
  }

  bool _typeMatches(PayloadFieldType t, Object value) {
    switch (t) {
      case PayloadFieldType.string:
        return value is String && value.isNotEmpty;
      case PayloadFieldType.integer:
        return value is int;
      case PayloadFieldType.number:
        return value is num && value.isFinite;
      case PayloadFieldType.boolean:
        return value is bool;
      case PayloadFieldType.stringList:
        return value is List && value.every((x) => x is String);
    }
  }
}
