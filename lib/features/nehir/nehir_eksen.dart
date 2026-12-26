// LIFE-UX-05a — NehirEksen: Geçmiş → Şimdi → Gün içi → Gün sonu → Gelecek.
// Salt-okunur çizim; yazma çağrıları üstten verilir. Eksen ve Şimdi çizgisi
// veri olmasa da vardır (W11); blur yok, durum biçimle (simge+metin) ayrılır.
import 'package:flutter/material.dart';

import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

String nehirSaatMetni(int dk) =>
    '${(dk ~/ 60).toString().padLeft(2, '0')}:${(dk % 60).toString().padLeft(2, '0')}';

class NehirEksen extends StatelessWidget {
  const NehirEksen({
    super.key,
    required this.model,
    required this.strings,
    required this.gunSonu,
    required this.satirKarti,
    this.onOrnek,
  });

  final NehirOkumaModeli model;
  final NehirStrings strings;

  /// Gün sonu bölümü (Gün içi ile Gelecek arasında).
  final Widget gunSonu;

  /// Satır → kart (yazma düğmeleri üstte bağlanır).
  final Widget Function(NehirSatir) satirKarti;

  /// Boş durumda örnek cümleye dokunma (Anlat/Sor'a yazar; göndermez).
  final ValueChanged<String>? onOrnek;

  Widget _baslik(BuildContext context, String metin, {Key? key}) => Padding(
    padding: const EdgeInsets.only(
      top: LifeTokens.space3,
      bottom: LifeTokens.space2,
    ),
    child: Semantics(
      header: true,
      child: Text(metin, key: key, style: LifeType.sectionLabel(context)),
    ),
  );

  Widget _saatli(BuildContext context, NehirSatir r) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        // The hour column grows with the text size (up to 2x), so "08:00"
        // is never broken inside at large text.
        width: MediaQuery.textScalerOf(context).scale(48).clamp(48, 96),
        child: Padding(
          padding: const EdgeInsets.only(top: LifeTokens.space3),
          child: Text(
            nehirSaatMetni(r.saatDk!),
            maxLines: 1,
            softWrap: false,
            style: LifeType.caption(context),
          ),
        ),
      ),
      Expanded(child: satirKarti(r)),
    ],
  );

  Widget _simdi(BuildContext context) {
    final p = LifePalette.of(context);
    final c = NehirC.of(context);
    return Semantics(
      container: true,
      label: '${c.axisNow} ${nehirSaatMetni(model.simdiDk!)}',
      child: ExcludeSemantics(
        child: Padding(
          key: const ValueKey('nehir-simdi'),
          padding: const EdgeInsets.symmetric(vertical: LifeTokens.space2),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  '${c.axisNow} ${nehirSaatMetni(model.simdiDk!)}',
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.accent, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: LifeTokens.space2),
              Expanded(
                child: Divider(height: 2, thickness: 2, color: p.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    return Column(
      key: const ValueKey('nehir-eksen'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (model.gecmis.isNotEmpty) ...[
          _baslik(
            context,
            model.bugunMu ? c.axisPast : c.axisTimed,
            key: const ValueKey('nehir-eksen-gecmis'),
          ),
          for (final r in model.gecmis) _saatli(context, r),
        ],
        if (model.simdiDk != null) _simdi(context),
        if (model.sonraki.isNotEmpty)
          for (final r in model.sonraki) _saatli(context, r),
        if (model.gunIci.isNotEmpty) ...[
          _baslik(
            context,
            strings.groupUntimed,
            key: const ValueKey('nehir-eksen-gunici'),
          ),
          for (final r in model.gunIci) satirKarti(r),
        ],
        if (model.bos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LifeTokens.space4),
            child: Column(
              key: const ValueKey('nehir-bos-gun'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.bugunMu ? c.emptyPlan : strings.emptyDay,
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: LifeTokens.space1),
                Text(
                  strings.emptyDayHint,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
                if (onOrnek != null) ...[
                  const SizedBox(height: LifeTokens.space3),
                  Text(c.saySomething, style: LifeType.sectionLabel(context)),
                  Wrap(
                    spacing: LifeTokens.space2,
                    children: [
                      for (var i = 0; i < c.examples.length; i++)
                        ActionChip(
                          key: ValueKey('nehir-ornek-$i'),
                          label: Text('"${c.examples[i]}"'),
                          side: BorderSide(color: p.line),
                          onPressed: () => onOrnek!(c.examples[i]),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        _baslik(
          context,
          c.axisDayEnd,
          key: const ValueKey('nehir-eksen-gunsonu'),
        ),
        gunSonu,
        if (model.bugunMu) ...[
          _baslik(context, c.axisFuture),
          Text(
            model.yarinSayisi == 0
                ? c.tomorrowNone
                : c.tomorrowRows(model.yarinSayisi),
            key: const ValueKey('nehir-gelecek'),
            style: LifeType.body(context),
          ),
        ],
      ],
    );
  }
}
