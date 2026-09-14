import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class MoodTrackerScreen extends StatelessWidget {
  const MoodTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const BrainPrivacyBoundary(child: _MoodTrackerBody());
}

class _MoodTrackerBody extends ConsumerStatefulWidget {
  const _MoodTrackerBody();

  @override
  ConsumerState<_MoodTrackerBody> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends ConsumerState<_MoodTrackerBody>
    with SingleTickerProviderStateMixin, BrainPrivateState {
  int _selectedMood = 3; // 1-5 scale, default Normal
  double _energyLevel = 5.0;
  double _anxietyLevel = 3.0;
  final Set<String> _selectedEmotions = {};
  final Set<String> _selectedTriggers = {};
  final _gratitudeController = TextEditingController();
  final _journalController = TextEditingController();
  bool _saved = false;

  /// Bugünün kayıtlı not/şükran metni alanlara bir kez yüklendi mi?
  /// Zorunlu: boş alan artık "sil" anlamına geliyor (bkz. `_keep`); alanları
  /// doldurmazsak ekranı açıp mood kaydeden kullanıcı kendi notunu silerdi.
  bool _notesHydrated = false;

  late AnimationController _saveAnimController;
  late Animation<double> _saveScaleAnim;

  // Canonical emotion/trigger keys — stored internally and as `factors`;
  // displayed via localized labels (see `_emotionLabel` / `_triggerLabel`).
  static const _emotions = [
    'happy',
    'peaceful',
    'motivated',
    'worried',
    'stressed',
    'tired',
    'sad',
    'angry',
    'focused',
    'joyful',
    'grateful',
    'anxious',
  ];

  static const _triggers = [
    'work',
    'family',
    'health',
    'money',
    'relationship',
    'sleep',
    'other',
  ];

  static const _moodEmojis = ['😞', '😔', '😐', '😊', '😄'];
  List<Color> get _moodColors => [
    LifePalette.of(context).danger,
    LifePalette.of(context).warning,
    LifePalette.of(context).inkTertiary,
    LifePalette.of(context).success,
    LifePalette.of(context).accent,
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
    final todayState = ref.watch(moodTodayProvider);
    // Riverpod retains previous data during reload. It must not rehydrate
    // the freshly cleared text controllers after a privacy reset.
    final today = todayState.isLoading ? null : todayState.value;
    if (!_notesHydrated && today != null) {
      _notesHydrated = true;
      _journalController.text = today.note ?? '';
      _gratitudeController.text = today.gratitude ?? '';
    }
    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayMoodTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // 7-day trend mini chart
          _buildTrendChart(context),
          const SizedBox(height: 20),

          // Geçmiş günlük notları (kendi yazdıkların + Daylio'dan getirdiklerin)
          _buildRecentNotes(context),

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
              activeColor: LifePalette.of(context).accent,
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
                  ? LifePalette.of(context).danger
                  : _anxietyLevel > 4
                  ? LifePalette.of(context).warning
                  : LifePalette.of(context).success,
              onChanged: (v) => setState(() => _anxietyLevel = v),
            ),
          ),
          const SizedBox(height: 16),

