// LIFE-UX-04 adım B / LIFE-UX-05d — onay bekleyen taslaklar ("Algılandı").
// LIFE-UX-05d (ADR-D02): taslaklar KALICIDIR (`pending_capture_drafts`);
// uygulama kapanınca düşmez, ama KAYIT DEĞİLDİR: onaylanana kadar hiçbir özet,
// sorgu ya da bakiye bunu okumaz. Onay/ret taslak satırını siler.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/features/nehir/nehir_abonelik.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';

/// Kullanıcı bir gün söyledi ama hangi gün olduğu belli değil. İz adayın
/// düzenleme geçmişinde durur (taslakla birlikte kalıcıdır); onayda silinir.
const kNehirGunSor = 'day_ask';

/// Ölçüm/finans adaylarına metnin söylediği günü yazar; çözülemeyen gün
/// [kNehirGunSor] ile işaretlenir ve kartta sorulur. "bugün" ekranda seçili
/// gündür (değişmedi). Belge adayları aynen kalır.
///
/// Kayıt seçili güne yazılır (ADR-D01). Seçili gün [bugun] iken metindeki
/// geçmiş gün geçerlidir; seçili gün başkayken metin üçüncü bir gün söylüyorsa
/// sessizce seçim yapılmaz, gün sorulur.
List<CaptureCandidate> nehirGunleri(
  List<CaptureCandidate> adaylar, {
  required DateTime seciliGun,
  required DateTime bugun,
  String? languageCode,
  required CaptureDayReader dayOf,
}) {
  final secili = nehirGunu(seciliGun);
  final okunan = resolveCaptureDays([
    for (final c in adaylar)
      (
        raw: c.raw,
        record: c.kind != CandidateKind.unknown && !c.kind.isDocument,
        document: c.kind.isDocument,
        ahead: c.kind.looksAhead,
        sleep: c.kind == CandidateKind.sleep,
      ),
  ], dayOf: dayOf);
  final gunler = [
    for (final g in okunan)
      if (g.date != null && secili != nehirGunu(bugun) && g.date != secili)
        (date: null, ask: true, named: true)
      else
        g,
  ];
  return [
    for (final (i, c) in adaylar.indexed)
      if (gunler[i].date == null && !gunler[i].ask)
        c
      else
        CaptureCandidate(
          kind: c.kind,
          raw: c.raw,
          amount: c.amount,
          unit: c.unit,
          date: gunler[i].date,
          provenance: SourceProvenance(
            source: c.provenance.source,
            sourceRef: c.provenance.sourceRef,
            createdAt: c.provenance.createdAt,
            // Gün okundu ya da soruluyor; geriye yalnız miktarın güveni kalır.
            confidence: captureAmountSure(c, languageCode: languageCode)
                ? 1
                : c.provenance.confidence,
            editHistory: [
              if (gunler[i].ask)
                EditRecord(
                  at: c.provenance.createdAt,
                  field: kNehirGunSor,
                  from: null,
                  to: null,
                ),
            ],
          ),
        ),
  ];
}

class NehirTaslak {
  const NehirTaslak({
    required this.id,
    required this.metin,
    required this.aday,
    required this.varsayilanGun,
    this.kontrolEdildi = false,
    this.ikizBekliyor = false,
    this.mesaj,
    this.kaliciId,
  });

  /// Oturum içi sıra numarası (satır anahtarı); kalıcı kimlik DEĞİLDİR.
  final int id;

  /// Kalıcı satır kimliği (uuid); null = yalnız bellekte (kalıcı depo yok).
  final String? kaliciId;

  /// Kullanıcının yazdığı metin.
  final String metin;

  /// Onaysız aday (status pending).
  final CaptureCandidate aday;

  /// Taslak oluştuğunda seçili olan gün; yalnız ölçüm/finans için öneri.
  final DateTime varsayilanGun;
  final bool kontrolEdildi;

  /// `possibleTwin`: yazılmadı, kullanıcı "yine de ekle" diyebilir.
  final bool ikizBekliyor;

  /// Son yazım denemesinin kullanıcıya gösterilen sonucu (yazılmadıysa).
  final String? mesaj;

  /// Söylenen gün çözülemedi; kullanıcı seçene kadar onaylanamaz.
  bool get gunSorulur =>
      aday.date == null &&
      aday.provenance.editHistory.any((e) => e.field == kNehirGunSor);

  /// Kayıt günü: tarihli belge → adayın tarihi (yoksa null = sorulur);
  /// ölçüm/finans → adayın tarihi ya da önerilen seçili gün (gün hiç
  /// söylenmediyse).
  DateTime? get yazimGunu {
    final d = aday.date;
    if (d != null) return nehirGunu(d);
    return aday.kind.requiresDate || gunSorulur ? null : varsayilanGun;
  }

  bool get tarihOneri =>
      aday.date == null && !aday.kind.requiresDate && !gunSorulur;

