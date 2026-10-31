import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// v2 L3 — Today "hızlı giriş" doğal-dil çubuğu.
///
/// "kahve 45, su 500, 8 saat uyudum" → deterministik parse → ZORUNLU
/// onay-önizleme → gerçek log'lar. Model gerekmez; her cihazda çalışır.
/// Onaysız hiçbir şey yazılmaz; sonuç snack'i yazılan gerçek sayıyı söyler.
class CaptureBar extends ConsumerStatefulWidget {
  const CaptureBar({super.key, this.createVoiceService});

  /// F1.1 — testler için ses servisi fabrikası. Üretimde OS konuşma tanıma.
  final VoiceRecordingService Function()? createVoiceService;

  @override
  ConsumerState<CaptureBar> createState() => _CaptureBarState();
}

class _CaptureBarState extends ConsumerState<CaptureBar>
    with AutomaticKeepAliveClientMixin<CaptureBar> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  final Set<String> _uncertainDrafts = {};
  VoiceRecordingService? _voice;
  bool _listening = false;
  bool _voiceStarting = false;
  late int _draftRevision;

  @override
  void initState() {
    super.initState();
    _draftRevision = BackupLifecycle.revision;
    BackupLifecycle.changes.addListener(_ownerChanged);
  }

  void _ownerChanged() {
    final revision = BackupLifecycle.revision;
    if (!mounted || revision == _draftRevision) return;
    _draftRevision = revision;
    _ctrl.clear();
    _uncertainDrafts.clear();
    setState(() => _busy = false);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_ownerChanged);
    final voice = _voice;
    if (voice != null) unawaited(voice.dispose());
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!mounted) return;
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy || BackupLifecycle.isWiping) return;
    final revision = BackupLifecycle.revision;
    bool current() =>
        !BackupLifecycle.isWiping && revision == BackupLifecycle.revision;
    final l10n = AppLocalizations.of(context)!;
    if (_uncertainDrafts.contains(text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.todayCaptureUncertain)));
      return;
    }

    final parsed = parseQuickCapture(text);
    if (parsed.isEmpty) return;

    final needsCurrency = parsed.any(captureNeedsCurrencyContext);
    final symbol = ref.read(currencySymbolProvider).value ?? r'$';
    // Keep one confirmation per draft, and bind it to the day currently
    // displayed in Today rather than the wall clock after confirmation.
    final date = ref.read(todayDateProvider);
    setState(() => _busy = true);
    var applyStarted = false;
    try {
      final currencyCode = needsCurrency
          ? await ref.refresh(currencyCodeProvider.future)
          : null;
      if (!mounted || !current()) return;
      final selected = await CaptureConfirmSheet.show(
        context,
        parsed,
        currencySymbol: currencyCode == null
            ? symbol
            : CurrencyService.symbol(currencyCode),
        currencyCode: currencyCode,
      );
      if (!mounted || !current()) return;
      if (selected == null) {
        return; // Cancel preserves the draft and permits a corrected retry.
      }
      final writableCount = parsed
          .where(
            (e) =>
                e.type != CaptureType.unknown &&
                e.amount != null &&
                captureCurrencyMatches(e, currencyCode),
          )
          .length;
      // Re-read the actual profile after approval. A changed currency must not
      // reinterpret the approved explicit amount as the new profile currency.
      final applyCurrency = selected.any(captureNeedsCurrencyContext)
          ? await ref.refresh(currencyCodeProvider.future)
          : null;
      if (!mounted || !current()) return;
      // Revalidate the WHOLE selected batch before any sink. Skipping only a
      // mismatched finance row could save another row and clear its draft.
      if (selected.any(
        (entry) => !captureCurrencyMatches(entry, applyCurrency),
      )) {
        throw StateError('Capture currency changed before apply');
      }
      applyStarted = true;
      final written = await ref
          .read(quickCaptureApplyProvider)
          .apply(selected, date, currencyCode: applyCurrency);
      if (!mounted || !current()) return;

      // Yerel kalite defteri (cihazdan çıkmaz): parser nerede zayıf kaldı?
      await logCaptureEvent(
        parsed: parsed.length,
        unknownCount: parsed.length - writableCount,
        lowConfidence: parsed.where((e) => !e.confident).length,
        removedByUser: writableCount - selected.length,
        written: written,
      );

      if (!mounted || !current()) return;
      if (written > 0) {
        _ctrl.clear();
        // Yeni ölçümler korelasyon taramasına anında yansısın.
        ref.invalidate(brainCrossMetricInsightsProvider);
        // v2 L-036 — hızlı kayıt "ruh 4" yazdığında mood sağlayıcıları
        // (autoDispose DEĞİL) tazelenmezse Today mood kartı bayat kalıyordu;
        // import akışıyla AYNI boşluktu (paylaşılan sink mimarisi).
        ref.invalidate(moodTodayProvider);
        ref.invalidate(moodHistoryProvider);
        ref.invalidate(todayTransactionsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.todayCaptureSaved(written))),
        );
      }
    } catch (_) {
      if (!mounted || !current()) return;
      // Once apply starts, a sink may have written before another sink fails.
      // Keep the draft visible but never replay the same text automatically.
      if (applyStarted) _uncertainDrafts.add(text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            applyStarted
                ? l10n.todayCaptureUncertain
                : l10n.todayCaptureBeforeWriteError,
          ),
        ),
      );
    } finally {
      if (mounted && current()) setState(() => _busy = false);
    }
  }

  /// F1.1 — konuş → metin alana yazılır → kullanıcı gözden geçirip gönderir.
  /// Otomatik gönderim yok: ayrıştırma ve zorunlu onay aynı kalır. Ham ses
  /// saklanmaz; tanıma OS'un sağladığı hizmettir.
  Future<void> _toggleVoice() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (_listening) {
      final transcript = (await _voice?.stopListening() ?? '').trim();
      if (!mounted) return;
      setState(() => _listening = false);
      if (transcript.isNotEmpty) {
        final current = _ctrl.text.trim();
        _ctrl.text = current.isEmpty ? transcript : '$current, $transcript';
        _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      }
      return;
    }
    if (_voiceStarting || _busy) return;
    setState(() => _voiceStarting = true);
    try {
      final voice = _voice ??=
          (widget.createVoiceService ?? VoiceRecordingService.new)();
      final languageTag = Localizations.localeOf(context).toLanguageTag();
      final ok =
          await voice.initialize() &&
          await voice.startListening(localeId: languageTag) ==
              SpeechListenResult.requested;
      if (!mounted) return;
      if (ok) {
        setState(() => _listening = true);
      } else {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.todayCaptureVoiceUnavailable)),
        );
      }
    } finally {
      if (mounted) setState(() => _voiceStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    // FK7: widget / kısayol / hızlı ayar "anlat" isteği. Yalnız çubuk
    // görünürken (uygulama kilidi açıkken TickerMode etkin) tüketilir.
    ref.watch(voiceCaptureRequestProvider);
    final voiceRequests = ref.read(voiceCaptureRequestProvider.notifier);
    if (voiceRequests.pending &&
        TickerMode.valuesOf(context).enabled &&
        !_listening &&
        !_voiceStarting) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_listening && voiceRequests.consume()) {
          unawaited(_toggleVoice());
        }
      });
    }
    return LifeGlass(
      level: GlassLevel.control,
      borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      padding: const EdgeInsets.only(left: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              enabled: !_busy,
              style: LifeType.body(context).copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.todayCaptureHint,
                hintStyle: LifeType.caption(context).copyWith(fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ),
          IconButton(
            onPressed: (_busy || _voiceStarting) ? null : _toggleVoice,
            icon: Icon(
              _listening ? Icons.stop_circle_outlined : Icons.mic_none_rounded,
              size: 20,
              color: _listening
                  ? LifePalette.of(context).accent
                  : LifePalette.of(context).inkSecondary,
            ),
            tooltip: _listening
                ? l10n.todayCaptureVoiceStop
                : l10n.todayCaptureVoiceStart,
          ),
          IconButton(
            onPressed: _busy ? null : _submit,
            icon: Icon(
              Icons.arrow_upward_rounded,
              size: 20,
              color: LifePalette.of(context).accent,
            ),
            tooltip: l10n.todayCaptureHint,
          ),
        ],
      ),
    );
  }
}