          // Emotion tags
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayMoodEmotionsHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emotions
                      .map(
                        (e) => _buildChip(
                          context: context,
                          label: _emotionLabel(context, e),
                          selected: _selectedEmotions.contains(e),
                          onTap: () => setState(() {
                            if (_selectedEmotions.contains(e)) {
                              _selectedEmotions.remove(e);
                            } else {
                              _selectedEmotions.add(e);
                            }
                          }),
                          color: _emotionColor(e),
                        ),
                      )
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
                Text(
                  AppLocalizations.of(context)!.todayMoodStressTriggersHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _triggers
                      .map(
                        (t) => _buildChip(
                          context: context,
                          label: _triggerLabel(context, t),
                          selected: _selectedTriggers.contains(t),
                          onTap: () => setState(() {
                            if (_selectedTriggers.contains(t)) {
                              _selectedTriggers.remove(t);
                            } else {
                              _selectedTriggers.add(t);
                            }
                          }),
                          color: LifePalette.of(context).accent,
                        ),
                      )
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
                Text(
                  AppLocalizations.of(context)!.todayMoodGratitudeHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _gratitudeController,
                  maxLines: 2,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    )!.todayMoodGratitudeHint,
                    hintStyle: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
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
                Text(
                  AppLocalizations.of(context)!.todayMoodJournalNoteHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _journalController,
                  maxLines: 4,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    )!.todayMoodJournalNoteHint,
                    hintStyle: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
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
                  backgroundColor: _saved
                      ? LifePalette.of(context).bgInset
                      : LifePalette.of(context).accent,
                  foregroundColor: _saved
                      ? LifePalette.of(context).inkSecondary
                      : LifePalette.of(context).bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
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
                      style: LifeType.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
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

    // Real mood history (last 30 days). Empty when nothing has been logged.
    final historyAsync = ref.watch(moodHistoryProvider);

    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todaySectionLast7Days,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 16),
          historyAsync.when(
            loading: () => const SizedBox(
              height: 80,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (_, _) => EmptyState(
              message: l10n.todayMoodTrendEmpty,
              icon: Icons.mood_outlined,
            ),
            data: (entries) {
              // Map logged moods to their day (yyyy-mm-dd) for fast lookup.
              final byDay = <String, int>{};
              for (final e in entries) {
                final key = _dayKey(e.date);
                byDay.putIfAbsent(key, () => e.mood.clamp(0, 5));
              }
              if (byDay.isEmpty) {
                return EmptyState(
                  message: l10n.todayMoodTrendEmpty,
                  icon: Icons.mood_outlined,
                );
              }

              // Build the trailing 7-day window ending today.
              final now = DateTime.now();
              final windowDays = <String>[];
              final windowData = <int>[];
              for (var i = 6; i >= 0; i--) {
                final d = DateTime(
                  now.year,
                  now.month,
                  now.day,
                ).subtract(Duration(days: i));
                windowDays.add(days[d.weekday - 1]);
                windowData.add(byDay[_dayKey(d)] ?? 0);
              }

              return SizedBox(
                height: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (i) {
                    final val = windowData[i];
                    final isToday = i == 6;
                    final barHeight = val > 0
                        ? (val / 5 * 56).clamp(8.0, 56.0)
                        : 8.0;
                    final color = val > 0
                        ? _moodColors[val - 1]
                        : LifePalette.of(context).line;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (val > 0)
                          Text(
                            _moodEmojis[val - 1],
                            style: const TextStyle(fontSize: 14),
                          ),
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
                          windowDays[i],
                          style: LifeType.caption(context).copyWith(
                            color: isToday
                                ? LifePalette.of(context).inkPrimary
                                : LifePalette.of(context).inkTertiary,
                            fontSize: 10,
                            fontWeight: isToday
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// v2 L-034/L-039 — günlük metninin GÖRÜNÜR yüzeyi.
  ///
  /// İki kaynak besler: kullanıcının bu ekranda yazdığı günlük/şükran notu ve
  /// Daylio içe aktarımıyla gelen yılların günlüğü. Notu olmayan gün hiç
  /// listelenmez (boş satır gürültüsü yok); hiç not yoksa bölüm tamamen
  /// gizlenir — "yakında" tarzı boş vaat gösterilmez.
  Widget _buildRecentNotes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(moodHistoryProvider);
    if (historyAsync.isLoading) return const SizedBox.shrink();

    final entries =
        historyAsync.value
            ?.where(
              (e) =>
                  (e.note?.isNotEmpty ?? false) ||
                  (e.gratitude?.isNotEmpty ?? false),
            )
            .take(10)
            .toList() ??
        const <MoodEntry>[];
    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.brainMoodHistoryRecentEntries,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 12),
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _moodEmojis[(e.mood - 1).clamp(0, 4)],
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.date.day.toString().padLeft(2, '0')}.${e.date.month.toString().padLeft(2, '0')}.${e.date.year}',
                            style: LifeType.caption(context),
                          ),
                          if (e.note != null) ...[
                            const SizedBox(height: 2),
                            Text(e.note!, style: LifeType.body(context)),
                          ],
                          if (e.gratitude != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.todayMoodGratitudeHeader}: ${e.gratitude}',
                              style: LifeType.caption(context).copyWith(
                                color: LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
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
          Text(
            l10n.todayMoodSelectorHeader,
            style: LifeType.sectionLabel(context),
          ),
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
                        style: TextStyle(fontSize: isSelected ? 36 : 28),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        moodLabels[i],
                        style: LifeType.caption(context).copyWith(
                          color: isSelected
                              ? _moodColors[i]
                              : LifePalette.of(context).inkTertiary,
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
            Text(
              label,
              style: LifeType.body(
                context,
              ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${value.toInt()}/10',
                style: LifeType.numCaption(context).copyWith(
                  color: activeColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: activeColor,
            inactiveTrackColor: LifePalette.of(context).line,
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
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : LifePalette.of(context).line,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: LifeType.caption(context).copyWith(
            color: selected ? color : LifePalette.of(context).inkSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Color _emotionColor(String emotion) {
    switch (emotion) {
      case 'happy':
      case 'joyful':
        return LifePalette.of(context).success;
      case 'peaceful':
      case 'grateful':
        return LifePalette.of(context).accent;
      case 'motivated':
      case 'focused':
        return LifePalette.of(context).accent;
      case 'worried':
      case 'anxious':
        return LifePalette.of(context).warning;
      case 'stressed':
      case 'angry':
        return LifePalette.of(context).danger;
      case 'tired':
      case 'sad':
        return LifePalette.of(context).domainLife;
      default:
        return LifePalette.of(context).inkSecondary;
    }
  }

  String _emotionLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'happy':
        return l10n.todayMoodEmotionHappy;
      case 'peaceful':
        return l10n.todayMoodEmotionPeaceful;
      case 'motivated':
        return l10n.todayMoodEmotionMotivated;
      case 'worried':
        return l10n.todayMoodEmotionWorried;
      case 'stressed':
        return l10n.todayMoodEmotionStressed;
      case 'tired':
        return l10n.todayMoodEmotionTired;
      case 'sad':
        return l10n.todayMoodEmotionSad;
      case 'angry':
        return l10n.todayMoodEmotionAngry;
      case 'focused':
        return l10n.todayMoodEmotionFocused;
      case 'joyful':
        return l10n.todayMoodEmotionJoyful;
      case 'grateful':
        return l10n.todayMoodEmotionGrateful;
      case 'anxious':
        return l10n.todayMoodEmotionAnxious;
      default:
        return key;
    }
  }

  String _triggerLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'work':
        return l10n.todayMoodTriggerWork;
      case 'family':
        return l10n.todayMoodTriggerFamily;
      case 'health':
        return l10n.todayMoodTriggerHealth;
      case 'money':
        return l10n.todayMoodTriggerMoney;
      case 'relationship':
        return l10n.todayMoodTriggerRelationship;
      case 'sleep':
        return l10n.todayMoodTriggerSleep;
      case 'other':
        return l10n.todayMoodTriggerOther;
      default:
        return key;
    }
  }

  Future<void> _save() async {
    if (!brainIsCurrent) return;
    // Persist to the brain (mood + energy measurement cells). Emotions and
    // triggers are stored as `factors` so the correlation engine can use them.
    // Energy slider is 1-10; the brain stores a 1-5 scale, so map it.
    final energy1to5 = ((_energyLevel / 2).round()).clamp(1, 5);
    final factors = <String>[..._selectedEmotions, ..._selectedTriggers];

    try {
      await ref
          .read(moodBrainControllerProvider)
          .submit(
            MoodEntry(
              mood: _selectedMood.clamp(1, 5),
              energy: energy1to5,
              factors: factors,
              date: DateTime.now(),
              // v2 L-039 — bu iki alan EKRANDA VARDI ama hiçbir yere
              // yazılmıyordu: kullanıcı yazıyor, "Kaydedildi" görüyor, metin
              // uçuyordu. Artık gün hücresinde saklanıyor ve aşağıdaki
              // "son girişler" bölümünde görünüyor.
              note: _journalController.text.trim(),
              gratitude: _gratitudeController.text.trim(),
            ),
          );
      // Refresh today's entry + the trend chart.
      ref.invalidate(moodTodayProvider);
      ref.invalidate(moodHistoryProvider);
      // NOT: alanlar TEMİZLENMEZ — boş alan artık "sil" demek. Alanlar
      // bugünün kaydını gösterir; kullanıcı silmek isterse kendisi temizler.

      if (!mounted || !brainIsCurrent) return;
      _saveAnimController.forward().then((_) {
        _saveAnimController.reverse();
      });
      setState(() => _saved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.todayMoodSavedSnack,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (_) {
      if (!mounted || !brainIsCurrent) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.todayMoodSaveError,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}
