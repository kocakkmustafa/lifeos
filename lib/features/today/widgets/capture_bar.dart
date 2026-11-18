import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/domain/compute/receipt_parser.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';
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
///
/// LIFE-UI-09b: UI'da ÇİZİLMEZ (sohbet yolu aynı işi yapar). LIFE-UI-09c:
/// paylaşım gelen kutusu ve "anlat" isteği artık sohbet sayfasında tüketilir;
/// bu sınıf bu sağlayıcıları tüketmesi gereken tek yer DEĞİLDİR. Silinmedi:
/// yarım taslak koruma, fiş tarama, kur kalıcılığı ve onay/hesap-ömrü
/// testleri hâlâ buna bağlı; sohbet yolunda eşdeğer test yok.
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
  bool _scanning = false;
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
    final l10n = AppLocalizations.of(context)!;
    if (_uncertainDrafts.contains(text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.todayCaptureUncertain)));
      return;
    }

    // Sayısal "12/11" sırası: İngilizce ay-gün; belirsizse aday zaten
    // "kontrol et" olarak işaretlenir ve varsayılan seçili gelmez.
    final parsed = parseCaptureCandidates(
      text,
      now: DateTime.now(),
      dayFirst: Localizations.localeOf(context).languageCode != 'en',
    );
    if (parsed.isEmpty) return;

    // Keep one confirmation per draft, and bind it to the day currently
    // displayed in Today rather than the wall clock after confirmation.
    await _confirmAndApply(
      parsed,
      date: ref.read(todayDateProvider),
      draft: text,
    );
  }

  /// Ortak onay + yazma yolu: yazılı/sesli taslak ([draft]) ve FK6 fiş
  /// taraması. Taslak yoksa (fiş) metin alanına dokunulmaz.
  Future<void> _confirmAndApply(
    List<CaptureCandidate> parsed, {
    required DateTime date,
    String? draft,
    String? note,
  }) async {
    if (!mounted || _busy || BackupLifecycle.isWiping) return;
    final revision = BackupLifecycle.revision;
    bool current() =>
        !BackupLifecycle.isWiping && revision == BackupLifecycle.revision;
    final l10n = AppLocalizations.of(context)!;
    final needsCurrency = parsed.any(captureCandidateNeedsCurrencyContext);
    final symbol = ref.read(currencySymbolProvider).value ?? r'$';
    setState(() => _busy = true);
    var applyStarted = false;
    try {
      final currencyCode = needsCurrency
          ? await ref.refresh(currencyCodeProvider.future)
          : null;
      if (!mounted || !current()) return;
      // FK3: yalnız yazılan metin için, K3 "ilişkiler" açıksa öneri.
      // Tercih build'de izlenir, onay anında yüklüdür; okunamadıysa öneri
      // yok (hassas kategori varsayılmaz).
      final enabledSensitive =
          ref.read(memoryCategoryPreferencesProvider).value ?? const <String>{};
      final people = draft == null
          ? const <PersonSuggestion>[]
          : suggestPeople(draft, enabledSensitive: enabledSensitive);
      var chosenPeople = const <PersonSuggestion>{};
      final selected = await CaptureConfirmSheet.show(
        context,
        parsed,
        people: people,
        onPeopleChosen: (chosen) => chosenPeople = chosen,
        currencySymbol: currencyCode == null
            ? symbol
            : CurrencyService.symbol(currencyCode),
        currencyCode: currencyCode,
        note: note,
      );
      if (!mounted || !current()) return;
      if (selected == null) {
        return; // Cancel preserves the draft and permits a corrected retry.
      }
      final writableCount = parsed
          .where(
            (c) =>
                c.missingFields.isEmpty &&
                captureCandidateCurrencyMatches(c, currencyCode),
          )
          .length;
      // Re-read the actual profile after approval. A changed currency must not
      // reinterpret the approved explicit amount as the new profile currency.
      final applyCurrency = selected.any(captureCandidateNeedsCurrencyContext)
          ? await ref.refresh(currencyCodeProvider.future)
          : null;
      if (!mounted || !current()) return;
      // Revalidate the WHOLE selected batch before any sink. Skipping only a
      // mismatched finance row could save another row and clear its draft.
      if (selected.any(
        (c) => !captureCandidateCurrencyMatches(c, applyCurrency),
      )) {
        throw CaptureCurrencyChanged();
      }
      applyStarted = true;
      // Tek onay → önce kalıcı aday deposu (yazım anında çift-yazma kapısı),
      // sonra yalnız ölçüm/finans türleri mevcut yüzeylere (LIFE-P0-03).
      final commit = ref.read(captureCommitProvider);
      final ownerRef = currentCaptureOwnerRef();
      final result = await commit.commit(
        selected,
        day: date,
        ownerRef: ownerRef,
        currencyCode: applyCurrency,
      );
      if (!mounted || !current()) return;
      var written = result.written;
      var duplicates = result.duplicates;
      // Olası ikiz: yazılmadı; kullanıcı "yine de ekle" derse tek sefer daha.
      final held = result.heldTwins;
      if (held.isNotEmpty && await _askTwin(l10n)) {
        if (!mounted || !current()) return;
        final again = await commit.commit(
          [for (final i in held) selected[i]],
          day: date,
          ownerRef: ownerRef,
          currencyCode: applyCurrency,
          allowTwinAt: {for (var k = 0; k < held.length; k++) k},
        );
        if (!mounted || !current()) return;
        written += again.written;
        duplicates += again.duplicates;
      }
      if (written > 0 && chosenPeople.isNotEmpty && draft != null) {
        await ref
            .read(peopleStoreProvider)
            .link(chosenPeople, date: date, text: draft);
        ref.read(peopleRevisionProvider.notifier).state++;
      }

      // Yerel kalite defteri (cihazdan çıkmaz): parser nerede zayıf kaldı?
      await logCaptureEvent(
        parsed: parsed.length,
        unknownCount: parsed.length - writableCount,
        lowConfidence: parsed
            .where(
              (c) =>
                  !(c.provenance.confidence >=
                      CaptureCandidate.reviewThreshold),
            )
            .length,
        removedByUser: writableCount - selected.length,
        written: written,
      );

      if (!mounted || !current()) return;
      if (written > 0 || duplicates > 0) {
        if (draft != null) _ctrl.clear();
        // Yeni ölçümler korelasyon taramasına anında yansısın.
        ref.invalidate(brainCrossMetricInsightsProvider);
        // v2 L-036 — hızlı kayıt "ruh 4" yazdığında mood sağlayıcıları
        // (autoDispose DEĞİL) tazelenmezse Today mood kartı bayat kalıyordu;
        // import akışıyla AYNI boşluktu (paylaşılan sink mimarisi).
        ref.invalidate(moodTodayProvider);
        ref.invalidate(moodHistoryProvider);
        invalidateFinanceProviders(ref.invalidate);
        // Yeni onaylı fatura/randevu/garanti öncelik kartlarına yansısın.
        ref.invalidate(todayPriorityCardsProvider);
        final messenger = ScaffoldMessenger.of(context);
        if (written > 0) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.todayCaptureSaved(written))),
          );
        }
        if (duplicates > 0) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.todayCaptureDuplicatesSkipped(duplicates)),
            ),
          );
        }
      }
    } catch (_) {
      if (!mounted || !current()) return;
      // Once apply starts, a sink may have written before another sink fails.
      // Keep the draft visible but never replay the same text automatically.
      if (applyStarted && draft != null) _uncertainDrafts.add(draft);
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

  Future<bool> _askTwin(AppLocalizations l10n) async {
    final add = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.captureTwinTitle),
        content: Text(l10n.captureTwinBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.captureTwinAdd),
          ),
        ],
      ),
    );
    return add ?? false;
  }

  /// FK6 — fiş tara: ilk dokunuşta uygulama içi açıklama, sonra kamera
  /// (sistem izni o an istenir) → cihazda OCR → zorunlu onay kartı. Görüntü
  /// tarama servisi içinde silinir; buraya yalnız okunan değerler gelir.
  Future<void> _scanReceipt() async {
    if (!mounted || _busy || _scanning || BackupLifecycle.isWiping) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (prefs.getBool(kReceiptScanRationaleSeenKey) != true) {
      final go = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.receiptScanRationaleTitle),
          content: Text(l10n.receiptScanRationaleBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.receiptScanCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.receiptScanContinue),
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
      await prefs.setBool(kReceiptScanRationaleSeenKey, true);
      if (!mounted) return;
    }

    final revision = BackupLifecycle.revision;
    setState(() => _scanning = true);
    final ReceiptScanOutcome outcome;
    try {
      outcome = await ref
          .read(receiptScanServiceProvider)
          .scan(today: DateTime.now());
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
    if (!mounted ||
        BackupLifecycle.isWiping ||
        revision != BackupLifecycle.revision) {
      return;
    }
    final reading = outcome.reading;
    switch (outcome.status) {
      case ReceiptScanStatus.cancelled:
        return;
      case ReceiptScanStatus.unavailable:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.receiptScanUnavailable)),
        );
        return;
      case ReceiptScanStatus.noTotal:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.receiptScanNoTotal)),
        );
        return;
      case ReceiptScanStatus.found:
        break;
    }
    final entry = reading == null
        ? null
        : receiptCaptureEntry(
            reading,
            fallbackLabel: l10n.receiptScanFallbackLabel,
          );
    if (entry == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.receiptScanNoTotal)));
      return;
    }
    final receiptDate = reading!.date;
    final DateTime date = receiptDate ?? ref.read(todayDateProvider);
    final dateText = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
    await _confirmAndApply(
      [
        CaptureCandidate.fromCapturedEntry(
          entry,
          createdAt: DateTime.now(),
          source: CaptureSource.photoOcr,
          date: date,
        ),
      ],
      date: date,
      note: receiptDate != null
          ? l10n.receiptScanSheetDated(dateText)
          : l10n.receiptScanSheetUndated(dateText),
    );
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
    // LIFE-P1-04a: paylaşım menüsünden gelen metin/URL yalnız TASLAK olarak
    // metin alanına yazılır (kilit açık + çubuk görünür iken); gönderim ve
    // onay sayfası kullanıcının işi, kendiliğinden kayıt yok.
    final sharedPending = ref.watch(sharedCaptureInboxProvider).isNotEmpty;
    if (sharedPending && TickerMode.valuesOf(context).enabled && !_busy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _busy) return;
        final draft = ref.read(sharedCaptureInboxProvider.notifier).consume();
        if (draft == null) return;
        // Tek satırlık alan: paylaşılan satır sonları boşluğa indirilir.
        final line = draft.replaceAll(RegExp(r'\s*\n\s*'), ' ');
        _ctrl.text = _ctrl.text.trim().isEmpty
            ? line
            : '${_ctrl.text.trim()}, $line';
        _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      });
    }
    // FK3: kişi önerisi ilk kayıtta da çalışsın diye hafıza kategorisi
    // tercihleri çubuk görünür olur olmaz yüklenir.
    ref.watch(memoryCategoryPreferencesProvider);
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
            key: const ValueKey('capture-receipt-scan'),
            onPressed: (_busy || _scanning || _listening) ? null : _scanReceipt,
            icon: Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: LifePalette.of(context).inkSecondary,
            ),
            tooltip: l10n.receiptScanAction,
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
