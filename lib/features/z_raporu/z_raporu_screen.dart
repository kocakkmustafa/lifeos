import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/features/z_raporu/domain/providers/z_raporu_provider.dart';
import 'package:lifeos/features/z_raporu/domain/models/z_report_entry.dart';

/// Daily 5-minute debrief screen (Z-Raporu).
///
/// Users can record a voice memo or type a short daily summary.
/// The system extracts relevant data into Health, Finance, Education, and Life
/// modules automatically.
class ZRaporuScreen extends ConsumerStatefulWidget {
  const ZRaporuScreen({super.key});

  @override
  ConsumerState<ZRaporuScreen> createState() => _ZRaporuScreenState();
}

class _ZRaporuScreenState extends ConsumerState<ZRaporuScreen>
    with TickerProviderStateMixin {
  final _textController = TextEditingController();
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late AnimationController _waveController;
  late Animation<double> _fadeAnimation;

  static const _modules = <_Module>[
    _Module(
        'Saglik', Icons.favorite_rounded, GlassTheme.healthColor),
    _Module('Finans', Icons.account_balance_wallet_rounded,
        GlassTheme.financeColor),
    _Module(
        'Egitim', Icons.school_rounded, GlassTheme.educationColor),
    _Module('Yasam', Icons.self_improvement_rounded,
        GlassTheme.lifeColor),
  ];


  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _toggleRecording() {
    final state = ref.read(zRaporuProvider);
    if (state.recordingState == ZRaporuRecordingState.recording) {
      ref.read(zRaporuProvider.notifier).stopRecording();
      _pulseController.stop();
      _pulseController.reset();
      _waveController.stop();
      _waveController.reset();
    } else {
      ref.read(zRaporuProvider.notifier).startRecording();
      _pulseController.repeat(reverse: true);
      _waveController.repeat();
    }
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lutfen metin girin veya kayit yapin'),
          backgroundColor: GlassTheme.error.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    ref.read(zRaporuProvider.notifier).submitReport(text);
    _textController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Rapor isleniyor...'),
        backgroundColor: GlassTheme.primary.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zReportuState = ref.watch(zRaporuProvider);

    return Container(
      decoration: GlassTheme.backgroundGradient,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Gunluk Z-Raporu', style: GlassTheme.headingMedium),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: GlassTheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      size: 14, color: GlassTheme.warning),
                  const SizedBox(width: 4),
                  Text(
                    '${zReportuState.previousReports.length} rapor',
                    style: GlassTheme.bodySmall.copyWith(
                      color: GlassTheme.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                Text(
                  '5 dakikada gununu ozetle',
                  style: GlassTheme.bodyMedium
                      .copyWith(color: GlassTheme.textSecondary),
                ),
                const SizedBox(height: 20),

                // AI micro tip
                const AiMicroTip(
                  message:
                      'Gunluk Z-Raporun tutarliligini artir! Son 7 gunde 4 rapor gonderdin.',
                  module: 'education',
                ),
                const SizedBox(height: 28),

                // -- Voice recording button --
                _buildRecordButton(zReportuState.recordingState),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: zReportuState.recordingState ==
                          ZRaporuRecordingState.recording
                      ? GlassTheme.bodySmall.copyWith(
                          color: GlassTheme.secondary,
                          fontWeight: FontWeight.w600,
                        )
                      : GlassTheme.bodySmall,
                  child: Text(zReportuState.recordingState ==
                          ZRaporuRecordingState.recording
                      ? 'Kayit yapiliyor...'
                      : 'Konusmak icin basin'),
                ),
                const SizedBox(height: 24),

                // -- Waveform --
                if (zReportuState.recordingState ==
                    ZRaporuRecordingState.recording)
                  _buildWaveformAnimated(),
                if (zReportuState.recordingState ==
                    ZRaporuRecordingState.recording)
                  const SizedBox(height: 24),

                // -- Or type --
                Container(
                  decoration: GlassTheme.cardDecoration(),
                  padding: const EdgeInsets.all(4),
                  child: TextField(
                    controller: _textController,
                    maxLines: 4,
                    style: GlassTheme.bodyMedium
                        .copyWith(color: GlassTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Veya buraya yazin...',
                      hintStyle: GlassTheme.bodyMedium
                          .copyWith(color: GlassTheme.textTertiary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // -- Module chips --
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Cikarilacak alanlar', style: GlassTheme.label),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children:
                      _modules.map((m) => _buildModuleChip(m)).toList(),
                ),
                const SizedBox(height: 28),

                // -- Submit button --
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: GlassTheme.primaryGradient),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: GlassTheme.primary.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        'Raporumu Gonder',
                        style: GlassTheme.headingSmall
                            .copyWith(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // -- Extraction preview --
                if (zReportuState.lastResult != null) ...[
                  _buildExtractionPreview(zReportuState.lastResult!),
                  const SizedBox(height: 32),
                ],

                // -- Previous reports --
                if (zReportuState.previousReports.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Onceki Raporlar',
                            style: GlassTheme.headingSmall),
                        Text(
                          '${zReportuState.previousReports.length} rapor',
                          style: GlassTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...zReportuState.previousReports
                      .asMap()
                      .entries
                      .map((e) => _buildReportCard(e.value, e.key)),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecordButton(ZRaporuRecordingState recordingState) {
    final isRecording = recordingState == ZRaporuRecordingState.recording;
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = isRecording ? 1.0 + _pulseController.value * 0.12 : 1.0;
        final glowRadius =
            isRecording ? 24.0 + _pulseController.value * 12.0 : 24.0;
        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isRecording
                      ? GlassTheme.warmGradient
                      : GlassTheme.primaryGradient,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isRecording
                            ? GlassTheme.secondary
                            : GlassTheme.primary)
                        .withValues(alpha: 0.35),
                    blurRadius: glowRadius,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveformAnimated() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, _) {
        return Container(
          height: 52,
          decoration: GlassTheme.cardDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              // Duration timer
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: GlassTheme.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '0:${(_waveController.value * 30).round().toString().padLeft(2, '0')}',
                  style: GlassTheme.bodySmall.copyWith(
                    color: GlassTheme.secondary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [const FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(20, (i) {
                    // Animate bar heights based on wave controller
                    final offset =
                        (_waveController.value * 20 + i) % 5;
                    final h = 6.0 + offset * 5.0;
                    return Container(
                      width: 3,
                      height: h,
                      decoration: BoxDecoration(
                        color: GlassTheme.secondary.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExtractionPreview(ZReportEntry entry) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: GlassTheme.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: GlassTheme.primary.withValues(alpha: 0.2),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient:
                        LinearGradient(colors: GlassTheme.primaryGradient),
                  ),
                  child: const Icon(Icons.auto_awesome,
                      size: 12, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text(
                  'Cikarilan Veriler',
                  style: GlassTheme.headingSmall.copyWith(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...entry.extractedItems.map((item) {
              final color = _domainColor(item.domain);
              final icon = _domainIcon(item.domain);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(icon, size: 14, color: color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.domain,
                            style: GlassTheme.label.copyWith(
                              color: color,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            item.value,
                            style: GlassTheme.bodyMedium.copyWith(
                              color: GlassTheme.textPrimary,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  IconData _domainIcon(String domain) {
    switch (domain) {
      case 'Saglik':
        return Icons.favorite_rounded;
      case 'Finans':
        return Icons.account_balance_wallet_rounded;
      case 'Egitim':
        return Icons.school_rounded;
      default:
        return Icons.self_improvement_rounded;
    }
  }

  Widget _buildModuleChip(_Module m) {
    return Chip(
      avatar: Icon(m.icon, size: 16, color: m.color),
      label: Text(m.name,
          style: GlassTheme.bodySmall
              .copyWith(color: GlassTheme.textPrimary)),
      backgroundColor: m.color.withValues(alpha: 0.15),
      side: BorderSide(color: m.color.withValues(alpha: 0.3)),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildReportCard(ZReportEntry entry, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + index * 100),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: GlassTheme.cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 13, color: GlassTheme.textTertiary),
                const SizedBox(width: 6),
                Text(entry.formattedDate,
                    style: GlassTheme.bodySmall
                        .copyWith(color: GlassTheme.textSecondary)),
                const Spacer(),
                // Duration badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: GlassTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 10, color: GlassTheme.primary),
                      const SizedBox(width: 3),
                      Text(
                        entry.formattedDuration,
                        style: GlassTheme.bodySmall.copyWith(
                          color: GlassTheme.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                ...entry.domains.map((d) => Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _domainColor(d),
                        ),
                      ),
                    )),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              entry.summary,
              style: GlassTheme.bodyMedium
                  .copyWith(color: GlassTheme.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            // Bottom row with extracted count and mood
            Row(
              children: [
                const Icon(Icons.auto_awesome,
                    size: 12, color: GlassTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  '${entry.extractedItems.length} veri cikarildi',
                  style: GlassTheme.bodySmall.copyWith(fontSize: 11),
                ),
                const Spacer(),
                // Mood indicator
                _buildMoodIndicator(entry.moodScore),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodIndicator(double mood) {
    final IconData icon;
    final Color color;
    if (mood >= 0.8) {
      icon = Icons.sentiment_very_satisfied_rounded;
      color = GlassTheme.success;
    } else if (mood >= 0.6) {
      icon = Icons.sentiment_satisfied_rounded;
      color = GlassTheme.warning;
    } else {
      icon = Icons.sentiment_dissatisfied_rounded;
      color = GlassTheme.error;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '${(mood * 100).round()}%',
          style: GlassTheme.bodySmall.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Color _domainColor(String d) {
    switch (d) {
      case 'Saglik':
        return GlassTheme.healthColor;
      case 'Finans':
        return GlassTheme.financeColor;
      case 'Egitim':
        return GlassTheme.educationColor;
      default:
        return GlassTheme.lifeColor;
    }
  }
}

class _Module {
  final String name;
  final IconData icon;
  final Color color;
  const _Module(this.name, this.icon, this.color);
}
