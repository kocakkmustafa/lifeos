// LIFE-UX-04 — Gün Nehri salt-okunur okuma modeli (saf Dart; UI/Drift yok).
// Durum etiketleri ADR-D01 / 04-design §6 tablosuna göredir. Yeni veri
// üretilmez: yalnız rutin kayıtları ve onaylı adaylar okunur.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';

enum NehirZoom { gun, hafta, ay }

/// §6 durum tablosu. `algilandi` ve `cihazdan` v1'de veri üretmez (bekleyen
/// aday kalıcı değil; HC okuması adım B/05'te), yalnız biçim olarak vardır.
/// `atlandi` §6'da yoktur: bilinçli atlanan rutin "Planlanan" gösterilemez.
enum NehirDurum { planlanan, algilandi, onayli, gerceklesen, cihazdan, atlandi }

DateTime nehirGunu(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime nehirBugun() => nehirGunu(DateTime.now());

/// `YYYY-MM-DD` (RoutineLogs.date ile aynı biçim).
String nehirGunAnahtari(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Haftanın Pazartesi'si.
DateTime nehirHaftaBasi(DateTime d) {
  final g = nehirGunu(d);
  return DateTime(g.year, g.month, g.day - (g.weekday - 1));
}

/// Rutin durumu: tamamlama atlamayı yener (RoutineRepository.markSkipped notu).
NehirDurum nehirRutinDurumu({required bool completed, required bool skipped}) {
  if (completed) return NehirDurum.gerceklesen;
  if (skipped) return NehirDurum.atlandi;
  return NehirDurum.planlanan;
}

/// Onaylı aday durumu (§6). Ölçüm/finans kaydı → Gerçekleşen. Tarihli belge
/// (fatura/randevu/garanti): gün bugün/gelecek → Planlanan; geçmiş → Onaylı
/// ("yapıldı" denmez). Dekont/bilinmeyen → Onaylı.
NehirDurum nehirAdayDurumu(
  CaptureCandidate c, {
  required DateTime gun,
  required DateTime bugun,
}) {
  if (c.kind.requiresAmount) return NehirDurum.gerceklesen;
  if (c.kind.requiresDate) {
    return nehirGunu(gun).isBefore(nehirGunu(bugun))
        ? NehirDurum.onayli
        : NehirDurum.planlanan;
  }
  return NehirDurum.onayli;
}

/// Adayın nehirdeki günü: `date`, yoksa onay anının yerel günü.
DateTime? nehirAdayGunu(CaptureCandidate c) {
  final d = c.date ?? c.provenance.confirmedAt?.toLocal();
  return d == null ? null : nehirGunu(d);
}

class NehirSatir {
  const NehirSatir({
    required this.id,
    required this.baslik,
    required this.durum,
    this.rutinId,
    this.kaynak,
    this.ayrinti,
    this.aday,
    this.saatDk,
  });

  final String id;
  final String baslik;
  final NehirDurum durum;

  /// Yalnız rutin satırı: Tamamla/Atla bu kimliğe yazar.
  final String? rutinId;

  /// Yalnız aday satırı: kaynak etiketi için.
  final CaptureSource? kaynak;
  final String? ayrinti;

  /// Yalnız aday satırı: ayrıntı sayfası için onaylı aday.
  final CaptureCandidate? aday;

  /// Gün başından dakika (0..1439). Yalnız saat taşıyan kaynak doldurur;
  /// saat UYDURULMAZ (aday saati saklanmıyor; rutin hatırlatma saati
  /// doğrulanmadı) → null = "Gün içi".
  final int? saatDk;

  bool get rutinMi => rutinId != null;
  bool get saatliMi => saatDk != null;
}

/// LIFE-UX-05a — Gün Nehri SALT-OKUNUR okuma modeli (W1/W11). Yazma yok.
/// Eksen: Geçmiş (saatli, şimdiden önce) → Şimdi → Sonraki saatliler →
/// Gün içi (saatsiz) → Gün sonu (UI) → Gelecek (yarın sayısı).
class NehirOkumaModeli {
  const NehirOkumaModeli({
    required this.gun,
    required this.bugunMu,
    required this.gecmis,
    required this.sonraki,
    required this.gunIci,
    required this.yarinSayisi,
    this.simdiDk,
  });

  final DateTime gun;
  final bool bugunMu;

  /// Seçili gün bugünse şimdinin dakikası; değilse null (Şimdi çizgisi yok).
  final int? simdiDk;

  /// Saatli satırlar, şimdiden önce (zaman sıralı). Bugün değilse hepsi.
  final List<NehirSatir> gecmis;

  /// Saatli satırlar, şimdiden sonra (yalnız bugün).
  final List<NehirSatir> sonraki;

  /// Saatsiz satırlar.
  final List<NehirSatir> gunIci;

  /// Ertesi günün satır sayısı (yalnız bugün için anlamlı).
  final int yarinSayisi;

  bool get bos => gecmis.isEmpty && sonraki.isEmpty && gunIci.isEmpty;
  int get toplam => gecmis.length + sonraki.length + gunIci.length;

  factory NehirOkumaModeli.olustur({
    required NehirIndeks indeks,
    required DateTime gun,
    required DateTime simdi,
  }) {
    final g = nehirGunu(gun);
    final bugun = nehirGunu(simdi);
    final bugunMu = g == bugun;
    final tum = indeks.satirlar(g, bugun);
    final saatli = tum.where((r) => r.saatliMi).toList()
      ..sort((a, b) => a.saatDk!.compareTo(b.saatDk!));
    final simdiDk = bugunMu ? simdi.hour * 60 + simdi.minute : null;
    final yarin = DateTime(g.year, g.month, g.day + 1);
    return NehirOkumaModeli(
      gun: g,
      bugunMu: bugunMu,
      simdiDk: simdiDk,
      gecmis: [
        for (final r in saatli)
          if (simdiDk == null || r.saatDk! <= simdiDk) r,
      ],
      sonraki: [
        for (final r in saatli)
          if (simdiDk != null && r.saatDk! > simdiDk) r,
      ],
      gunIci: tum.where((r) => !r.saatliMi).toList(),
      yarinSayisi: bugunMu ? indeks.satirlar(yarin, bugun).length : 0,
    );
  }
}

/// Okuma indeksi: aktif rutinler + rutin günlükleri + onaylı adaylar.
class NehirIndeks {
  const NehirIndeks({
    this.rutinler = const [],
    this.tamamlanan = const {},
    this.atlanan = const {},
    this.adaylar = const [],
    this.ekSatirlar = const {},
  });

  final List<Routine> rutinler;

  /// gün anahtarı → tamamlanan rutin kimlikleri.
  final Map<String, Set<String>> tamamlanan;

  /// gün anahtarı → atlanan rutin kimlikleri.
  final Map<String, Set<String>> atlanan;

  /// Yalnız onaylı adaylar.
  final List<CaptureCandidate> adaylar;

  /// gün anahtarı → saat taşıyan ek satırlar (ör. cihaz okuması). v1'de
  /// üretici YOK (HC okuması 05'in sonraki dilimi); biçim hazırdır.
  final Map<String, List<NehirSatir>> ekSatirlar;

  List<CaptureCandidate> _adaylarGun(DateTime gun) {
    final g = nehirGunu(gun);
    return adaylar.where((c) => nehirAdayGunu(c) == g).toList();
  }

  /// [gun] için saat taşıyan ek satırlarla yeni indeks (okuma; kaynak değişmez).
  NehirIndeks ekliGun(DateTime gun, List<NehirSatir> ek) => NehirIndeks(
    rutinler: rutinler,
    tamamlanan: tamamlanan,
    atlanan: atlanan,
    adaylar: adaylar,
    ekSatirlar: {
      ...ekSatirlar,
      nehirGunAnahtari(gun): [...?ekSatirlar[nehirGunAnahtari(gun)], ...ek],
    },
  );

  /// Gün özeti sayıları (salt-okunur): (tamamlanan rutin, toplam rutin,
  /// onaylı kayıt sayısı).
  (int, int, int) ozet(DateTime gun) {
    final key = nehirGunAnahtari(gun);
    final done = tamamlanan[key] ?? const <String>{};
    return (
      rutinler.where((r) => done.contains(r.id)).length,
      rutinler.length,
      _adaylarGun(gun).length,
    );
  }

  /// Seçili günün satırları. Saat yalnız [ekSatirlar]'da vardır; geri kalan
  /// "Gün içi" (saat uydurulmaz).
  List<NehirSatir> satirlar(DateTime gun, DateTime bugun) {
    final key = nehirGunAnahtari(gun);
    final done = tamamlanan[key] ?? const <String>{};
    final skipped = atlanan[key] ?? const <String>{};
    return [
      ...?ekSatirlar[key],
      for (final r in rutinler)
        NehirSatir(
          id: 'rutin:${r.id}',
          baslik: r.name,
          rutinId: r.id,
          durum: nehirRutinDurumu(
            completed: done.contains(r.id),
            skipped: skipped.contains(r.id),
          ),
        ),
      for (final (c, sira) in nehirAdaySiralari(_adaylarGun(gun)))
        NehirSatir(
          id: nehirAdayKimligi(c, sira),
          baslik: c.raw.trim().isEmpty ? c.kind.name : c.raw.trim(),
          durum: nehirAdayDurumu(c, gun: gun, bugun: bugun),
          kaynak: c.provenance.source,
          aday: c,
        ),
    ];
  }

  /// Hafta/ay hücresi sayısı: o gün tamamlanan rutinler + onaylı adaylar.
  /// Planlanan rutinler sayılmaz (sıklık/gün kuralı doğrulanmadı).
  int kayitSayisi(DateTime gun) {
    final key = nehirGunAnahtari(gun);
    return (tamamlanan[key]?.length ?? 0) + _adaylarGun(gun).length;
  }
}

/// Aday satır kimliği: (tür, parmak izi, oluşturma µs) üçlüsü + özdeşler
/// arasındaki [sira]. İlk özdeş eski biçimi korur (`sira == 0` → ek yok).
///
/// Sınır: kalıcı kaynak kimliği domain'de yok (`CaptureCandidate` Drift satır
/// id'sini taşımıyor). Id yalnız özdeş üçlü içinde, kaynak sırasındaki n-inci
/// olma sırasına bağlıdır; özdeşlerden biri silinir/düzeltilirse kalan `#1`
/// id'si `#0` biçimine (ekesiz) dönebilir. Kalıcı kimlik gerekirse ayrı iş:
/// domain'e id taşımak şema/eşleme kapsamındadır.
String nehirAdayKimligi(CaptureCandidate c, int sira) =>
    'aday:${c.kind.name}:${c.fingerprint}:'
    '${c.provenance.createdAt.microsecondsSinceEpoch}'
    '${sira == 0 ? '' : '#$sira'}';

/// Her adaya, kaynak sırasında yalnız kendisiyle özdeş (aynı tür, parmak izi,
/// oluşturma µs) adaylar arasındaki sıra numarasını eşler. Deterministik;
/// farklı adaylar birbirinin kimliğini kaydırmaz. Liste indeksi değildir.
Iterable<(CaptureCandidate, int)> nehirAdaySiralari(
  List<CaptureCandidate> adaylar,
) sync* {
  final sayac = <String, int>{};
  for (final c in adaylar) {
    final taban = nehirAdayKimligi(c, 0);
    final sira = sayac[taban] ?? 0;
    sayac[taban] = sira + 1;
    yield (c, sira);
  }
}
