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

  bool get rutinMi => rutinId != null;
}

/// Okuma indeksi: aktif rutinler + rutin günlükleri + onaylı adaylar.
class NehirIndeks {
  const NehirIndeks({
    this.rutinler = const [],
    this.tamamlanan = const {},
    this.atlanan = const {},
    this.adaylar = const [],
  });

  final List<Routine> rutinler;

  /// gün anahtarı → tamamlanan rutin kimlikleri.
  final Map<String, Set<String>> tamamlanan;

  /// gün anahtarı → atlanan rutin kimlikleri.
  final Map<String, Set<String>> atlanan;

  /// Yalnız onaylı adaylar.
  final List<CaptureCandidate> adaylar;

  List<CaptureCandidate> _adaylarGun(DateTime gun) {
    final g = nehirGunu(gun);
    return adaylar.where((c) => nehirAdayGunu(c) == g).toList();
  }

  /// Seçili günün satırları. Saat bilgisi saklanmadığı için hepsi "Gün içi".
  List<NehirSatir> satirlar(DateTime gun, DateTime bugun) {
    final key = nehirGunAnahtari(gun);
    final done = tamamlanan[key] ?? const <String>{};
    final skipped = atlanan[key] ?? const <String>{};
    return [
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
      for (final c in _adaylarGun(gun))
        NehirSatir(
          id: 'aday:${c.kind.name}:${c.fingerprint}:${c.provenance.createdAt.microsecondsSinceEpoch}',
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
