import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Quick AI journal entry screen.
///
/// User types text → AI parses → confirm if needed → apply to DB.
/// Accessible from Today screen or as a floating action.
class AiJournalEntryScreen extends ConsumerStatefulWidget {
  const AiJournalEntryScreen({super.key});

  @override
  ConsumerState<AiJournalEntryScreen> createState() =>
      _AiJournalEntryScreenState();
}

class _AiJournalEntryScreenState extends ConsumerState<AiJournalEntryScreen> {
  final _controller = TextEditingController();
  bool _isProcessing = false;
  String? _statusMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Plus gate: AI parsing of free-text journal entries. Manual structured
    // entry stays free for everyone.
    if (!ref
        .read(premiumServiceProvider)
        .hasAccess(PremiumFeature.aiJournalAnalysis)) {
      await showPaywall(
        context,
        contextLabel: AppLocalizations.of(context)!.paywallLabelAiJournal,
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = l10n.aiJournalStatusAnalyzing;
    });

    try {
      final input = AiInput(
        sourceType: 'text',
        rawText: text,
        createdAt: DateTime.now(),
        localId: const Uuid().v4(),
      );

      // 1. Parse via AI
      final parseService = ref.read(aiParseServiceProvider);
      final result = await parseService.parse(input);

      if (!mounted) return;

      // 2. Confirm if needed
      bool approved = true;
      if (result.needsConfirmation) {
        approved = await AiConfirmationSheet.show(context, result);
      }

      if (!mounted) return;
      if (!approved) {
        setState(() {
          _isProcessing = false;
          _statusMessage = l10n.aiJournalStatusCancelled;
        });
        return;
      }

      // 3. Apply
      setState(() => _statusMessage = l10n.aiJournalStatusApplying);
      final container = ProviderScope.containerOf(context, listen: false);
      final applyService = ref.read(aiEntryApplyServiceProvider);
      final count = await applyService.apply(result);

      if (count > 0) {
        // v2 kapı-3: AiEntryApplyService çalışma logu da yazabildiği için
        // eğitim analitiği (30 günlük istatistik) tazelenir (denetim 2026-07-29).
        container.invalidate(educationRangeStatsProvider);
        container.invalidate(todayStudyLogsProvider);
        container.invalidate(studyHeatmapProvider);
        container.invalidate(coursesListProvider);
        container.invalidate(weeklyReviewStatsProvider);
      }
      if (!mounted) return;

      // v2 P1-3 (adversarial tur 2026-07-29): `count == 0` de YEŞİL ✅ ile
      // "başarı" sayılıyor, kullanıcının metni SİLİNİYOR ve ekran 2 sn sonra
      // kapanıyordu. `apply()` her aksiyon hatasını yutuyor (`catch (_)`) —
      // yani onaylanmış aksiyonların HİÇBİRİ yazılamadığında bile kullanıcı
      // yeşil tik görüp yazdığını kaybediyordu. Sıfır uygulama artık
      // BAŞARISIZLIK: metin kutuda kalır, ekran kapanmaz.
      if (count == 0) {
        setState(() {
          _isProcessing = false;
          _statusMessage = '⚠️ ${l10n.aiJournalNothingApplied}';
        });
        return;
      }

      setState(() {
        _isProcessing = false;
        _statusMessage = '✅ ${l10n.aiJournalStatusApplied(count)}';
      });

      _controller.clear();

      // Auto-dismiss after success
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop();
      });
    } on AiParseException catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        // v2 L12.2 — bulut AI derleme zamanında kapalı (store build'lerinin
        // NORMAL hâli). Bunu ham hata gibi göstermek hem yanıltıcı hem de
        // "ödedim çalışmıyor" algısı yaratır; ne olduğunu düz anlatırız.
        _statusMessage = e.isCloudDisabled
            ? '⚠️ ${l10n.aiJournalCloudDisabled}'
            : '⚠️ ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = '❌ ${l10n.aiJournalStatusError('$e')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.aiJournalTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: LifePalette.of(context).inkPrimary),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instruction
              Text(
                l10n.aiJournalInstruction,
                style: TextStyle(
                  color: LifePalette.of(context).inkSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),

              // Text input
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LifePalette.of(context).line),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: TextStyle(
                      color: LifePalette.of(context).inkPrimary,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.aiJournalHint,
                      hintStyle: TextStyle(
                        color: LifePalette.of(context).inkTertiary,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    enabled: !_isProcessing,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Status
              if (_statusMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      color: _statusMessage!.startsWith('✅')
                          ? LifePalette.of(context).success
                          : _statusMessage!.startsWith('⚠️') ||
                                _statusMessage!.startsWith('❌')
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).inkTertiary,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Submit button
              ElevatedButton(
                onPressed: _isProcessing ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  disabledBackgroundColor: LifePalette.of(
                    context,
                  ).accent.withValues(alpha: 0.3),
                ),
                child: _isProcessing
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LifePalette.of(context).inkTertiary,
                        ),
                      )
                    : Text(
                        l10n.aiJournalSubmitButton,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
