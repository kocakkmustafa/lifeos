/// Günlükteki ters bilginin (önceki değer) şifreleme portu (LIFE-099 §0.1/§3).
/// Saf domain: şifre paketi, Drift ya da güvenli depo içe aktarılmaz; uyarlayıcı
/// data katmanındadır.
library;

import 'dart:typed_data';

import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Anahtar yok/okunamıyor: seal bu hatayı atar, commit HİÇBİR ŞEY yazmaz.
class InverseKeyUnavailableException implements Exception {
  const InverseKeyUnavailableException();

  @override
  String toString() => 'InverseKeyUnavailableException';
}

/// AAD = journalId + schemaVersion. Yanlış anahtar, yanlış AAD ya da bozuk
/// bayt: [open] her durumda TEK tür hata (FormatException) atar; ayrıntı
/// (hangisi olduğu) sızdırılmaz.
abstract interface class InverseCipher {
  Future<Uint8List> seal(
    Uint8List plain, {
    required String journalId,
    required int schemaVersion,
  });

  Future<Uint8List> open(
    Uint8List sealed, {
    required String journalId,
    required int schemaVersion,
  });
}

/// Yürütücünün taşıdığı şifre. null = şifresiz eski yol (YALNIZ testte);
/// üretim yürütücüsü (`DriftJournalExecutor.sealed`) şifreyi zorunlu kılar.
abstract interface class InverseCipherHolder {
  InverseCipher? get inverseCipher;
}

InverseCipher? inverseCipherOf(StoreExecutor ex) => ex is InverseCipherHolder
    ? (ex as InverseCipherHolder).inverseCipher
    : null;
