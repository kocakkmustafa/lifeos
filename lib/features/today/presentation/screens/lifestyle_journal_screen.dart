import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Yaşam tarzı günlüğü — Gümüş Erik (LIFE-UI-04). Ekran yalnız gösterir:
/// bugünün kaydı ve son günler. Yeni kayıt sohbette eklenir.
class LifestyleJournalScreen extends ConsumerStatefulWidget {
  const LifestyleJournalScreen({super.key});

  @override
  ConsumerState<LifestyleJournalScreen> createState() =>
      _LifestyleJournalScreenState();
}

class _LifestyleJournalScreenState
    extends ConsumerState<LifestyleJournalScreen> {
  final _repo = LifestyleRepository();
  final _lifetime = PrivateDataLifetime();
  LifestyleFactor? _today;
  List<LifestyleFactor> _recent = const [];

  @override
  void initState() {
    super.initState();
    _read();
    ref.listenManual(appDayProvider, (_, _) => setState(_read));
  }

  void _read() {
    if (_lifetime.isCurrent) {
      _today = _repo.getToday();
      final todayKey = DateTime.now().toIso8601String().split('T')[0];
      _recent = _repo.getRecent(7).where((f) => f.dateKey != todayKey).toList();
    }
  }

  @override
  void dispose() {
    _lifetime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final today = _today;
    final note = today?.notes;
    final alcohol = today == null
        ? ''
        : (today.alcoholUnits == today.alcoholUnits.roundToDouble()
              ? '${today.alcoholUnits.toInt()}'
              : '${today.alcoholUnits}');

    return LifeScreenScaffold(
      title: l10n.todayLifestyleTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (today == null)
            LifeCard(
              child: Text(
                s.journalNoEntry,
                style: LifeType.body(context).copyWith(color: p.inkSecondary),
              ),
            )
          else ...[
            LifeCard(
              title: s.today,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                children: [
                  LifeRow(
                    title: s.journalCaffeine,
                    value: '${today.caffeineCups}',
                  ),
                  LifeRow(title: s.journalAlcohol, value: alcohol),
                  LifeRow(
                    title: s.journalScreen,
                    value: s.minutesShort(today.screenTimeMinutes),
                  ),
                  LifeRow(
                    title: s.journalOutdoor,
                    value: s.minutesShort(today.outdoorMinutes),
                  ),
                  LifeRow(
                    title: s.journalSocial,
                    value: '${today.socialInteractions}',
                  ),
                  LifeRow(
                    title: s.journalStress,
                    value: '${today.stressLevel}/10',
                    divider: false,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LifeBar(
                      value: today.stressLevel / 10,
                      semanticLabel: s.journalStress,
                    ),
                  ),
                ],
              ),
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: LifeTokens.space3),
              LifeCard(
                title: s.journalNotes,
                child: Text(
                  note,
                  key: const ValueKey('lifestyle-note'),
                  style: LifeType.body(context),
                ),
              ),
            ],
          ],
          if (_recent.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space5),
            Text(
              LifeType.upperOf(context, s.journalRecent),
              style: LifeType.label(context),
            ),
            const SizedBox(height: LifeTokens.space2),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < _recent.length; i++)
                    LifeRow(
                      title: MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(_recent[i].date),
                      subtitle:
                          '${s.journalCaffeine}: ${_recent[i].caffeineCups}',
                      value: '${_recent[i].stressLevel}/10',
                      divider: i < _recent.length - 1,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: LifeTokens.space5),
          LifeChatLink(label: s.chatAsk),
          const SizedBox(height: LifeTokens.space4),
          Text(s.notMedical, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
