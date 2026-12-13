// P0 REGRESYON: "uygulamayı kapatınca anket ekranına geri dönüyor".
//
// 2026-07-25 canlı simülatör turunda reprodüke edildi: onboarding tamamlanıp
// uygulama öldürülüp yeniden açıldığında kullanıcı 1/7 anket ekranına geri
// atılıyordu — HER soğuk açılışta.
//
// KÖK NEDEN (ikiz-doğruluk): onboarding V2 ekranı bitişi YALNIZ Hive
// bayrağına (`app_meta.onboardingCompleted`) yazıyordu. Drift'teki
// `OnboardingStates.exitMode` ise 'none' kalıyordu. Açılışta
// `DatabaseBootManager` → `OnboardingRepository.normalize()` çalışıyor ve
// Hive'ı DRIFT'TEN yeniden kuruyor (`_syncHive(exitMode)`) → bayrak false'a
// düşüyor → router `/onboarding`'e yönlendiriyor.
//
// Bu dosya kapıyı Drift seviyesinde kilitler: bitiş kaydı Drift'e yazılmalı ve
// normalize() onu ASLA geri almamalı. (Ekran tarafındaki "repository'ye yaz"
// sözleşmesi `test/features/onboarding/onboarding_v2_screen_test.dart`
// içindeki tamamlama testiyle kilitlenir.)
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';

void main() {
  late AppDatabase db;
  late OnboardingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = OnboardingRepository(db);
  });

  tearDown(() => db.close());

  test('complete() bitişi Drift\'e yazar (yalnız Hive değil)', () async {
    await repo.complete();

    final state = await repo.getState();
    expect(state.exitMode, OnboardingExitMode.completed);
    expect(state.versionCompleted, greaterThan(0));
    expect(state.completedAt, isNotNull);
  });

  test('REGRESYON: complete() sonrası açılış normalize()\'i tamamlanmışlığı '
      'GERİ ALMAZ (soğuk açılışta ankete dönüş yok)', () async {
    await repo.complete();

    // Her soğuk açılışta boot manager bunu çağırıyor.
    await repo.normalize();

    final state = await repo.getState();
    expect(
      state.exitMode,
      OnboardingExitMode.completed,
      reason:
          'normalize() Hive önbelleğini Drift\'ten kurar; Drift '
          '"completed" değilse kullanıcı ankete geri atılır',
    );

    // Üst üste açılışlar da bozmamalı.
    await repo.normalize();
    await repo.normalize();
    expect((await repo.getState()).exitMode, OnboardingExitMode.completed);
  });

  test('ESKİ HATANIN AYNASI: Drift\'e yazılmadan yalnız bayrak konsaydı '
      'normalize() onu none\'a düşürürdü', () async {
    // Hiç complete() çağrılmadı — eski V2 davranışının Drift karşılığı.
    await repo.normalize();

    final state = await repo.getState();
    expect(
      state.exitMode,
      OnboardingExitMode.none,
      reason:
          'bu satır hatanın mekanizmasını belgeler: Drift boşken '
          'normalize() Hive bayrağını false\'a senkronlar',
    );
  });

  test('finishLater() tamamlanmış saymaz ama ankete zorlamaz', () async {
    await repo.finishLater();
    await repo.normalize();

    expect((await repo.getState()).exitMode, OnboardingExitMode.finishLater);
  });

  test('checkpoint() → complete() sırası tamamlanmışlıkla biter', () async {
    // Kullanıcı adımlarda ilerliyor (her adım exitMode=none yazar), sonra bitiriyor.
    await repo.checkpoint('intent');
    await repo.checkpoint('seed');
    await repo.complete();
    await repo.normalize();

    final state = await repo.getState();
    expect(state.exitMode, OnboardingExitMode.completed);
    expect(
      state.lastStep,
      isNull,
      reason: 'tamamlanınca yarım-adım izi temizlenir',
    );
  });
}