  /// Eksik alanlar (önerilen gün uygulanmış hâliyle).
  List<String> get eksikler {
    final gun = yazimGunu;
    return [..._tarihli(gun).missingFields, if (gunSorulur) 'date'];
  }

  CaptureCandidate _tarihli(DateTime? gun) {
    if (aday.date != null || gun == null) return aday;
    return CaptureCandidate(
      kind: aday.kind,
      raw: aday.raw,
      amount: aday.amount,
      unit: aday.unit,
      date: gun,
      provenance: aday.provenance,
    );
  }

  bool get dusukGuven =>
      !(aday.provenance.confidence >= CaptureCandidate.reviewThreshold);

  /// Düşük güvenli taslak: kullanıcı kontrol ettiğini işaretlemeden ya da
  /// düzeltmeden onaylanamaz (mevcut onay sheet'indeki "açıkça beyan" kuralı).
  bool get onaylanabilir =>
      eksikler.isEmpty &&
      (!dusukGuven || kontrolEdildi || _duzeltmeler.isNotEmpty);

  /// Kullanıcının düzeltmeleri (gün sorusu izi hariç).
  List<EditRecord> get _duzeltmeler => [
    for (final e in aday.provenance.editHistory)
      if (e.field != kNehirGunSor && !kNehirAbonelikIzleri.contains(e.field)) e,
  ];

  /// Yazılacak onaylı aday; onaylanamazsa null. Tarihi seçili güne öneri
  /// olarak bağlama yalnız burada, onay ANINDA olur.
  CaptureCandidate? onayAdayi(DateTime at) {
    if (!onaylanabilir) return null;
    final c = _tarihli(yazimGunu);
    return CaptureCandidate(
      kind: c.kind,
      raw: c.raw,
      amount: c.amount,
      unit: c.unit,
      date: c.date,
      status: c.status,
      provenance: c.provenance.copyWith(editHistory: _duzeltmeler),
    ).confirm(at);
  }

  NehirTaslak kopya({
    CaptureCandidate? aday,
    bool? kontrolEdildi,
    bool? ikizBekliyor,
    String? mesaj,
    bool mesajiSil = false,
  }) => NehirTaslak(
    id: id,
    metin: metin,
    aday: aday ?? this.aday,
    varsayilanGun: varsayilanGun,
    kontrolEdildi: kontrolEdildi ?? this.kontrolEdildi,
    ikizBekliyor: ikizBekliyor ?? this.ikizBekliyor,
    mesaj: mesajiSil ? null : (mesaj ?? this.mesaj),
    kaliciId: kaliciId,
  );

  PendingDraftRecord? get kalici {
    final k = kaliciId;
    if (k == null) return null;
    return PendingDraftRecord(
      id: k,
      sourceText: metin,
      candidate: aday,
      defaultDay: varsayilanGun,
      checked: kontrolEdildi,
      twinWaiting: ikizBekliyor,
    );
  }
}

class NehirBekleyen extends Notifier<List<NehirTaslak>> {
  int _sayac = 0;

  /// Her kurulumda artar: yükleme sürerken sahip/dönem değişirse eski
  /// yüklemenin sonucu atılır (başka hesabın taslağı sızmaz).
  int _nesil = 0;

  /// Bu nesilde silinen kalıcı kimlikler: süren yükleme onları geri getirmez.
  final _silinen = <String>{};
  static const _uuid = Uuid();

  @override
  List<NehirTaslak> build() {
    // Hesap/sahip değişince yeniden kurulur ve yeni sahibin taslakları yüklenir.
    ref.watch(financeOwnerEpochProvider);
    _nesil++;
    _silinen.clear();
    unawaited(yukle());
    return const [];
  }

  String? _sahip() {
    try {
      return currentCaptureOwnerRef();
    } on Object {
      return null;
    }
  }

  /// Kalıcı depodaki taslakları, bu arada eklenenlerin ÖNÜNE koyar (aynı
  /// kalıcı kimlik iki kez girmez). Depo okunamazsa oturum içi liste korunur.
  Future<void> yukle() async {
    final sahip = _sahip();
    if (sahip == null) return;
    final nesil = _nesil;
    final List<PendingDraftRecord> kayitlar;
    try {
      kayitlar = await ref
          .read(pendingDraftStoreProvider)
          .load(ownerRef: sahip);
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[nehir] bekleyen taslaklar okunamadı: $e');
      return;
    }
    // Bu arada sahip/dönem değiştiyse ya da kapandıysa sonuç atılır.
    if (!ref.mounted || nesil != _nesil || sahip != _sahip()) return;
    final mevcut = {for (final t in state) ?t.kaliciId};
    final yuklenen = [
      for (final k in kayitlar)
        if (!mevcut.contains(k.id) && !_silinen.contains(k.id))
          NehirTaslak(
            id: ++_sayac,
            metin: k.sourceText,
            aday: k.candidate,
            varsayilanGun: k.defaultDay,
            kontrolEdildi: k.checked,
            ikizBekliyor: k.twinWaiting,
            kaliciId: k.id,
          ),
    ];
    if (yuklenen.isEmpty) return;
    state = [...yuklenen, ...state];
  }

