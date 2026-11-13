// LIFE-UX-05a — Gün özeti (SALT-OKUNUR). `nehirSeciliGun` okur; yazma yok;
// `todayDateProvider`/`DaySummaryCard` kullanılmaz (yanlış günün özeti çıkmaz).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Günün toplam suyu (ml) — günlük kayıtlarından.
int nehirSuToplami(List<DailyEntry> kayitlar) => kayitlar
    .where((e) => e.trackerType == TrackerTypes.hydrationMl)
    .fold<double>(0, (a, e) => a + e.value)
    .round();

class NehirGunOzeti extends ConsumerWidget {
  const NehirGunOzeti({super.key, required this.indeks, required this.gun});
  final NehirIndeks indeks;
  final DateTime gun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    final (done, total, kayit) = indeks.ozet(gun);
    final su = nehirSuToplami(ref.watch(nehirSaglikKayitlariProvider(gun)));
    final satirlar = <String>[
      if (total > 0) c.summaryRoutines(done, total),
      if (kayit > 0) c.summaryRecords(kayit),
      if (su > 0) c.summaryWater(su),
    ];
    return Container(
      key: const ValueKey('nehir-ozet'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: LifeTokens.space3),
      padding: const EdgeInsets.all(LifeTokens.space3),
      decoration: BoxDecoration(
        color: p.bgElevated,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
      ),
      child: Semantics(
        container: true,
        label: c.summaryTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.summaryTitle, style: LifeType.sectionLabel(context)),
            const SizedBox(height: LifeTokens.space1),
            if (satirlar.isEmpty)
              Text(c.summaryNone, style: LifeType.body(context))
            else
              for (final s in satirlar) Text(s, style: LifeType.body(context)),
          ],
        ),
      ),
    );
  }
}
