import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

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
  static const _moodLabels = [
    'Cok Kotu',
    'Kotu',
    'Normal',
    'Iyi',
    'Cok Iyi',
  ];
  static final _moodColors = [
    GlassTheme.error,
    const Color(0xFFFF9F43),
    GlassTheme.warning,
    GlassTheme.success,
    GlassTheme.primary,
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
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white70, size: 20),
          tooltip: 'Geri',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Ruh Hali Takibi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 7-day trend mini chart
              _buildTrendChart(),
              const SizedBox(height: 20),

              // Mood selector
              _buildMoodSelector(),
              const SizedBox(height: 16),

              // Energy level
              _buildGlassSection(
                child: _buildSlider(
                  label: 'Enerji Seviyesi',
                  value: _energyLevel,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: GlassTheme.primary,
                  onChanged: (v) => setState(() => _energyLevel = v),
                ),
              ),
              const SizedBox(height: 12),

              // Anxiety level
              _buildGlassSection(
                child: _buildSlider(
                  label: 'Kaygi Seviyesi',
                  value: _anxietyLevel,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: _anxietyLevel > 7
                      ? GlassTheme.error
                      : _anxietyLevel > 4
                          ? GlassTheme.warning
                          : GlassTheme.success,
                  onChanged: (v) => setState(() => _anxietyLevel = v),
                ),
              ),
              const SizedBox(height: 16),

              // Emotion tags
              _buildGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Duygular',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _emotions
                          .map((e) => _buildChip(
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
              _buildGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Stres Kaynaklari',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _triggers
                          .map((t) => _buildChip(
                                label: t,
                                selected: _selectedTriggers.contains(t),
                                onTap: () => setState(() {
                                  if (_selectedTriggers.contains(t)) {
                                    _selectedTriggers.remove(t);
                                  } else {
                                    _selectedTriggers.add(t);
                                  }
                                }),
                                color: GlassTheme.secondary,
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Gratitude note
              _buildGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bugun neye minnettar hissediyorsun?',
                        style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _gratitudeController,
                      maxLines: 2,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Minnet notun...',
                        hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.2)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Journal note
              _buildGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Gunluk Notu',
                        style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _journalController,
                      maxLines: 4,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Bugun nasil gecti...',
                        hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.2)),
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
                          ? GlassTheme.success
                          : _moodColors[_selectedMood - 1],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: _saved ? 0 : 4,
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
                          _saved ? 'Kaydedildi!' : 'Kaydet',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendChart() {
    final days = ['Pzt', 'Sal', 'Car', 'Per', 'Cum', 'Cmt', 'Paz'];
    // Align to today
    final today = DateTime.now().weekday; // 1=Mon
    final reorderedDays = <String>[];
    final reorderedData = <int>[];
    for (var i = 0; i < 7; i++) {
      final idx = (today - 7 + i) % 7;
      reorderedDays.add(days[idx]);
      reorderedData.add(_trendData[i]);
    }

    return _buildGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Son 7 Gun',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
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
                    val > 0 ? _moodColors[val - 1] : Colors.white10;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (val > 0)
                      Text(_moodEmojis[val - 1],
                          style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: isToday
                            ? color
                            : color.withValues(alpha: val > 0 ? 0.6 : 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? Border.all(color: Colors.white24, width: 1)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reorderedDays[i],
                      style: TextStyle(
                        color: isToday ? Colors.white : Colors.white38,
                        fontSize: 10,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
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

  Widget _buildMoodSelector() {
    return _buildGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bugun nasil hissediyorsun?',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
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
                        ? _moodColors[i].withValues(alpha: 0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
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
                        _moodLabels[i],
                        style: TextStyle(
                          color: isSelected
                              ? _moodColors[i]
                              : Colors.white38,
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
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
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${value.toInt()}/10',
                style: TextStyle(
                    color: activeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: activeColor,
            inactiveTrackColor: Colors.white10,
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
          color: selected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white54,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSection({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF101014).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Color _emotionColor(String emotion) {
    switch (emotion) {
      case 'Mutlu':
      case 'Neseli':
        return GlassTheme.success;
      case 'Huzurlu':
      case 'Minnettar':
        return GlassTheme.primary;
      case 'Motive':
      case 'Odakli':
        return GlassTheme.info;
      case 'Endiseli':
      case 'Kaygili':
        return GlassTheme.warning;
      case 'Stresli':
      case 'Sinirli':
        return GlassTheme.error;
      case 'Yorgun':
      case 'Uzgun':
        return GlassTheme.lifeColor;
      default:
        return GlassTheme.textSecondary;
    }
  }

  void _save() {
    _saveAnimController.forward().then((_) {
      _saveAnimController.reverse();
    });
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ruh halin kaydedildi'),
        backgroundColor: GlassTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
