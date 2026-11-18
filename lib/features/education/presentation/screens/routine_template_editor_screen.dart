// LIFE-UI-06 — Haftalık rutin şablonu (Gümüş Erik). Düzenleme formu kalktı:
// ekran etkin şablonu (Hive) salt okur gösterir. Sohbet rutin şablonu
// yazamaz; bu yüzden bağlantı "Sohbette sor" der ve bir şey vaat etmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

class RoutineTemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;
  const RoutineTemplateEditorScreen({super.key, this.templateId});

  @override
  ConsumerState<RoutineTemplateEditorScreen> createState() =>
      _RoutineTemplateScreenState();
}

class _RoutineTemplateScreenState
    extends ConsumerState<RoutineTemplateEditorScreen> {
  int _day = DateTime.now().weekday; // 1 = Pazartesi

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(activeRoutineTemplateProvider);
    return LifeScreenScaffold(
      title: s.eduRoutineTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.eduLoadError, style: LifeType.body(context)),
                const SizedBox(height: 8),
                LifeChip(
                  label: s.eduRetry,
                  onTap: () => ref.invalidate(activeRoutineTemplateProvider),
                ),
              ],
            ),
            data: (template) {
              if (template == null || _isEmpty(template)) {
                return LifeCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      s.eduRoutineNone,
                      style: LifeType.body(context),
                    ),
                  ),
                );
              }
              final blocks = template.blocksForDay(_day);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        LifeChip(
                          label: WeekdayLabels.short(l10n, d),
                          selected: d == _day,
                          onTap: () => setState(() => _day = d),
                        ),
                    ],
                  ),
                  const SizedBox(height: LifeTokens.space4),
                  LifeCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: blocks.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: SizedBox(
                              width: double.infinity,
                              child: Text(
                                s.eduRoutineDayEmpty,
                                style: LifeType.body(context),
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < blocks.length; i++)
                                LifeRow(
                                  title: blocks[i].title,
                                  subtitle:
                                      '${blocks[i].startTime} – ${blocks[i].endTime}',
                                  divider: i < blocks.length - 1,
                                ),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }

  bool _isEmpty(WeeklyRoutineTemplate t) =>
      t.days.values.every((b) => b.isEmpty);
}
