// LIFE-UX-04 adım B — Anlat/Sor aday akışı (yerel, deterministik; AI/ağ YOK).
// Aday üretimi `parseCaptureCandidates` ile yapılır. Bekleyen adaylar yalnız
// oturum içidir (kalıcı bekleyen-aday şeması ADR-D02 kararıdır); kalıcı yazım
// yalnız kullanıcı onayından sonra, `canPersist` + depo çift-yazma kapısıyla.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

enum NehirUyari { yok, ikiz, yazimHatasi }

class NehirBekleyen {
  const NehirBekleyen({
    required this.id,
    required this.aday,
    this.uyari = NehirUyari.yok,
  });
  final int id;
  final CaptureCandidate aday;
  final NehirUyari uyari;

  NehirBekleyen kopya({CaptureCandidate? aday, NehirUyari? uyari}) =>
      NehirBekleyen(
        id: id,
        aday: aday ?? this.aday,
        uyari: uyari ?? this.uyari,
      );
}

class NehirBekleyenler extends Notifier<List<NehirBekleyen>> {
  int _sayac = 0;

  @override
  List<NehirBekleyen> build() => const [];

  /// Serbest metni adaylara çevirir; döndürdüğü sayı eklenen aday sayısıdır.
  /// Tanınmayan (`unknown`) parçalar aday yapılmaz: uydurma satır yok.
  int anlat(String metin, {DateTime? simdi, bool gunOnce = true}) {
    final girdi = metin.trim();
    if (girdi.isEmpty) return 0;
    final adaylar = parseCaptureCandidates(
      girdi,
      now: simdi ?? DateTime.now(),
      dayFirst: gunOnce,
    ).where((c) => c.kind != CandidateKind.unknown);
    final yeni = [
      for (final c in adaylar) NehirBekleyen(id: ++_sayac, aday: c),
    ];
    state = [...state, ...yeni];
    return yeni.length;
  }

  void _degistir(int id, NehirBekleyen? Function(NehirBekleyen) f) {
    final yeni = <NehirBekleyen>[];
    for (final b in state) {
      if (b.id != id) {
        yeni.add(b);
        continue;
      }
      final d = f(b);
      if (d != null) yeni.add(d);
    }
    state = yeni;
  }

  void reddet(int id) => _degistir(id, (_) => null);

  /// Kullanıcı düzeltmesi: izi tutar, onayı sıfırlar (yeniden onay gerekir).
  void duzelt(int id, {double? tutar, DateTime? tarih}) => _degistir(
    id,
    (b) => b.kopya(
      aday: b.aday.edited(amount: tutar, date: tarih, at: DateTime.now()),
      uyari: NehirUyari.yok,
    ),
  );

  /// Onayla + yaz. Başarıda aday listeden çıkar ve nehir yenilenir; ikiz ya da
  /// yazım hatasında aday listede kalır, uyarı alır. Eksik alanda (tarih yok
  /// vb.) hiçbir şey yazılmaz: `false`.
  Future<bool> onayla(int id, {bool ikizeRagmen = false}) async {
    final b = state.where((x) => x.id == id).firstOrNull;
    if (b == null || b.aday.missingFields.isNotEmpty) return false;
    final onayli = b.aday.confirm(DateTime.now());
    try {
      final sonuc = await ref
          .read(captureCandidateStoreProvider)
          .write(
            onayli,
            ownerRef: currentCaptureOwnerRef(),
            allowTwin: ikizeRagmen,
          );
      switch (sonuc.outcome) {
        case CandidateWriteOutcome.written:
          reddet(id);
          ref.invalidate(nehirIndeksProvider);
          return true;
        case CandidateWriteOutcome.possibleTwin:
        case CandidateWriteOutcome.duplicateSource:
          _degistir(id, (x) => x.kopya(uyari: NehirUyari.ikiz));
        case CandidateWriteOutcome.notPersistable:
          _degistir(id, (x) => x.kopya(uyari: NehirUyari.yazimHatasi));
      }
    } on Object {
      _degistir(id, (x) => x.kopya(uyari: NehirUyari.yazimHatasi));
    }
    return false;
  }
}

final nehirBekleyenProvider =
    NotifierProvider<NehirBekleyenler, List<NehirBekleyen>>(
      NehirBekleyenler.new,
    );
