// LIFE-UX-04 adım B — kayıt ayrıntısı (W12): kaynak, ham metin, güven, tarih.
//
// DÜZELTME YOLU BULGUSU: onaylı bir adayı sonradan düzelten yazım yolu YOK.
// `CaptureCandidateStore` yalnız write/remove/confirmedFor sunar;
// `CaptureCandidate.edited` yalnız ONAY ÖNCESİ (onay sheet'i) kullanılır;
// `/log/edit` (LogEditScreen) kategori girişlerini düzenler, aday kaydını değil.
// Bu yüzden "Düzelt" pasiftir ve nedenini yazar; uydurma yazım yoktur.
import 'package:flutter/material.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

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

class NehirAyrintiSayfasi extends StatelessWidget {
  const NehirAyrintiSayfasi({
    super.key,
    required this.satir,
    required this.aday,
  });
  final NehirSatir satir;
  final CaptureCandidate aday;

  @override
  Widget build(BuildContext context) {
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
            satirMetin(b.detailConfidence, '%$conf'),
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
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: TextButton(
                  key: const ValueKey('nehir-ayrinti-duzelt'),
                  onPressed: null,
                  child: Text(b.fix),
                ),
              ),
            ),
            Text(
              b.detailFixDisabled,
              key: const ValueKey('nehir-ayrinti-sinir'),
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
