import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

// LIFE-229 A · açılışı başarısız veri tabanının kapatılması.
//
// Drift `LazyDatabase.close()` açılışı başarısız örneği kapatırken önbellekli
// açılış hatasını yeniden fırlatır; sıfırlama (`closeAll`) ve sağlayıcı yok
// edilirken kapatma bu yüzden düşüyordu. `OpenFailureTolerantLazyDatabase` YALNIZ
// «hiç açılmadı ve fırlayan açıcının kendi hatası» durumunu yutar.

class _User extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;
  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

/// Açılabilen ama kapanırken hata veren yürütücü (açılmış DB'nin kapatma hatası).
class _CloseThrowsExecutor extends Fake implements QueryExecutor {
  @override
  SqlDialect get dialect => SqlDialect.sqlite;
  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async => true;
  @override
  Future<void> close() async => throw StateError('kapanış hatası (açık DB)');
}

void main() {
  test(
    'açılışı anahtar yokluğuyla başarısız olan örnek: kapatma düşmez',
    () async {
      final db = OpenFailureTolerantLazyDatabase(
        () async => throw const LocalDataKeyMissingException('sqlcipher'),
      );
      await expectLater(
        db.ensureOpen(_User()),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      await expectLater(db.close(), completes);
      await expectLater(
        db.close(),
        completes,
        reason: 'tekrar kapatma da sessiz',
      );
    },
  );

  test(
    'açılışı geçici depo hatasıyla başarısız olan örnek: kapatma düşmez',
    () async {
      final db = OpenFailureTolerantLazyDatabase(
        () async => throw StateError('depo okunamadı'),
      );
      await expectLater(db.ensureOpen(_User()), throwsA(isA<StateError>()));
      await expectLater(db.close(), completes);
    },
  );

  test('hiç açılmaya çalışılmamış örnek: kapatma düşmez', () async {
    final db = OpenFailureTolerantLazyDatabase(
      () async => throw StateError('çağrılmamalı'),
    );
    await expectLater(db.close(), completes);
  });

  test('AÇILMIŞ veri tabanının kapatma hatası YUTULMAZ', () async {
    final db = OpenFailureTolerantLazyDatabase(
      () async => _CloseThrowsExecutor(),
    );
    expect(await db.ensureOpen(_User()), isTrue);
    await expectLater(db.close(), throwsA(isA<StateError>()));
  });
}
