import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/z_raporu/domain/models/z_report_entry.dart';
import 'package:lifeos/features/z_raporu/domain/providers/z_raporu_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';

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

  List<_Module> _modules(AppLocalizations l10n) => <_Module>[
        _Module(l10n.miscZRaporuModuleHealth, Icons.favorite_rounded,
            LifeTokens.domainHealth),
        _Module(l10n.miscZRaporuModuleFinance,
            Icons.account_balance_wallet_rounded, LifeTokens.domainFinance),
        _Module(l10n.miscZRaporuModuleEducation, Icons.school_rounded,
            LifeTokens.domainEducation),
        _Module(l10n.miscZRaporuModuleLife, Icons.self_improvement_rounded,
            LifeTokens.domainLife),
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
    final l10n = AppLocalizations.of(context)!;
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.miscZRaporuEnterTextOrRecord),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    ref.read(zRaporuProvider.notifier).submitReport(text);
    _textController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.miscZRaporuProcessing),
        backgroundColor: LifeTokens.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final zReportuState = ref.watch(zRaporuProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.miscZRaporuTopBarLabel,
        trailing: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: LifeTokens.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    size: 14, color: LifeTokens.warning),
                const SizedBox(width: 4),
                Text(
                  l10n.miscZRaporuReportCount(
                      zReportuState.previousReports.length),
                  style: LifeType.caption(context).copyWith(
                    color: LifeTokens.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              Text(l10n.miscZRaporuTitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                l10n.miscZRaporuSubtitle,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: 20),

              AiMicroTip(
                message: l10n.miscZRaporuMicroTip,
                module: 'education',
              ),
              const SizedBox(height: 28),

                // -- Ses kayıt butonu --
                _buildRecordButton(zReportuState.recordingState),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: zReportuState.recordingState ==
                          ZRaporuRecordingState.recording
                      ? LifeType.caption(context).copyWith(
                          color: LifeTokens.accent,
                          fontWeight: FontWeight.w600,
                        )
                      : LifeType.caption(context),
                  child: Text(zReportuState.recordingState ==
                          ZRaporuRecordingState.recording
                      ? l10n.miscZRaporuRecording
                      : l10n.miscZRaporuTapToSpeak),
                ),
                const SizedBox(height: 24),

                // -- Dalga formu --
                if (zReportuState.recordingState ==
                    ZRaporuRecordingState.recording)
                  _buildWaveformAnimated(),
                if (zReportuState.recordingState ==
                    ZRaporuRecordingState.recording)
                  const SizedBox(height: 24),

                // -- Ya da yaz --
                Container(
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius:
                        BorderRadius.circular(LifeTokens.radiusCard),
                    border: Border.all(color: LifeTokens.line),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: TextField(
                    controller: _textController,
                    maxLines: 4,
                    style: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkPrimary),
                    decoration: InputDecoration(
                      hintText: l10n.miscZRaporuTextHint,
                      hintStyle: LifeType.body(context)
                          .copyWith(color: LifeTokens.inkTertiary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // -- Modül çipleri --
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.miscZRaporuExtractFields,
                      style: LifeType.sectionLabel(context)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children:
                      _modules(l10n).map((m) => _buildModuleChip(m)).toList(),
                ),
                const SizedBox(height: 28),

                // -- Gönder butonu --
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LifeTokens.accent,
                      foregroundColor: LifeTokens.bgPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      l10n.miscZRaporuSubmit,
                      style: LifeType.body(context).copyWith(
                        color: LifeTokens.bgPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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

                // -- Önceki raporlar --
                if (zReportuState.previousReports.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.miscZRaporuPreviousReports,
                            style: LifeType.h2(context).copyWith(fontSize: 16)),
                        Text(
                          l10n.miscZRaporuReportCount(
                              zReportuState.previousReports.length),
                          style: LifeType.caption(context),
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
    );
  }

  Widget _buildRecordButton(ZRaporuRecordingState recordingState) {
    final isRecording = recordingState == ZRaporuRecordingState.recording;
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = isRecording ? 1.0 + _pulseController.value * 0.08 : 1.0;
        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isRecording
                    ? LifeTokens.danger
                    : LifeTokens.accent,
                border: Border.all(
                  color: (isRecording
                          ? LifeTokens.danger
                          : LifeTokens.accent)
                      .withValues(alpha: 0.3),
                  width: 4,
                ),
              ),
              child: Icon(
                isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                size: 36,
                color: LifeTokens.bgPrimary,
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
          decoration: BoxDecoration(
            color: LifeTokens.bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            border: Border.all(color: LifeTokens.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: LifeTokens.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '0:${(_waveController.value * 30).round().toString().padLeft(2, '0')}',
                  style: LifeType.numCaption(context).copyWith(
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(20, (i) {
                    final offset =
                        (_waveController.value * 20 + i) % 5;
                    final h = 6.0 + offset * 5.0;
                    return Container(
                      width: 3,
                      height: h,
                      decoration: BoxDecoration(
                        color: LifeTokens.accent.withValues(alpha: 0.7),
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
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(
            color: LifeTokens.accent.withValues(alpha: 0.2),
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
                    color: LifeTokens.accent,
                  ),
                  child: const Icon(Icons.auto_awesome,
                      size: 12, color: LifeTokens.bgPrimary),
                ),
                const SizedBox(width: 10),
                Text(
                  AppLocalizations.of(context)!.miscZRaporuExtractedData,
                  style: LifeType.h2(context).copyWith(fontSize: 14),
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
                            style: LifeType.sectionLabel(context).copyWith(
                              color: color,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            item.value,
                            style: LifeType.body(context).copyWith(
                              color: LifeTokens.inkPrimary,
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
      case 'Sağlık':
      case 'Saglik':
        return Icons.favorite_rounded;
      case 'Finans':
        return Icons.account_balance_wallet_rounded;
      case 'Eğitim':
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
          style: LifeType.body(context).copyWith(
              color: LifeTokens.inkPrimary, fontSize: 13)),
      backgroundColor: m.color.withValues(alpha: 0.12),
      side: BorderSide(color: m.color.withValues(alpha: 0.3)),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill)),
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
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 13, color: LifeTokens.inkTertiary),
                const SizedBox(width: 6),
                Text(
                    DateFormat.yMMMd(
                            Localizations.localeOf(context).toLanguageTag())
                        .format(entry.date),
                    style: LifeType.caption(context)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: LifeTokens.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 10, color: LifeTokens.accent),
                      const SizedBox(width: 3),
                      Text(
                        entry.formattedDuration,
                        style: LifeType.numCaption(context).copyWith(
                          color: LifeTokens.accent,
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
              style: LifeType.body(context).copyWith(
                color: LifeTokens.inkPrimary,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.auto_awesome,
                    size: 12, color: LifeTokens.inkTertiary),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context)!
                      .miscZRaporuDataExtractedCount(entry.extractedItems.length),
                  style: LifeType.caption(context).copyWith(fontSize: 11),
                ),
                const Spacer(),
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
      color = LifeTokens.success;
    } else if (mood >= 0.6) {
      icon = Icons.sentiment_satisfied_rounded;
      color = LifeTokens.warning;
    } else {
      icon = Icons.sentiment_dissatisfied_rounded;
      color = LifeTokens.danger;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '${(mood * 100).round()}%',
          style: LifeType.numCaption(context).copyWith(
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
      case 'Sağlık':
      case 'Saglik':
        return LifeTokens.domainHealth;
      case 'Finans':
        return LifeTokens.domainFinance;
      case 'Eğitim':
      case 'Egitim':
        return LifeTokens.domainEducation;
      default:
        return LifeTokens.domainLife;
    }
  }
}

class _Module {
  final String name;
  final IconData icon;
  final Color color;
  const _Module(this.name, this.icon, this.color);
}
