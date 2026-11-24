// LIFE-UX-05d (ADR-D02) — onay bekleyen taslaklar uygulama yeniden açılınca
// kalır (yeni ProviderContainer = yeni açılış), onay/ret/kaldırma satırı siler,
// taslak kayıt sayılmaz ve depo bozulsa bile oturum içi akış çalışır.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/data/repositories/drift_pending_draft_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

final _now = DateTime(2026, 11, 9, 9);
final _gun = DateTime(2026, 11, 9);

class _BozukDepo implements PendingDraftStore {
  @override
  Future<List<PendingDraftRecord>> load({required String ownerRef}) =>
      throw StateError('okunamaz');
  @override
  Future<void> save(PendingDraftRecord draft, {required String ownerRef}) =>
      throw StateError('yazılamaz');
  @override
  Future<void> remove(String id, {required String ownerRef}) =>
      throw StateError('silinemez');
}

PendingDraftRecord _kayit(String id) => PendingDraftRecord(
  id: id,
  sourceText: 'x',
  defaultDay: _gun,
  candidate: parseCaptureCandidates('bugün markete 450 TL', now: _now).single,
);

/// İLK load() elle tamamlanana kadar bekler (sonrakiler boş döner);
/// yazım/silme sessizce geçer.
class _GecikmeliDepo implements PendingDraftStore {
  _GecikmeliDepo(this.kapi);
  final Completer<List<PendingDraftRecord>> kapi;
  bool _ilk = true;
  @override
  Future<List<PendingDraftRecord>> load({required String ownerRef}) {
    if (!_ilk) return Future.value(const []);
    _ilk = false;
    return kapi.future;
  }

  @override
  Future<void> save(
    PendingDraftRecord draft, {
    required String ownerRef,
  }) async {}
  @override
  Future<void> remove(String id, {required String ownerRef}) async {}
}

