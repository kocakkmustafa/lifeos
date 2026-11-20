// LIFE-UX-04 adım B — oturum içi onay bekleyen taslaklar ("Algılandı").
// KALICI DEĞİL: kalıcı bekleyen-aday listesi şema ister (ADR-D02); uygulama
// kapanınca taslaklar düşer ve bu ekranda yazılıdır.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';

class NehirTaslak {
  const NehirTaslak({
    required this.id,
    required this.metin,
    required this.aday,
    required this.varsayilanGun,
    this.kontrolEdildi = false,
    this.ikizBekliyor = false,
    this.mesaj,
  });

  final int id;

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

  /// Kayıt günü: tarihli belge → adayın tarihi (yoksa null = sorulur);
  /// ölçüm/finans → adayın tarihi ya da önerilen seçili gün.
  DateTime? get yazimGunu {
    final d = aday.date;
    if (d != null) return nehirGunu(d);
    return aday.kind.requiresDate ? null : varsayilanGun;
  }

  bool get tarihOneri => aday.date == null && !aday.kind.requiresDate;

  /// Eksik alanlar (önerilen gün uygulanmış hâliyle).
  List<String> get eksikler {
    final gun = yazimGunu;
    return _tarihli(gun).missingFields;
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
      (!dusukGuven || kontrolEdildi || aday.provenance.editHistory.isNotEmpty);

  /// Yazılacak onaylı aday; onaylanamazsa null. Tarihi seçili güne öneri
  /// olarak bağlama yalnız burada, onay ANINDA olur.
  CaptureCandidate? onayAdayi(DateTime at) {
    if (!onaylanabilir) return null;
    return _tarihli(yazimGunu).confirm(at);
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
  );
}

class NehirBekleyen extends Notifier<List<NehirTaslak>> {
  int _sayac = 0;

  @override
  List<NehirTaslak> build() => const [];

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
          ),
    ];
    state = [...state, ...yeni];
    return yeni.length;
  }

  void _guncelle(int id, NehirTaslak Function(NehirTaslak) f) {
    state = [
      for (final t in state)
        if (t.id == id) f(t) else t,
    ];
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

  void kaldir(int id) => state = [
    for (final t in state)
      if (t.id != id) t,
  ];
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
  @override
  NehirYanit? build() => null;

  void koy(NehirYanit y) => state = y;
  void temizle() => state = null;
}

final nehirYanitProvider = NotifierProvider<NehirYanitDurumu, NehirYanit?>(
  NehirYanitDurumu.new,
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
