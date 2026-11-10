// LIFE-UX-05a — "Hızlı kayıt": manuel giriş İKİNCİL katmandır (ana yol
// Anlat/Sor). Eski Bugün'ün 7 hızlı çipi, AYNI hedef rotalarla (Ön tablo C).
// Çipler yalnız ilgili mevcut ekrana `push` eder; burada yazma yoktur.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

Future<void> nehirHizliKayitAc(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;
      final c = NehirC.of(sheetContext);
      final p = LifePalette.of(sheetContext);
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
              Text(c.quickTitle, style: LifeType.h2(sheetContext)),
              const SizedBox(height: LifeTokens.space1),
              Text(
                c.quickNote,
                style: LifeType.caption(
                  sheetContext,
                ).copyWith(color: p.inkSecondary),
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
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          router.push(rota);
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