Future<void> _bosalt() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  ProviderContainer ac({PendingDraftStore? depo}) {
    final c = ProviderContainer(
      overrides: [
        pendingDraftStoreProvider.overrideWithValue(
          depo ?? DriftPendingDraftStore(db),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  List<CaptureCandidate> adaylar(String s) =>
      parseCaptureCandidates(s, now: _now);

  Future<List<NehirTaslak>> yenidenAc() async {
    final c = ac();
    c.read(nehirBekleyenProvider);
    await _bosalt();
    return c.read(nehirBekleyenProvider);
  }

  test('taslak yeniden açılışta geri gelir (alan alan aynı)', () async {
    final c1 = ac();
    c1
        .read(nehirBekleyenProvider.notifier)
        .ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
    await _bosalt();
    final onceki = c1.read(nehirBekleyenProvider).single;

    final sonra = (await yenidenAc()).single;
    expect(sonra.metin, onceki.metin);
    expect(sonra.aday.kind, onceki.aday.kind);
    expect(sonra.aday.amount, 450);
    expect(sonra.varsayilanGun, _gun);
    expect(sonra.aday.status, CandidateStatus.pending);
    expect(sonra.kaliciId, onceki.kaliciId);
    expect(sonra.kaliciId, isNotNull);
  });

  test('düzeltme, kontrol ve ikiz işareti kalıcıdır', () async {
    final c1 = ac();
    final n = c1.read(nehirBekleyenProvider.notifier);
    n.ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
    final id = c1.read(nehirBekleyenProvider).single.id;
    n.duzelt(id, tutar: 480);
    n.kontrol(id, true);
    n.ikiz(id);
    await _bosalt();

    final t = (await yenidenAc()).single;
    expect(t.aday.amount, 480);
    expect(t.aday.provenance.editHistory, isNotEmpty);
    expect(t.kontrolEdildi, isTrue);
    expect(t.ikizBekliyor, isTrue);
  });

  test('kaldır (onay/ret) satırı siler; geri gelmez', () async {
    final c1 = ac();
    final n = c1.read(nehirBekleyenProvider.notifier);
    n.ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
    await _bosalt();
    n.kaldir(c1.read(nehirBekleyenProvider).single.id);
    await _bosalt();
    expect(c1.read(nehirBekleyenProvider), isEmpty);
    expect(await yenidenAc(), isEmpty);
  });

  test('taslak KAYIT DEĞİLDİR: onaylı depoda hiçbir iz yok', () async {
    final c1 = ac();
    c1
        .read(nehirBekleyenProvider.notifier)
        .ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
    await _bosalt();
    await yenidenAc();
    expect(
      await DriftCaptureCandidateStore(
        db,
      ).confirmedFor(currentCaptureOwnerRef()),
      isEmpty,
    );
  });

  test(
    'yeniden açılışta yüklenen taslak oturumdakilerin önüne gelir',
    () async {
      final c1 = ac();
      c1
          .read(nehirBekleyenProvider.notifier)
          .ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
      await _bosalt();

      final c2 = ac();
      final n2 = c2.read(nehirBekleyenProvider.notifier);
      n2.ekle('su 250', adaylar('su 250'), _gun); // yükleme bitmeden eklenir
      await _bosalt();
      final liste = c2.read(nehirBekleyenProvider);
      expect(liste.length, 2);
      expect(liste.first.aday.amount, 450); // eski taslak önde
      expect(
        liste.map((t) => t.id).toSet(),
        hasLength(2),
      ); // satır anahtarı tek
      // Aynı kalıcı kimlik iki kez girmez (tekrar yükleme).
      await n2.yukle();
      expect(c2.read(nehirBekleyenProvider).length, 2);
    },
  );

  test(
    'yükleme sürerken sahip değişirse eski sahibin taslağı sızmaz',
    () async {
      final kapi = Completer<List<PendingDraftRecord>>();
      final depo = _GecikmeliDepo(kapi);
      var sahip = 'acct:A';
      final c = ProviderContainer(
        overrides: [
          pendingDraftStoreProvider.overrideWithValue(depo),
          financeOwnerEpochProvider.overrideWith(
            (ref) => sahip == 'acct:A' ? 1 : 2,
          ),
        ],
      );
      addTearDown(c.dispose);
      c.read(nehirBekleyenProvider); // A için yükleme başladı, takıldı
      sahip = 'acct:B';
      c.invalidate(
        financeOwnerEpochProvider,
      ); // sahip dönemi değişti → yeniden kurulur
      c.read(nehirBekleyenProvider);
      kapi.complete([_kayit('a-taslagi')]); // A'nın geç gelen sonucu
      await _bosalt();
      expect(
        c.read(nehirBekleyenProvider).where((t) => t.kaliciId == 'a-taslagi'),
        isEmpty,
      );
    },
  );

  test('silinen taslak süren yüklemeyle geri gelmez', () async {
    final kapi = Completer<List<PendingDraftRecord>>();
    final c = ProviderContainer(
      overrides: [
        pendingDraftStoreProvider.overrideWithValue(_GecikmeliDepo(kapi)),
      ],
    );
    addTearDown(c.dispose);
    final n = c.read(nehirBekleyenProvider.notifier); // yükleme takıldı
    n.ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun);
    final t = c.read(nehirBekleyenProvider).single;
    n.kaldir(t.id);
    kapi.complete([_kayit(t.kaliciId!)]); // yükleme X'i hâlâ görüyor
    await _bosalt();
    expect(c.read(nehirBekleyenProvider), isEmpty);
  });

  test('depo bozuksa oturum içi akış çalışır, hata fırlamaz', () async {
    final c = ac(depo: _BozukDepo());
    final n = c.read(nehirBekleyenProvider.notifier);
    await _bosalt();
    expect(
      n.ekle('bugün markete 450 TL', adaylar('bugün markete 450 TL'), _gun),
      1,
    );
    final id = c.read(nehirBekleyenProvider).single.id;
    n.kontrol(id, true);
    await _bosalt();
    expect(c.read(nehirBekleyenProvider).single.kontrolEdildi, isTrue);
    n.kaldir(id);
    await _bosalt();
    expect(c.read(nehirBekleyenProvider), isEmpty);
  });
}
