import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/weekly` — Claude Design V2 Refleksiyon / Z-Raporu.
///
/// 1:1 port of `Life Details.html` → screen-reflection. Hero "Bu haftanın
/// özü" with 4 summary cards (Mood / Odak / Alışkanlık / Hizalama),
/// REFLEKSİYON · YAPAY ZEKA AI card, 3-soruluk inziva blocks
/// (with elevated highlight on active question), 30g tema bulutu with
/// Fraunces variable font sizes, action chips.
class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key});

  List<_SummaryCard> _summaryCards(AppLocalizations l10n) => <_SummaryCard>[
        _SummaryCard(
          label: l10n.miscWeeklyCardMood,
          value: '7.4',
          delta: '+0.6',
          detail: 'geçen hafta 6.8',
          isPositive: true,
        ),
        _SummaryCard(
          label: l10n.miscWeeklyCardFocus,
          value: '18.5',
          unit: 'sa',
          detail: '+3.2 sa · zirvende',
        ),
        _SummaryCard(
          label: l10n.miscWeeklyCardHabit,
          value: '%82',
          detail: '35/43 · −%4',
        ),
        _SummaryCard(
          label: l10n.miscWeeklyCardAlignment,
          value: '7.2',
          detail: '+0.3 · sosyal düşük',
        ),
      ];

  static const _themes = <_ThemeWord>[
    _ThemeWord('odak', 22, LifeTokens.inkPrimary),
    _ThemeWord('öğrenme', 18, LifeTokens.inkSecondary),
    _ThemeWord('uyku', 26, LifeTokens.inkPrimary),
    _ThemeWord('trafik', 14, LifeTokens.inkTertiary),
    _ThemeWord('sosyal', 20, LifeTokens.inkSecondary, italic: true),
    _ThemeWord('yorgunluk', 16, LifeTokens.inkSecondary),
    _ThemeWord('akşam', 24, LifeTokens.accent, italic: true),
    _ThemeWord('para', 13, LifeTokens.inkTertiary),
    _ThemeWord('yürüyüş', 18, LifeTokens.inkSecondary),
    _ThemeWord('aile', 15, LifeTokens.inkTertiary),
    _ThemeWord('kitap', 17, LifeTokens.inkSecondary),
    _ThemeWord('spor', 12, LifeTokens.inkTertiary),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.miscWeeklyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'insights'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.miscWeeklyTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 10),
          Text(l10n.miscWeeklySectionEssence,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children:
                _summaryCards(l10n).map((c) => _summaryTile(context, c)).toList(),
          ),
          const SizedBox(height: LifeTokens.space5),
          AiCard(
            roleTag: l10n.miscWeeklyAiRoleTag,
            body:
                '"Bu hafta odak ve mood tarafında en güçlü 4 haftandasın. Sosyal ihmali ve uykuyu erteleme dürtün — buradan başlayalım mı?"',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.miscWeeklySectionRetreat,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _refBlock(
            context,
            label: l10n.miscWeeklyQuestion1Label,
            question: '"Bu hafta seni en çok besleyen tek an neydi?"',
            answer:
                '"Cumartesi sabah Beyoğlu\'nda yürüyüş, sonra Marquez başlamak. İçim doldu — uzun zamandır olmamıştı."',
          ),
          _refBlock(
            context,
            label: l10n.miscWeeklyQuestion2Label,
            question: '"Hangi paterni gördün ama henüz değiştirmedin?"',
            answer:
                '"Akşam yemeğini hep 21\'den sonraya bırakıyorum. Sonra uyku da kayıyor. Niyet ediyorum ama ortam değişmiyor."',
          ),
          _refBlock(
            context,
            label: l10n.miscWeeklyQuestion3Label,
            question: '"Önümüzdeki hafta için tek bir kasıtlı seçim?"',
            answer: '— bekleniyor —',
            pendingAnswer: true,
            aiPrompt:
                '"Sosyal" alanı alttan ikinci. Ailenle planlı bir akşam yemeği bu açığı tek hamlede kapatabilir.',
            aiFollowup: 'Yarın akşam için davet açayım mı?',
            elevated: true,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.miscWeeklySectionThemes,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: _themes.map((t) => _themeWord(context, t)).toList(),
          ),
          const SizedBox(height: LifeTokens.space5),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.miscWeeklySaveReport),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.inkSecondary,
                  side: const BorderSide(color: LifeTokens.line),
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.miscWeeklyPastReports),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryTile(BuildContext context, _SummaryCard c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.label.toUpperCase(),
              style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(c.value,
                  style: LifeType.numLarge(context)
                      .copyWith(fontSize: 22, height: 1)),
              if (c.unit != null) ...[
                const SizedBox(width: 4),
                Text(c.unit!,
                    style: LifeType.numCaption(context).copyWith(
                      fontSize: 12,
                      color: LifeTokens.inkTertiary,
                    )),
              ],
              if (c.delta != null) ...[
                const SizedBox(width: 6),
                Text(c.delta!,
                    style: LifeType.numCaption(context).copyWith(
                      fontSize: 13,
                      color: c.isPositive
                          ? LifeTokens.success
                          : LifeTokens.inkSecondary,
                    )),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(c.detail,
              style: LifeType.numCaption(context).copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _refBlock(
    BuildContext context, {
    required String label,
    required String question,
    required String answer,
    bool pendingAnswer = false,
    bool elevated = false,
    String? aiPrompt,
    String? aiFollowup,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: elevated ? LifeTokens.bgElevated : Colors.transparent,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
          const SizedBox(height: 8),
          Text(question,
              style: LifeType.aiVoice(context).copyWith(fontSize: 15)),
          const SizedBox(height: 8),
          Text(answer,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: pendingAnswer
                    ? LifeTokens.inkTertiary
                    : LifeTokens.inkSecondary,
                fontStyle:
                    pendingAnswer ? FontStyle.normal : FontStyle.italic,
              )),
          if (aiPrompt != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: LifeTokens.accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(aiPrompt,
                      style: LifeType.aiVoice(context).copyWith(
                        fontSize: 13,
                        color: LifeTokens.inkPrimary,
                      )),
                  if (aiFollowup != null) ...[
                    const SizedBox(height: 6),
                    Text(aiFollowup,
                        style: LifeType.body(context).copyWith(
                          fontSize: 13,
                          color: LifeTokens.inkSecondary,
                        )),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _themeWord(BuildContext context, _ThemeWord t) {
    return Text(
      t.word,
      style: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: t.size,
        color: t.color,
        fontStyle: t.italic ? FontStyle.italic : FontStyle.normal,
        height: 1.1,
      ),
    );
  }
}

class _SummaryCard {
  final String label;
  final String value;
  final String? unit;
  final String? delta;
  final String detail;
  final bool isPositive;
  const _SummaryCard({
    required this.label,
    required this.value,
    this.unit,
    this.delta,
    required this.detail,
    this.isPositive = false,
  });
}

class _ThemeWord {
  final String word;
  final double size;
  final Color color;
  final bool italic;
  const _ThemeWord(this.word, this.size, this.color, {this.italic = false});
}
