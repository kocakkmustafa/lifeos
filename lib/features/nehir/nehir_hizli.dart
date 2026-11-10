// LIFE-UX-05a — "Hızlı kayıt": manuel giriş İKİNCİL katmandır (ana yol
// Anlat/Sor). Eski Bugün'ün 7 hızlı çipi AYNI hedef rotalarla + su +250/+500
// (Ön tablo C). Su yalnız seçili gün = bugünken yazılır (mevcut kartın yazım
// yolu: `healthEntriesProvider(gün).addEntry`); diğer günlerde pasif + neden.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show healthEntriesProvider;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

Future<void> nehirHizliKayitAc(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => _HizliKayitSayfasi(
      onGit: (rota) {
        Navigator.of(sheetContext).pop();
        router.push(rota);
      },
    ),
  );
}

class _HizliKayitSayfasi extends ConsumerWidget {
  const _HizliKayitSayfasi({required this.onGit});
  final ValueChanged<String> onGit;

  Future<void> _suEkle(WidgetRef ref, DateTime gun, int ml) async {
    // Yazma YALNIZ seçili gün = bugünken; aksi hâlde hiçbir şey yazılmaz.
    if (nehirGunu(DateTime.now()) != nehirGunu(gun)) return;
    HapticFeedback.selectionClick();
    await ref
        .read(healthEntriesProvider(nehirGunu(gun)).notifier)
        .addEntry(
          DailyEntry(
            date: nehirGunu(gun),
            trackerType: TrackerTypes.hydrationMl,
            value: ml.toDouble(),
            unit: 'ml',
            source: EntrySources.manual,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    final bugunMu = nehirGunu(DateTime.now()) == nehirGunu(secili);
    final cipler = <(String, String, String)>[
      ('kilo', l10n.todayQuickChipWeight, '/health/body-measurements'),
      ('ogun', l10n.todayQuickChipMeal, '/today/health/diet'),
      ('islem', l10n.todayQuickChipTransaction, '/finance/quick-entry'),
      ('pomodoro', l10n.todayQuickChipPomodoro, '/education/pomodoro'),
      ('ruh', l10n.todayQuickChipMood, '/today/mood'),
      ('km', l10n.todayQuickChipKm, '/assets'),
      ('yasam', l10n.todayQuickChipLifeCenter, '/today/lifecenter'),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          LifeTokens.space4,
          0,
          LifeTokens.space4,
          LifeTokens.space4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.quickTitle, style: LifeType.h2(context)),
            const SizedBox(height: LifeTokens.space1),
            Text(
              c.quickNote,
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
            const SizedBox(height: LifeTokens.space3),
            Wrap(
              spacing: LifeTokens.space2,
              runSpacing: LifeTokens.space2,
              children: [
                for (final (id, etiket, rota) in cipler)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: ActionChip(
                      key: ValueKey('nehir-hizli-$id'),
                      label: Text(etiket),
                      side: BorderSide(color: p.line),
                      onPressed: () => onGit(rota),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(c.waterTitle, style: LifeType.sectionLabel(context)),
            const SizedBox(height: LifeTokens.space1),
            Wrap(
              spacing: LifeTokens.space2,
              children: [
                for (final (id, ml, etiket) in [
                  ('250', 250, c.waterAdd250),
                  ('500', 500, c.waterAdd500),
                ])
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: ActionChip(
                      key: ValueKey('nehir-su-$id'),
                      label: Text(etiket),
                      side: BorderSide(color: p.line),
                      onPressed: bugunMu
                          ? () => _suEkle(ref, secili, ml)
                          : null,
                    ),
                  ),
              ],
            ),
            if (!bugunMu)
              Padding(
                padding: const EdgeInsets.only(top: LifeTokens.space1),
                child: Text(
                  c.waterTodayOnly,
                  key: const ValueKey('nehir-su-bugun-notu'),
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
