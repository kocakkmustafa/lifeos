// LIFE-UX-05a — "Hızlı kayıt": manuel giriş İKİNCİL katmandır (ana yol
// Anlat/Sor). Eski Bugün'ün 7 hızlı çipi AYNI hedef rotalarla + su +250/+500
// (Ön tablo C). LIFE-UX-05c2: su çipi doğrudan yazmaz; onay bekleyen taslak
// açar (kalıcı, ADR-D02), onayı şeritte verilir. Yalnız seçili gün = bugünken;
// diğer günlerde pasif + neden.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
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

  /// LIFE-UX-05c2: su çipi DOĞRUDAN YAZMAZ; "Algılandı" taslağı (kalıcı bekleyen
  /// hat, ADR-D02) açar. Kullanıcı şeritte onaylayınca mevcut onay yolu yazar.
  /// Yalnız seçili gün = bugünken (diğer günlerde pasif + neden).
  void _suTaslagi(BuildContext context, WidgetRef ref, DateTime gun, int ml) {
    if (nehirGunu(DateTime.now()) != nehirGunu(gun)) return;
    HapticFeedback.selectionClick();
    final simdi = DateTime.now();
    final aday = CaptureCandidate(
      kind: CandidateKind.water,
      raw: '+$ml ml',
      amount: ml.toDouble(),
      unit: 'ml',
      date: nehirGunu(gun),
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: simdi,
        confidence: 1,
      ),
    );
    ref.read(nehirBekleyenProvider.notifier).ekle('+$ml ml', [aday], gun);
    // Taslak şeritte görünsün: sayfa kapanır.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    final bugunMu = ref.watch(appDayProvider) == nehirGunu(secili);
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
                          ? () => _suTaslagi(context, ref, secili, ml)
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
