import 'package:flutter/material.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen>
    with SingleTickerProviderStateMixin {
  int _selectedMood = 3; // 1-5 scale, default Normal
  double _energyLevel = 5.0;
  double _anxietyLevel = 3.0;
  final Set<String> _selectedEmotions = {};
  final Set<String> _selectedTriggers = {};
  final _gratitudeController = TextEditingController();
  final _journalController = TextEditingController();
  bool _saved = false;

  late AnimationController _saveAnimController;
  late Animation<double> _saveScaleAnim;

  static const _emotions = [
    'Mutlu',
    'Huzurlu',
    'Motive',
    'Endiseli',
    'Stresli',
    'Yorgun',
    'Uzgun',
    'Sinirli',
    'Odakli',
    'Neseli',
    'Minnettar',
    'Kaygili',
  ];

  static const _triggers = [
    'Is',
    'Aile',
    'Saglik',
    'Para',
    'Iliski',
    'Uyku',
    'Diger',
  ];

  static const _moodEmojis = ['😞', '😔', '😐', '😊', '😄'];
  static const _moodColors = [
    LifeTokens.danger,
    LifeTokens.warning,
    LifeTokens.inkTertiary,
    LifeTokens.success,
    LifeTokens.accent,
  ];

  // Mock 7-day trend data
  static final _trendData = [
    3,
    4,
    2,
    4,
    5,
    3,
    0, // 0 = today, not yet logged
  ];

  @override
  void initState() {
    super.initState();
    _saveAnimController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _saveScaleAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _saveAnimController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _gratitudeController.dispose();
    _journalController.dispose();
    _saveAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayMoodTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // 7-day trend mini chart
          _buildTrendChart(context),
          const SizedBox(height: 20),

          // Mood selector
          _buildMoodSelector(context),
          const SizedBox(height: 16),

          // Energy level
          GlassSection(
            child: _buildSlider(
              context: context,
              label: AppLocalizations.of(context)!.todayMoodEnergyLevel,
              value: _energyLevel,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: LifeTokens.accent,
              onChanged: (v) => setState(() => _energyLevel = v),
            ),
          ),
          const SizedBox(height: 12),

          // Anxiety level
          GlassSection(
            child: _buildSlider(
              context: context,
              label: AppLocalizations.of(context)!.todayMoodAnxietyLevel,
              value: _anxietyLevel,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: _anxietyLevel > 7
                  ? LifeTokens.danger
                  : _anxietyLevel > 4
                      ? LifeTokens.warning
                      : LifeTokens.success,
              onChanged: (v) => setState(() => _anxietyLevel = v),
            ),
          ),
          const SizedBox(height: 16),

          // Emotion tags
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.todayMoodEmotionsHeader,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emotions
                      .map((e) => _buildChip(
                            context: context,
                            label: e,
                            selected: _selectedEmotions.contains(e),
                            onTap: () => setState(() {
                              if (_selectedEmotions.contains(e)) {
                                _selectedEmotions.remove(e);
                              } else {
                                _selectedEmotions.add(e);
                              }
                            }),
                            color: _emotionColor(e),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stress triggers
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.todayMoodStressTriggersHeader,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _triggers
                      .map((t) => _buildChip(
                            context: context,
                            label: t,
                            selected: _selectedTriggers.contains(t),
                            onTap: () => setState(() {
                              if (_selectedTriggers.contains(t)) {
                                _selectedTriggers.remove(t);
                              } else {
                                _selectedTriggers.add(t);
                              }
                            }),
                            color: LifeTokens.accent,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Gratitude note
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.todayMoodGratitudeHeader,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                TextField(
                  controller: _gratitudeController,
                  maxLines: 2,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.todayMoodGratitudeHint,
                    hintStyle: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Journal note
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.todayMoodJournalNoteHeader,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                TextField(
                  controller: _journalController,
                  maxLines: 4,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.todayMoodJournalNoteHint,
                    hintStyle: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Save button with animation
          ScaleTransition(
            scale: _saveScaleAnim,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _saved ? LifeTokens.bgInset : LifeTokens.accent,
                  foregroundColor:
                      _saved ? LifeTokens.inkSecondary : LifeTokens.bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _saved ? null : _save,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_saved)
                      const Icon(Icons.check_circle, size: 20)
                    else
                      const Icon(Icons.save_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _saved
                          ? AppLocalizations.of(context)!.todaySaved
                          : AppLocalizations.of(context)!.todaySaveButton,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTrendChart(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      l10n.todayWeekdayShortMon,
      l10n.todayWeekdayShortTue,
      l10n.todayWeekdayShortWed,
      l10n.todayWeekdayShortThu,
      l10n.todayWeekdayShortFri,
      l10n.todayWeekdayShortSat,
      l10n.todayWeekdayShortSun,
    ];
    // Align to today
    final today = DateTime.now().weekday; // 1=Mon
    final reorderedDays = <String>[];
    final reorderedData = <int>[];
    for (var i = 0; i < 7; i++) {
      final idx = (today - 7 + i) % 7;
      reorderedDays.add(days[idx]);
      reorderedData.add(_trendData[i]);
    }

    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.todaySectionLast7Days,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final val = reorderedData[i];
                final isToday = i == 6;
                final barHeight =
                    val > 0 ? (val / 5 * 56).clamp(8.0, 56.0) : 8.0;
                final color =
                    val > 0 ? _moodColors[val - 1] : LifeTokens.line;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (val > 0)
                      Text(_moodEmojis[val - 1],
                          style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: isToday
                            ? color
                            : color.withValues(alpha: val > 0 ? 0.5 : 1.0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reorderedDays[i],
                      style: LifeType.caption(context).copyWith(
                        color: isToday
                            ? LifeTokens.inkPrimary
                            : LifeTokens.inkTertiary,
                        fontSize: 10,
                        fontWeight:
                            isToday ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moodLabels = [
      l10n.todayMoodLabelVeryBad,
      l10n.todayMoodLabelBad,
      l10n.todayMoodLabelNormal,
      l10n.todayMoodLabelGood,
      l10n.todayMoodLabelVeryGood,
    ];
    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.todayMoodSelectorHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (i) {
              final mood = i + 1;
              final isSelected = _selectedMood == mood;
              return GestureDetector(
                onTap: () => setState(() => _selectedMood = mood),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _moodColors[i].withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: _moodColors[i], width: 2)
                        : Border.all(color: Colors.transparent, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _moodEmojis[i],
                        style: TextStyle(
                          fontSize: isSelected ? 36 : 28,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        moodLabels[i],
                        style: LifeType.caption(context).copyWith(
                          color: isSelected
                              ? _moodColors[i]
                              : LifeTokens.inkTertiary,
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required BuildContext context,
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color activeColor,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: LifeType.body(context).copyWith(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${value.toInt()}/10',
                style: LifeType.numCaption(context).copyWith(
                    color: activeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: activeColor,
            inactiveTrackColor: LifeTokens.line,
            thumbColor: activeColor,
            overlayColor: activeColor.withValues(alpha: 0.15),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.15)
              : LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : LifeTokens.line,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: LifeType.caption(context).copyWith(
            color: selected ? color : LifeTokens.inkSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Color _emotionColor(String emotion) {
    switch (emotion) {
      case 'Mutlu':
      case 'Neseli':
        return LifeTokens.success;
      case 'Huzurlu':
      case 'Minnettar':
        return LifeTokens.accent;
      case 'Motive':
      case 'Odakli':
        return LifeTokens.accent;
      case 'Endiseli':
      case 'Kaygili':
        return LifeTokens.warning;
      case 'Stresli':
      case 'Sinirli':
        return LifeTokens.danger;
      case 'Yorgun':
      case 'Uzgun':
        return LifeTokens.domainLife;
      default:
        return LifeTokens.inkSecondary;
    }
  }

  void _save() {
    _saveAnimController.forward().then((_) {
      _saveAnimController.reverse();
    });
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.todayMoodSavedSnack,
            style: LifeType.body(context)
                .copyWith(color: LifeTokens.bgPrimary)),
        backgroundColor: LifeTokens.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
