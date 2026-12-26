// LIFE-UX-04 adım B — kayıt ayrıntısı (W12): kaynak, ham metin, güven, tarih.
//
// LIFE-UX-05c: ONAYLI BELGE adayında (fatura, randevu, garanti, dekont) "Düzelt"
// açıktır: tutar/tarih aynı satırda güncellenir, kayıt Onaylı kalır, eski değer
// düzeltme geçmişinde durur (veri kaybı yok). Ölçüm/finans türleri mevcut
// yüzeylere de yazıldığından pasiftir ve nedenini yazar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_duzeltme.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/life_format.dart';

Future<void> nehirAyrintiAc(BuildContext context, NehirSatir satir) {
  final c = satir.aday;
  if (c == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => NehirAyrintiSayfasi(satir: satir, aday: c),
  );
}

class NehirAyrintiSayfasi extends ConsumerWidget {
  const NehirAyrintiSayfasi({
    super.key,
    required this.satir,
    required this.aday,
  });
  final NehirSatir satir;
  final CaptureCandidate aday;

  Future<void> _duzelt(BuildContext context, WidgetRef ref) async {
    final c = NehirC.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // `await` sırasında sheet kapanabilir: ref/context yerine kapsayıcı ve
    // önceden okunan bağımlılıklar kullanılır.
    final container = ProviderScope.containerOf(context);
    final amender = ref.read(captureCandidateAmenderProvider);
    final ownerRef = currentCaptureOwnerRef();
    final sonuc = await showDialog<NehirDuzeltme>(
      context: context,
      builder: (_) => NehirDuzeltDialog(
        tutar: aday.amount,
        tutarDuzenlenebilir: aday.amount != null,
        baslangicTarih: nehirAdayGunu(aday) ?? nehirBugun(),
        // Gerçekleşen kayıt (fiş) gelecek güne taşınamaz; randevu/fatura/
        // garanti plandır.
        sonTarih: aday.kind.requiresDate ? null : nehirBugun(),
        not: c.amendKeepsOld,
      ),
    );
    if (sonuc == null || (sonuc.tutar == null && sonuc.tarih == null)) return;
    CandidateAmendOutcome? durum;
    try {
      final yeni = aday.amended(
        amount: sonuc.tutar,
        date: sonuc.tarih == null ? null : nehirGunu(sonuc.tarih!),
        at: DateTime.now(),
      );
      durum = await amender.amend(aday, yeni, ownerRef: ownerRef);
    } on FutureRecordDate {
      durum = CandidateAmendOutcome.futureNotAllowed;
    } on Object {
      durum = null;
    }
    if (durum == CandidateAmendOutcome.amended) {
      container.invalidate(nehirIndeksProvider);
      container.invalidate(todayPriorityCardsProvider);
      if (navigator.mounted) navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(c.amendSaved)));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            durum == CandidateAmendOutcome.futureNotAllowed
                ? c.amendFuture
                : c.amendFailed,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = NehirB.of(context);
    final s = NehirStrings.of(context);
    final p = LifePalette.of(context);
    final conf = (aday.provenance.confidence * 100).round();
    final onay = aday.provenance.confirmedAt?.toLocal();
    Widget satirMetin(String ad, String deger, {Key? key}) => Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space1),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$ad: ',
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
            TextSpan(text: deger, style: LifeType.body(context)),
          ],
        ),
        key: key,
      ),
    );
    final gun = nehirAdayGunu(aday);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          LifeTokens.space4,
          0,
          LifeTokens.space4,
          LifeTokens.space4,
        ),
        child: Column(
          key: const ValueKey('nehir-ayrinti'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(b.detailTitle, style: LifeType.sectionLabel(context)),
            const SizedBox(height: LifeTokens.space2),
            Text(satir.baslik, style: LifeType.h2(context)),
            Row(
              children: [
                Icon(
                  nehirDurumSimgesi(satir.durum),
                  size: 16,
                  color: p.inkSecondary,
                ),
                const SizedBox(width: LifeTokens.space1),
                Text(s.durumEtiketi(satir.durum)),
              ],
            ),
            const SizedBox(height: LifeTokens.space2),
            satirMetin(b.fieldKind, b.kindLabel(aday.kind)),
            if (aday.amount != null)
              satirMetin(b.fieldAmount, NehirB.amountText(aday)),
            if (gun != null) satirMetin(b.fieldDate, s.dateTitle(gun)),
            satirMetin(
              b.detailSource,
              s.kaynakEtiketi(aday.provenance.source),
              key: const ValueKey('nehir-ayrinti-kaynak'),
            ),
            satirMetin(
              b.detailRaw,
              '“${aday.raw}”',
              key: const ValueKey('nehir-ayrinti-ham'),
            ),
            if (onay != null)
              satirMetin(
                b.detailConfirmedAt,
                '${s.dateTitle(onay)} '
                '${onay.hour.toString().padLeft(2, '0')}:'
                '${onay.minute.toString().padLeft(2, '0')}',
              ),
            satirMetin(b.detailConfidence, lifePercent(conf)),
            satirMetin(
              b.detailEdits,
              aday.provenance.editHistory.isEmpty
                  ? b.detailNoEdits
                  : aday.provenance.editHistory
                        .map(
                          (e) =>
                              '${e.field}: ${e.from ?? '-'} → ${e.to ?? '-'}',
                        )
                        .join('; '),
            ),
            const SizedBox(height: LifeTokens.space2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: TextButton(
                  key: const ValueKey('nehir-ayrinti-duzelt'),
                  onPressed: aday.kind.isDocument
                      ? () => _duzelt(context, ref)
                      : null,
                  child: Text(b.fix),
                ),
              ),
            ),
            if (!aday.kind.isDocument)
              Text(
                NehirC.of(context).amendNotForKind,
                key: const ValueKey('nehir-ayrinti-sinir'),
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
          ],
        ),
      ),
    );
  }
}