  /// Yazım başarısızsa taslak oturumda yaşamaya devam eder; yalnız kalıcılık
  /// kaybolur (hiçbir kayıt yazılmaz/silinmez, kullanıcıya yanlış vaat yok:
  /// taslak zaten kayıt sayılmaz).
  void _yaz(NehirTaslak t) {
    final k = t.kalici;
    final sahip = _sahip();
    if (k == null || sahip == null) return;
    unawaited(
      _guvenli(
        'yazılamadı',
        () => ref.read(pendingDraftStoreProvider).save(k, ownerRef: sahip),
      ),
    );
  }

  void _sil(NehirTaslak t) {
    final k = t.kaliciId;
    final sahip = _sahip();
    if (k == null) return;
    _silinen.add(k);
    if (sahip == null) return;
    unawaited(
      _guvenli(
        'silinemedi',
        () => ref.read(pendingDraftStoreProvider).remove(k, ownerRef: sahip),
      ),
    );
  }

  /// Depo hatası (senkron ya da eşzamansız) arayüzü düşürmez.
  Future<void> _guvenli(String ne, Future<void> Function() islem) async {
    try {
      await islem();
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[nehir] taslak $ne: $e');
    }
  }

  /// Anlaşılan (unknown olmayan) adayları taslak yapar; eklenen sayısı döner.
  int ekle(String metin, List<CaptureCandidate> adaylar, DateTime seciliGun) {
    final yeni = [
      for (final c in adaylar)
        if (c.kind != CandidateKind.unknown)
          NehirTaslak(
            id: ++_sayac,
            metin: metin,
            aday: c,
            varsayilanGun: nehirGunu(seciliGun),
            kaliciId: _uuid.v4(),
          ),
    ];
    state = [...state, ...yeni];
    yeni.forEach(_yaz);
    return yeni.length;
  }

  void _guncelle(int id, NehirTaslak Function(NehirTaslak) f) {
    NehirTaslak? degisen;
    state = [
      for (final t in state)
        if (t.id == id) (degisen = f(t)) else t,
    ];
    if (degisen != null) _yaz(degisen);
  }

  void duzelt(int id, {double? tutar, DateTime? tarih}) => _guncelle(
    id,
    (t) => t.kopya(
      aday: t.aday.edited(
        amount: tutar,
        date: tarih == null ? null : nehirGunu(tarih),
        at: DateTime.now(),
      ),
      ikizBekliyor: false,
      mesajiSil: true,
    ),
  );

  void kontrol(int id, bool deger) =>
      _guncelle(id, (t) => t.kopya(kontrolEdildi: deger));

  void ikiz(int id) =>
      _guncelle(id, (t) => t.kopya(ikizBekliyor: true, mesajiSil: true));

  void mesaj(int id, String metin) =>
      _guncelle(id, (t) => t.kopya(mesaj: metin, ikizBekliyor: false));

  void kaldir(int id) {
    final gidenler = [
      for (final t in state)
        if (t.id == id) t,
    ];
    state = [
      for (final t in state)
        if (t.id != id) t,
    ];
    gidenler.forEach(_sil);
  }
}

final nehirBekleyenProvider =
    NotifierProvider<NehirBekleyen, List<NehirTaslak>>(NehirBekleyen.new);

/// Son Sor yanıtı ya da bilgi mesajı (oturum içi; kayda dönüşmez).
sealed class NehirYanit {
  const NehirYanit();
}

class NehirHafizaYaniti extends NehirYanit {
  const NehirHafizaYaniti(this.soru, this.sonuc);
  final String soru;

  final MemoryQueryResult sonuc;
}

class NehirMesajYaniti extends NehirYanit {
  const NehirMesajYaniti(this.soru, this.mesaj);
  final String soru;
  final String mesaj;
}

class NehirYanitDurumu extends Notifier<NehirYanit?> {
  /// An answer quotes records: it goes with the account it was given to.
  @override
  NehirYanit? build() {
    ref.watch(financeOwnerEpochProvider);
    return null;
  }

  /// A late answer whose river is gone is dropped.
  void koy(NehirYanit y) => _yaz(y);
  void temizle() => _yaz(null);

  void _yaz(NehirYanit? y) {
    if (ref.mounted) state = y;
  }
}

final nehirYanitProvider = NotifierProvider<NehirYanitDurumu, NehirYanit?>(
  NehirYanitDurumu.new,
  // `NehirScreen` gives each account its own.
  dependencies: const [],
);

/// Onay şeridinin açık/kapalı durumu (LIFE-UX-05c; varsayılan AÇIK: bekleyen
/// kayıt gizlenmez). Yalnız görünümdür; taslaklar kapalıyken de korunur.
class NehirSeritAcik extends Notifier<bool> {
  @override
  bool build() => true;

  void degistir() => state = !state;
}

final nehirSeritAcikProvider = NotifierProvider<NehirSeritAcik, bool>(
  NehirSeritAcik.new,
);
