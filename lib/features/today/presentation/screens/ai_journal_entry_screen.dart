import 'package:lifeos/features/health/providers/health_detail_providers.dart'
    show sleepEntriesProvider;
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/features/image_text/presentation/image_text_screen.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';
import 'package:lifeos/shared/widgets/consent_required_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart'
    show photoTextEntryOf;
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/photo_text_marks.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show currentCaptureOwnerRef;
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/features/brain/presentation/related_records_line.dart';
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
  bool _submitting = false;
  String? _statusMessage;

  /// Whose words stand in the field; null while it is empty.
  String? _textOwner;

  /// Which words of the field came from a photo; only these are kept.
  final _photoText = PhotoTextMarks();

  /// Another number is another field: what was typed into the one before
  /// cannot be brought back by the undo of the keyboard.
  int _fieldNo = 0;

  /// These words were saved already: sent again they would be saved twice.
  String? _savedText;

  /// The account this screen last showed.
  String _seenOwner = currentCaptureOwnerRef();

  /// A question or the review of these words is open over the screen.
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    ScopeService.changes.addListener(_ownerMayHaveChanged);
    BackupLifecycle.changes.addListener(_ownerMayHaveChanged);
    _controller.addListener(_textChanged);
  }

  void _textChanged() {
    final at = _controller.selection;
    _photoText.edited(
      _controller.text,
      selected: at.isValid ? (at.start, at.end) : null,
    );
    if (_savedText != null && _controller.text.trim() != _savedText) {
      setState(() => _savedText = null);
    }
    if (_controller.text.isEmpty) {
      _textOwner = null;
    } else {
      _textOwner ??= currentCaptureOwnerRef();
    }
  }

  /// L2-094: what one account wrote, or read from a photo, is not shown to
  /// the next one, nor after a wipe, also not by the undo of the keyboard in
  /// a field that is empty now. The question before sending and the review
  /// show it too and close; a page somebody opened meanwhile stays.
  void _ownerMayHaveChanged() {
    final owner = currentCaptureOwnerRef();
    if (owner == _seenOwner && !BackupLifecycle.isWiping) return;
    _seenOwner = owner;
    _controller.clear();
    if (!mounted) return;
    setState(() => _fieldNo++);
    if (!_asking) return;
    for (final nav in {
      Navigator.of(context, rootNavigator: true),
      Navigator.of(context),
    }) {
      nav.popUntil((r) => r is! PopupRoute);
    }
  }

  @override
  void dispose() {
    ScopeService.changes.removeListener(_ownerMayHaveChanged);
    BackupLifecycle.changes.removeListener(_ownerMayHaveChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isProcessing || _submitting) return;
    final l10n = AppLocalizations.of(context)!;
    final originalText = _controller.text;
    final text = originalText.trim();
    if (text.isEmpty) return;
    if (text == _savedText) return;
    final owner = _textOwner;
    final photoText = ref.read(photoTextKeptProvider) ? _photoText.text : null;
    // The account changed or a wipe began since: these words are not sent
    // and not saved for the next one.
    bool stale() =>
        owner != currentCaptureOwnerRef() || BackupLifecycle.isWiping;

    // Owner rule 2026-10-23: AI is offered only while the provider is live
    // (entry points are hidden otherwise). When it is, the SERVER decides
    // (1-day/20-entry trial, then paid subscribers only) and an
    // entitlement_required answer opens the paywall below.
    final aiAvailable = await ref.read(aiAvailableProvider.future);
    if (!mounted) return;
    if (stale()) return;
    if (!aiAvailable) {
      setState(() => _statusMessage = aiGatewayMessage(l10n, 'unavailable'));
      return;
    }

    _submitting = true;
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
      final sharing = parseService.requiresSharing
          ? await requestAiTextSharing(
              context,
              ref,
              AiTextTask.journalExtract,
              input.gatewayText,
              beforeDialog: () {
                _asking = true;
                if (mounted) setState(() => _isProcessing = false);
              },
            )
          : null;
      _asking = false;
      if (!mounted) return;
      if (parseService.requiresSharing && sharing == null) {
        setState(() => _isProcessing = false);
        return;
      }
      setState(() => _isProcessing = true);
      final result = sharing != null
          ? await parseService.parseApproved(input, sharing)
          : await parseService.parse(input);

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        if (stale()) _statusMessage = null;
      });
      if (stale()) return;
      // 2. Always review before writing
      bool approved = true;
      String? profile;
      try {
        profile = await ref.read(currencyCodeProvider.future);
      } catch (_) {}
      if (!mounted) return;
      // L2-061: the text the model read; what has no source in it is asked.
      final source = aiAnswerSourceFor(
        context,
        input,
        profileCurrency: profile,
      );
      {
        // Remote confidence never authorizes a database write. Always review.
        String symbol = '';
        try {
          symbol = await ref.read(currencySymbolProvider.future);
        } catch (_) {}
        if (!mounted) return;
        if (stale()) {
          setState(() => _statusMessage = null);
          return;
        }
        _asking = true;
        approved = await AiConfirmationSheet.show(
          context,
          result,
          source: source,
          currencySymbol: symbol,
          photoText: photoText,
        );
        _asking = false;
      }

      if (!mounted) return;
      if (stale()) {
        setState(() => _statusMessage = null);
        return;
      }
      if (!approved) {
        setState(() {
          _isProcessing = false;
          _statusMessage = l10n.aiJournalStatusCancelled;
        });
        return;
      }

      // 3. Apply
      setState(() {
        _isProcessing = true;
        _statusMessage = l10n.aiJournalStatusApplying;
      });
      final container = ProviderScope.containerOf(context, listen: false);
      final applyService = ref.read(aiEntryApplyServiceProvider);
      // The user already approved these actions. Leaving the screen must not
      // drop that write; owner safety is the grant (account/session/epoch),
      // BackupLifecycle (wipe/restore) and the finance owner inside apply().
      void checkWrite() {
        if (sharing != null) parseService.checkApproved(input, sharing);
      }

      var textNotKept = false;
      final count = await applyService.apply(
        result,
        source: source,
        checkCurrent: checkWrite,
        photoText: photoText,
        onPhotoTextNotKept: () => textNotKept = true,
      );

      if (count > 0) {
        // v2 kapı-3: AiEntryApplyService çalışma logu da yazabildiği için
        // eğitim analitiği (30 günlük istatistik) tazelenir (denetim 2026-07-29).
        invalidateEducationProviders(container.invalidate);
        container.invalidate(aiSleepMinutesProvider);
        container.invalidate(sleepEntriesProvider);
        invalidateFinanceProviders(container.invalidate);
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

      // The sheet said the text is kept; when that failed it stays here.
      final promised =
          photoText != null &&
          photoTextEntryOf(result, source.check(result).canSave) != null;
      if (promised && textNotKept) {
        if (_controller.text == originalText) {
          setState(() => _savedText = text);
        }
        return;
      }
      if (_controller.text == originalText) _controller.clear();

      // Auto-dismiss after success
      Future.delayed(const Duration(seconds: 2), () {
        // Not a page opened over this one meanwhile.
        if (mounted &&
            _controller.text.isEmpty &&
            (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop();
        }
      });
    } on HealthValueNotAllowed {
      // Told already, and nothing failed: the text stays.
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = null;
      });
    } on AiGatewayException catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage =
            e.code == 'entitlement_required' || isConsentCardCase(e)
            ? null
            : aiGatewayMessage(l10n, e.code);
      });
      if (e.code == 'entitlement_required') {
        await showPaywall(context, contextLabel: l10n.paywallLabelAiJournal);
      } else {
        await showConsentCardIfNeeded(context, e);
      }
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
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        // LIFE-177c: mapper text only; the raw cause is not shown here.
        _statusMessage = '❌ ${appFailureMessage(l10n, appFailureFrom(e, st))}';
      });
    } finally {
      _asking = false;
      _submitting = false;
    }
  }

  /// L2-065: the corrected text of a photo goes into the field, after what
  /// is there; nothing is saved until the person sends it.
  Future<void> _readPhoto() async {
    final text = await openImageTextScreen(context);
    if (!mounted || text == null || text.isEmpty) return;
    final now = _controller.text.trimRight();
    _controller.text = now.isEmpty ? text : '$now\n$text';
    _photoText.addedAtEnd(text.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photoEntry = ref.watch(imageTextEntryProvider);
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
        actions: [
          if (photoEntry)
            IconButton(
              key: const Key('aiJournal.readPhoto'),
              tooltip: l10n.imageTextEntry,
              icon: const Icon(Icons.document_scanner_outlined),
              onPressed: _isProcessing ? null : _readPhoto,
            ),
        ],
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
                child: LayoutBuilder(
                  builder: (context, box) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: LifePalette.of(context).bgInset,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: LifePalette.of(context).line,
                            ),
                          ),
                          child: TextField(
                            key: ValueKey(_fieldNo),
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
                      // L2-097: the person's own past records that share words; only
                      // in the room the field leaves (keyboard up on a small phone).
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: (box.maxHeight - 96).clamp(0.0, 96.0),
                        ),
                        child: SingleChildScrollView(
                          child: RelatedRecordsLine(draft: _controller),
                        ),
                      ),
                    ],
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
                onPressed: _isProcessing || _savedText != null ? null : _submit,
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
