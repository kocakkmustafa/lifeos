import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        CaptureDay,
        captureDayOf,
        captureExplicitCurrencyCode,
        splitCaptureSegments;
import 'package:lifeos/domain/compute/receipt_parser.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/shared/capture_day_order.dart';
import 'package:lifeos/shared/widgets/ai_safety.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/chat_session_writes.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart'
    show CandidateWriteOutcome;
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/chat_best_effort.dart';
import 'package:lifeos/features/chat/chat_strings.dart';
import 'package:lifeos/features/chat/local_chat_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/features/chat/local_lifestyle_intent.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart'
    show lifestyleActivitiesProvider;
import 'package:lifeos/features/chat/local_pss10_intent.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart'
    show pss10RepoProvider, pss10ResultsProvider;
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart'
    show quarterlyPlanProvider, quarterlyPlanRepositoryProvider;
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart'
    show medsManagementProvider, medsManagementRepoProvider;
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart'
    show habitProvider, habitRepositoryProvider;
import 'package:lifeos/app/di/repository_providers.dart'
    show healthWriteRepositoryProvider;
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart'
    show kBloodMarkers;
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;
import 'package:lifeos/features/brain/mood_brain_controller.dart'
    show moodHistoryProvider, moodTodayProvider;
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show brainCrossMetricInsightsProvider;
import 'package:lifeos/features/health/providers/health_detail_providers.dart'
    show sleepEntriesProvider;
import 'package:lifeos/features/today/domain/today_priority_providers.dart'
    show todayPriorityCardsProvider;
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show todayDateProvider;
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';
import 'package:lifeos/shared/widgets/consent_required_card.dart';

part 'chat_page_erase.dart';
part 'chat_page_local_life.dart';
part 'chat_page_models.dart';
part 'chat_page_route.dart';
part 'chat_page_view.dart';

/// LifeOS sohbeti — TAM sayfa (LIFE-UI-01). Mevcut AI hattı aynen kullanılır:
/// AiParseService + metin paylaşım onayı + AiEntryApplyService; ağ, istek biçimi
/// ve gizlilik kapıları değişmedi. Yapay zekâ kapalıyken yazılan not yalnız
/// yerelde saklanır (ChatPendingStore), ağ çağrısı yapılmaz.
/// Açık [ChatPage] sayısı; paylaşım/"anlat" girişi sohbet zaten açıksa rotayı
/// değiştirmez (açık sohbeti, taslağı ve dinlemeyi yok etmez).
final chatPageOpenCount = ValueNotifier<int>(0);

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key, this.createVoiceService});

  final VoiceRecordingService Function()? createVoiceService;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _ctrl = TextEditingController();

  /// L2-054: the one confirm strip of this surface; made only while the
  /// story slice is on.
  late final ConfirmStrip? _strip = kStorySlice ? _newStrip() : null;

  static ConfirmStrip _newStrip() {
    final kinds = StoryKinds.live();
    return ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: currentCaptureOwnerRef,
        // The gate's journal reader comes with its journal; until then a
        // repeated key is never answered "saved" (the item stays open).
        isUndone: (_) async => throw UnsupportedError('journal reader'),
      ),
      kinds: kinds,
    );
  }

  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  VoiceRecordingService? _voice;
  bool _listening = false;
  bool _voiceStarting = false;
  bool _busy = false;
  bool _promptShown = false;

  /// L2-054: notes whose write had started, already shown this session.
  final _toldStarted = <String>{};

  /// L2-054: notes whose write runs now (one at a time per note) and notes
  /// the person sent again after "may already be saved".
  final _writingNotes = <String>{};
  final _retriedNotes = <String>{};

  /// LIFE-UI-08d: sürmekte olan PSS-10 sohbet akışının yanıtları (null = yok).
  List<int>? _pss;
  String _pssTrigger = '';

  /// LIFE-UI-08e: bu oturumda sohbetle yazılan kayıtlar (yalnız bellek).
  final _writes = <ChatWrite>[];
  _PendingEdit? _pendingEdit;

  /// En son sohbetle yazılan kaydın türü; izlenmeyen türler (su, uyku, harcama,
  /// ruh hâli, tahlil…) için [EditKind.multi]. Düzelt/sil bunu DEĞİŞTİRMEZ.
  EditKind? _lastWriteKind;

  /// Günü yanıt bekleyen türler: bugünden başka gün söyleyip miktarı ya da günü
  /// sorulan mesaj ("dün su içtim"). O türden günsüz kayıt, gün yanıtlanana
  /// kadar sessizce bugüne yazılmaz. Taslakla birlikte saklanır.
  ChatOpenDays get _openDays => ref.read(chatOpenDaysProvider.notifier);
  OpenDays get _openDay => ref.read(chatOpenDaysProvider);

  @override
  void initState() {
    super.initState();
    // LIFE-UI-12: rotadan çıkınca yarım taslak bellekte korunur, dönünce gelir.
    _ctrl.text = ref.read(chatDraftProvider);
    // Taslak yoksa eski konuşmanın gün sorusu da geri gelmez.
    if (_ctrl.text.trim().isEmpty) {
      Future.microtask(() {
        if (mounted) _openDays.clear();
      });
    }
    _ctrl.addListener(() {
      ref.read(chatDraftProvider.notifier).set(_ctrl.text);
      setState(() {});
    });
    _ownerRevision = BackupLifecycle.revision;
    BackupLifecycle.changes.addListener(_ownerChanged);
    chatPageOpenCount.value++;
  }

  /// LIFE-UI-09c: hesap/kapsam değişince giriş alanındaki (paylaşılan olabilir)
  /// taslak ile bekleyen paylaşım/"anlat" istekleri bir sonraki hesaba geçmez.
  late int _ownerRevision;

  void _ownerChanged() {
    final revision = BackupLifecycle.revision;
    if (!mounted || revision == _ownerRevision) return;
    _ownerRevision = revision;
    _epoch++;
    _busy = false;
    _ctrl.clear();
    _openDays.clear();
    _deletePhotos();
    // LIFE-UI-12: önceki hesabın açık onay kartları sonraki hesaba yazamaz.
    // Konuşma, yarım PSS-10, bekleyen düzenleme ve oturum yazım günlüğü de
    // sıfırlanır: yeni hesap öncekinin konuşmasını görmez.
    setState(() {
      for (final m in _msgs) {
        final card = m.card;
        if (card != null && card.state == _CardState.busy) {
          card.state = _CardState.dismissed;
        }
      }
      _msgs.clear();
      _pss = null;
      _pssTrigger = '';
      _pendingEdit = null;
      _writes.clear();
      _lastWriteKind = null;
      _promptShown = false;
    });
    // Sürmekte olan dikte de kapanır; metni yeni hesaba yazılmaz.
    if (_listening) {
      setState(() => _listening = false);
      unawaited(_voice?.stopListening());
    }
  }

  /// LIFE-UI-09c: paylaşım menüsü metni + "anlat" isteği. Yalnız sayfa görünür
  /// ve uygulama kilidi açıkken (TickerMode etkin) tüketilir; kilit arkasında
  /// bellekte bekler, mikrofon açılmaz. Metin yalnız TASLAK olarak giriş
  /// alanına yazılır, kendiliğinden gönderilmez.
  void _consumeLaunchRequests() {
    if (!TickerMode.valuesOf(context).enabled || BackupLifecycle.isWiping) {
      return;
    }
    final inbox = ref.read(sharedCaptureInboxProvider.notifier);
    if (inbox.pending && !_busy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _busy || BackupLifecycle.isWiping) return;
        final draft = inbox.consume();
        if (draft == null) return;
        final cur = _ctrl.text.trim();
        _ctrl.text = cur.isEmpty ? draft : '$cur\n$draft';
        _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      });
    }
    final voice = ref.read(voiceCaptureRequestProvider.notifier);
    if (voice.pending) {
      if (_listening || _voiceStarting) {
        // Dinleme sürerken gelen istek BEKLEMEZ, düşer: kullanıcı durdurunca
        // mikrofon kendiliğinden yeniden açılmaz.
        voice.consume();
      } else if (!_busy) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || BackupLifecycle.isWiping) return;
          if (_listening || _voiceStarting) {
            voice.consume();
            return;
          }
          if (voice.consume()) unawaited(_toggleVoice());
        });
      }
    }
  }

  @override
  void dispose() {
    chatPageOpenCount.value--;
    BackupLifecycle.changes.removeListener(_ownerChanged);
    final v = _voice;
    if (v != null) unawaited(v.dispose());
    _deletePhotos();
    _ctrl.dispose();
    _strip?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Hesap/kapsam sürümü; her değişimde artar. Uçuştaki akışlar başladıkları
  /// sürümü ve owner'ı zone değeri olarak taşır; uyuşmazsa sonuçları atılır.
  int _epoch = 0;

  Future<T> _runFlow<T>(Future<T> Function() body) => runZoned(
    body,
    zoneValues: {#chatEpoch: _epoch, #chatOwner: currentCaptureOwnerRef()},
  );

  /// Çalışan akış, başladığı hesaptan farklı bir hesapta mı (ya da silme)?
  bool get _flowStale {
    final e = Zone.current[#chatEpoch];
    if (e is! int) return false;
    return e != _epoch ||
        BackupLifecycle.isWiping ||
        Zone.current[#chatOwner] != currentCaptureOwnerRef();
  }

  /// Kart durumunu değiştirir (görünüm uzantısı `setState` çağıramaz).
  void _setCard(VoidCallback change) => setState(change);

  /// Gönderim sayacı ([_Card.turn]).
  int _turn = 0;

  void _add(_Msg m) {
    if (!mounted || _flowStale) return;
    m.card?.turn = _turn;
    setState(() => _msgs.add(m));
    final spoken = m.text;
    // Uygulama kilitliyken (AppLockGate: Offstage + TickerMode kapalı +
    // ExcludeSemantics) ya da sohbet görünmezken duyuru YOK: doğrudan duyuru
    // o korumaları aşar ve kişisel içeriği kilit ekranında sesli okur.
    if (m.who == _Who.assistant &&
        spoken != null &&
        spoken.isNotEmpty &&
        TickerMode.valuesOf(context).enabled) {
      // Ekran okuyucu: asistan yanıtı yeni geldiğinde duyurulur.
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          spoken,
          Directionality.of(context),
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: LifeMotion.of(context, LifeMotion.tab),
          curve: LifeMotion.curve,
        );
      }
    });
  }

  Future<bool> _aiOn() async {
    try {
      return await ref.read(aiAvailableProvider.future);
    } catch (_) {
      return false;
    }
  }

  // ── Gönder ────────────────────────────────────────────────────────
  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy) return;
    _ctrl.clear();
    await _handle(text);
  }

  Future<void> _handle(String text, {String? pendingId, DateTime? refDate}) =>
      _runFlow(() => _handleImpl(text, pendingId: pendingId, refDate: refDate));

  Future<void> _handleImpl(
    String text, {
    String? pendingId,
    DateTime? refDate,
  }) async {
    _turn++;
    final s = ChatStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final dayFirst = _dayFirst;
    // GÜVENLİK (F4): kriz ifadesi AI kapalıyken de en başta yakalanır. Metin
    // ne baloncuğa, ne bekleyen notlara yazılır ne de AI'ya/ağa gider; yalnız
    // yerel destek kartı gösterilir.
    if (looksLikeCrisis(text)) {
      // PSS-10 akışı sürüyorsa kesilir; yanıtlar kaydedilmez.
      _pss = null;
      FocusScope.of(context).unfocus();
      await showCrisisSupport(context);
      return;
    }
    if (pendingId == null) _add(_Msg.text(_Who.user, text));
    if (_pss != null && pendingId == null) {
      _pssStep(text, s, l10n);
      return;
    }
    setState(() => _busy = true);
    try {
      if (!await _aiOn()) {
        if (pendingId != null) return;
        // LIFE-UI-08d: açık PSS-10 isteği → 10 madde sohbette sorulur.
        // Bekleyen düzelt seçimi varken PSS başlamaz (seçim yanıtı bekleniyor).
        if (_pendingEdit == null && wantsPss10(text)) {
          _pssStart(text, s, l10n);
          return;
        }
        await _routeLocal(text, s, dayFirst);
        return;
      }
      if (!mounted) return;
      final input = AiInput(
        sourceType: 'text',
        rawText: text,
        // Bekleyen not sonraki gün işlenirse göreli tarih ('bugün') notun
        // yazıldığı güne göre okunur.
        createdAt: refDate ?? ref.read(clockProvider).now(),
        localId: const Uuid().v4(),
      );
      final parse = ref.read(aiParseServiceProvider);
      final grant = parse.requiresSharing
          ? await requestAiTextSharing(
              context,
              ref,
              AiTextTask.journalExtract,
              input.gatewayText,
            )
          : null;
      if (!mounted) return;
      if (parse.requiresSharing && grant == null) return;
      final result = grant != null
          ? await parse.parseApproved(input, grant)
          : await parse.parse(input);
      if (!mounted) return;
      if (result.actions.every((a) => a.type == 'unknown')) {
        // Bekleyen not kullanıcıya sorulmadan silinmez ("Notu sil" ya da kalır).
        _add(_Msg.text(_Who.assistant, s.noRecords, deleteId: pendingId));
        return;
      }
      final day = ref.read(clockProvider).now();
      // L2-061: her model satırı kişinin metnine karşı denetlenir; metinde
      // kaynağı olmayan alan (gün dahil) kartta sorulur.
      final source = aiAnswerSourceFor(
        context,
        input,
        profileCurrency: ref.read(currencyCodeProvider).asData?.value,
        // The card, its live check and the write check read one clock.
        now: day,
      );
      final verdict = source.check(result);
      _add(
        _Msg.card(
          _Card(
            original: text,
            ai: result,
            aiSource: source,
            // Modelin günü metinde yazan günlerden biri değilse sorulur.
            aiAsk: {
              for (final g in verdict.gaps)
                if (g.field == SourceField.day &&
                    !g.blocked &&
                    !verdict.refused.contains(g.row) &&
                    result.actions[g.row].type != 'unknown')
                  g.row,
            },
            input: input,
            grant: grant,
            pendingId: pendingId,
            day: day,
          ),
        ),
      );
    } on AiGatewayException catch (e) {
      if (!mounted) return;
      if (e.code == 'entitlement_required') {
        await showPaywall(context, contextLabel: l10n.paywallLabelAiJournal);
      } else if (!await showConsentCardIfNeeded(context, e)) {
        if (!mounted) return;
        _add(_Msg.text(_Who.assistant, aiGatewayFailureText(l10n, e)));
      }
    } on AiParseException catch (e) {
      _add(
        _Msg.text(
          _Who.assistant,
          e.isCloudDisabled ? l10n.aiJournalCloudDisabled : e.message,
        ),
      );
    } catch (_) {
      _add(_Msg.text(_Who.assistant, s.failedBeforeWrite));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ── PSS-10 akışı (LIFE-UI-08d) ───────────────────────────────────
  String _pssOption(AppLocalizations l10n, int i) => [
    l10n.healthPss10OptionNever,
    l10n.healthPss10OptionAlmostNever,
    l10n.healthPss10OptionSometimes,
    l10n.healthPss10OptionFairlyOften,
    l10n.healthPss10OptionVeryOften,
  ][i];

  String _pssItem(AppLocalizations l10n, int i) => [
    l10n.healthPss10Question1,
    l10n.healthPss10Question2,
    l10n.healthPss10Question3,
    l10n.healthPss10Question4,
    l10n.healthPss10Question5,
    l10n.healthPss10Question6,
    l10n.healthPss10Question7,
    l10n.healthPss10Question8,
    l10n.healthPss10Question9,
    l10n.healthPss10Question10,
  ][i];

  void _pssAskCurrent(ChatStrings s, AppLocalizations l10n) {
    final i = _pss!.length;
    _add(_Msg.text(_Who.assistant, s.pssQuestion(i + 1, _pssItem(l10n, i))));
  }

  void _pssStart(String text, ChatStrings s, AppLocalizations l10n) {
    _pendingEdit = null;
    _pss = <int>[];
    _pssTrigger = text;
    final scale = [
      for (var i = 0; i < 5; i++) '$i ${_pssOption(l10n, i)}',
    ].join(' · ');
    _add(_Msg.text(_Who.assistant, s.pssIntro(scale)));
    _pssAskCurrent(s, l10n);
  }

  void _pssStep(String text, ChatStrings s, AppLocalizations l10n) {
    final answers = _pss!;
    if (isPss10Cancel(text)) {
      _pss = null;
      _add(_Msg.text(_Who.assistant, s.pssCancelled));
      return;
    }
    final a = parsePss10Answer(
      text,
      localizedLabels: [for (var i = 0; i < 5; i++) _pssOption(l10n, i)],
    );
    if (a == null) {
      // Uydurma/varsayılan yok: aynı madde yeniden sorulur.
      _add(_Msg.text(_Who.assistant, s.pssInvalid));
      _pssAskCurrent(s, l10n);
      return;
    }
    answers.add(a);
    if (answers.length < PSS10Questions.itemCount) {
      _pssAskCurrent(s, l10n);
      return;
    }
    _pss = null;
    final total = pss10Total(answers);
    final result = PSS10Result(
      id: const Uuid().v4(),
      date: DateTime.now(),
      responses: List<int>.unmodifiable(answers),
      totalScore: total,
    );
    _add(
      _Msg.card(
        _Card(
          original: _pssTrigger,
          day: result.date,
          health: _HealthItem(
            heading: s.pssCardTitle(total),
            rows: [
              for (var i = 0; i < answers.length; i++)
                s.pssRow(i + 1, answers[i], _pssOption(l10n, answers[i])),
              s.pssTotalRow(total),
            ],
            write: () async {
              // Onay anında yazılır; aynı kart/id ikinci kez çift kayıt üretmez.
              // Sayfa kapanmış olabilir: ref yerine kapsayıcıyla tazele.
              final container = ProviderScope.containerOf(
                context,
                listen: false,
              );
              await ref.read(pss10RepoProvider).save(result);
              container.invalidate(pss10ResultsProvider);
              return true;
            },
          ),
        ),
      ),
    );
  }

  // ── Onay kartı ────────────────────────────────────────────────────
  Future<void> _approve(_Card c) async {
    if (c.state != _CardState.idle || c.dayMissing) return;
    final s = ChatStrings.of(context);
    final startRevision = BackupLifecycle.revision;
    final startOwner = currentCaptureOwnerRef();
    bool stale() =>
        !mounted ||
        BackupLifecycle.isWiping ||
        startRevision != BackupLifecycle.revision ||
        startOwner != currentCaptureOwnerRef();
    setState(() => c.state = _CardState.busy);
    // L2-054: a pending note is marked BEFORE its records are written; after
    // a cut it is never written again by itself (see _processPending).
    final note = c.pendingId;
    // One write of a note at a time, whatever card of it is approved.
    if (note != null && !_writingNotes.add(note)) {
      setState(() => c.state = _CardState.idle);
      return;
    }
    if (note != null &&
        !await _markNote(note, on: true, again: _retriedNotes.contains(note))) {
      _writingNotes.remove(note);
      if (stale()) return _revoke(c);
      setState(() {
        c.state = _CardState.idle;
        c.result = s.failedBeforeWrite;
      });
      return;
    }
    try {
      final n = await _runFlow(
        () => c.health != null
            ? _applyHealth(c)
            : c.ai != null
            ? _applyAi(c)
            : _applyCandidates(c, startOwner, startRevision),
      );
      // Hesap/kapsam değişti ya da silme başladı: eski sonuç UI'ya sızmaz.
      if (stale()) return _revoke(c);
      if (n > 0 && note != null) {
        await ref.read(chatPendingNotesProvider.notifier).remove(note);
        _retriedNotes.remove(note);
      } else if (note != null) {
        // Nothing was written (one transaction): the note is free again.
        await _markNote(note, on: false);
      }
      if (n > 0 && c.askDay) {
        _openDays.kinds(
          answered: {
            for (final x in c.candidates ?? const <CaptureCandidate>[]) x.kind,
          },
        );
        _openDays.labs(answered: {?c.health?.lab});
      }
      setState(() {
        c.state = n > 0 ? _CardState.done : _CardState.idle;
        c.result = n > 0
            ? (c.health?.okText ?? s.applied(n))
            : (c.health?.edit == true ? s.editNotDone : s.nothingApplied);
      });
    } on MoodReplaceNeeded catch (e) {
      // Hiçbir şey yazılmadı: geçmiş ruh hâli yalnız ayrı onayla değişir.
      if (stale()) return _revoke(c);
      if (note != null) await _markNote(note, on: false);
      setState(() {
        c.applyStarted = false;
        c.moodSwap = e;
        c.state = _CardState.idle;
      });
    } on _EraseNotDone catch (e) {
      if (stale()) return _revoke(c);
      final w = c.health?.edits;
      setState(() {
        // Kayıt bittiyse kart da biter; vazgeçilecek bir şey kalmadı.
        c.state = w == null || _writes.contains(w)
            ? _CardState.idle
            : _CardState.dismissed;
        c.result = e.text;
      });
    } on CaptureCurrencyChanged {
      if (stale()) return _revoke(c);
      if (note != null) await _markNote(note, on: false);
      final profile = ref.read(currencyCodeProvider).asData?.value;
      setState(() {
        c.state = _CardState.idle;
        c.result =
            _currencyNote(c, profile) ?? NehirB.of(context).currencyMismatch;
      });
    } catch (_) {
      if (stale()) return _revoke(c);
      setState(() {
        if (c.applyStarted) {
          // Bazı kayıtlar yazılmış olabilir: kart kapanır, yeniden onay yok.
          c.state = _CardState.dismissed;
          c.result = AppLocalizations.of(context)!.todayCaptureUncertain;
        } else {
          c.state = _CardState.idle;
          c.result = s.failedBeforeWrite;
        }
      });
      // A note's mark stays: its write may have begun (shown after a cut).
    } finally {
      if (note != null) _writingNotes.remove(note);
    }
  }

  /// L2-054: the visible undo of a done card. Erases exactly the records
  /// this card wrote, one at a time, with the owner they were written for;
  /// says what really happened.
  Future<void> _undoCard(_Card c) async {
    final ws = c.undoable(_writes);
    if (c.state != _CardState.done || c.undoing || ws.isEmpty) return;
    final s = ChatStrings.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => c.undoing = true);
    String? fail;
    for (final w in ws) {
      if (w.ownerRef != currentCaptureOwnerRef()) {
        fail = s.editBlocked;
        break;
      }
      try {
        await _oneAtATime(w, s, () async {
          await _eraseRecord(w, s, container);
          return true;
        });
      } on _EraseNotDone catch (e) {
        fail = e.text;
        break;
      } on Object {
        fail = w.eraseStarted ? s.eraseUnfinished : s.eraseNotStarted;
        break;
      }
    }
    if (!mounted) return;
    setState(() {
      c.undoing = false;
      c.result = fail ?? s.undone(ws.length);
      c.undoError = fail != null;
    });
  }

  void _revoke(_Card c) {
    if (mounted && c.state == _CardState.busy) {
      setState(() => c.state = _CardState.dismissed);
    }
  }

  /// LIFE-UI-08b: onaylanan tahlil kaydını yazar; ekranın okuduğu sağlayıcıyı
  /// tazeler.
  Future<int> _applyHealth(_Card c) async {
    if (BackupLifecycle.isWiping) return 0;
    final container = ProviderScope.containerOf(context, listen: false);
    final ok = await c.health!.write();
    if (ok) {
      container.invalidate(bloodworkEntriesProvider);
      final t =
          c.health!.trackOn?.call(c.recordDay ?? c.day) ?? c.health!.track;
      if (mounted && !_flowStale) {
        if (t != null) _writes.add(t);
        if (t != null && !c.health!.edit && kRecordKinds.contains(t.kind)) {
          c.writes = [t];
        }
        if (!c.health!.edit) _lastWriteKind = t?.kind ?? EditKind.multi;
      }
    }
    return ok ? 1 : 0;
  }

  // ── LIFE-UI-08e: düzelt / sil ────────────────────────────────────
  void _cancelEditCard(_Card c) {
    if (c.state != _CardState.idle) return;
    setState(() => c.state = _CardState.dismissed);
    _add(
      _Msg.text(
        _Who.assistant,
        _cancelText([c.health?.edits], ChatStrings.of(context)),
      ),
    );
  }

  bool _hasOpenEditCard() => _msgs.any(
    (m) =>
        m.card != null &&
        m.card!.health?.edit == true &&
        m.card!.state == _CardState.idle,
  );

  /// true = işlendi (kart/soru/ret mesajı eklendi). Yazma YALNIZ onayda.
  Future<bool> _handleLocalEdit(String text, ChatStrings s) async {
    final pend = _pendingEdit;
    if ((pend != null || _hasOpenEditCard()) && isEditCancel(text)) {
      final open = [
        for (final m in _msgs)
          if (m.card case final c?
              when c.health?.edit == true && c.state == _CardState.idle)
            c,
      ];
      setState(() {
        _pendingEdit = null;
        for (final c in open) {
          c.state = _CardState.dismissed;
        }
      });
      final of = [for (final c in open) c.health?.edits, ...?pend?.candidates];
      _add(_Msg.text(_Who.assistant, _cancelText(of, s)));
      return true;
    }
    if (pend != null) {
      _pendingEdit = null;
      final i = pickEditChoice(text, [
        for (final w in pend.candidates) w.label,
      ]);
      if (i != null) {
        await _editCard(pend.candidates[i], pend.intent, s);
        return true;
      }
      // Seçim değil: yeni bir istek ya da başka mesaj; normal yola devam.
      if (RegExp(r'^\s*\d{1,3}\s*[.)]?\s*$').hasMatch(text)) {
        final started = pend.candidates.any((w) => w.eraseStarted);
        _add(
          _Msg.text(
            _Who.assistant,
            started ? s.eraseUnfinished : s.editChoiceDropped,
          ),
        );
        return true;
      }
    }
    final intent = parseLocalEdit(
      text,
      knownNames: [for (final w in _writes) w.label],
    );
    if (intent == null) return false;
    if (intent.bulk) {
      _add(_Msg.text(_Who.assistant, s.editBulk));
      return true;
    }
    if (intent.kind == EditKind.multi) {
      _add(_Msg.text(_Who.assistant, s.editMulti));
      return true;
    }
    if (intent.op == EditOp.fix && intent.kind == EditKind.any) {
      _add(_Msg.text(_Who.assistant, s.editNeedKind));
      return true;
    }
    if (intent.kind != EditKind.any &&
        !(intent.op == EditOp.delete ? kDeletableKinds : kEditableKinds)
            .contains(intent.kind)) {
      _add(
        _Msg.text(_Who.assistant, s.editUnsupported(intent.kind, intent.op)),
      );
      return true;
    }
    if (intent.op == EditOp.fix) {
      if (intent.kind == EditKind.gratitude) {
        _add(
          _Msg.text(_Who.assistant, s.editUnsupported(intent.kind, intent.op)),
        );
        return true;
      }
      if (intent.kind == EditKind.habit) {
        _add(
          _Msg.text(_Who.assistant, s.editUnsupported(intent.kind, intent.op)),
        );
        return true;
      }
      if (intent.kind == EditKind.med && intent.newDose == null) {
        _add(_Msg.text(_Who.assistant, s.editNeedDose));
        return true;
      }
      if (intent.kind == EditKind.goal &&
          (intent.newNumber == null || intent.newNumber! <= 0)) {
        _add(_Msg.text(_Who.assistant, s.editNeedNumber));
        return true;
      }
    }
    // "Az önceki/son kayıt" (tür belirtilmedi): en yeni yazım izlenmeyen bir
    // türdeyse (su, uyku, harcama, tahlil…) başka türden aday ÇIKARILMAZ.
    final pool = [
      for (final w in _writes)
        if (intent.op == EditOp.delete ||
            w.kind == EditKind.med ||
            w.kind == EditKind.goal)
          w,
    ];
    // Önce cümlede adı geçen kayıt; ad yoksa son-tür filtresi.
    final named = namedCandidates(pool, intent.kind, intent.folded);
    var kindFilter = intent.kind;
    if (named.isEmpty &&
        intent.op == EditOp.delete &&
        intent.kind == EditKind.any) {
      final last = _lastWriteKind;
      if (last == EditKind.multi) {
        _add(_Msg.text(_Who.assistant, s.editLastUntracked));
        return true;
      }
      if (last != null) kindFilter = last;
    }
    final cands = named.isNotEmpty
        ? named
        : editCandidates(pool, kindFilter, intent.folded);
    if (cands.isEmpty) {
      _add(_Msg.text(_Who.assistant, s.editNone(intent.kind)));
      return true;
    }
    if (cands.length > 1) {
      _pendingEdit = _PendingEdit(intent, cands);
      _add(_Msg.text(_Who.assistant, s.editChoose(cands, intent.op)));
      return true;
    }
    await _editCard(cands.single, intent, s);
    return true;
  }

  /// Kaydı depodan yeniden okur; yoksa/değişmişse null (günlükten düşer).
  Future<Object?> _lookupWrite(ChatWrite w) async {
    switch (w.kind) {
      case EditKind.med:
        for (final e in ref.read(medsManagementRepoProvider).load()) {
          if (e.id == w.id &&
              e.isActive &&
              foldTr(e.name) == foldTr(w.label) &&
              foldTr(e.dose) == foldTr(w.dose)) {
            return e;
          }
        }
        return null;
      case EditKind.habit:
        final repo = ref.read(habitRepositoryProvider);
        await repo.ensureBoxOpen();
        for (final h in await repo.getHabits()) {
          if (h.id == w.id && foldTr(h.name) == foldTr(w.label)) return h;
        }
        return null;
      case EditKind.goal:
        final repo = ref.read(quarterlyPlanRepositoryProvider);
        for (final p in await repo.getAllPlans()) {
          for (final g in p.goals) {
            if (g.id == w.id &&
                g.title == w.label &&
                g.targetValue == w.target) {
              return (p, g);
            }
          }
        }
        return null;
      case EditKind.gratitude:
        final lines = await ref.read(chatGratitudeStoreProvider).readDay(w.day);
        final i = lines.indexWhere(
          (l) => foldTr(l).trim() == foldTr(w.label).trim(),
        );
        return i < 0 ? null : i;
      case EditKind.lifestyle:
        for (final a in ref.read(chatLifestyleStoreProvider).all()) {
          if (a.id == w.id && foldTr(a.title) == foldTr(w.label)) return a;
        }
        return null;
      default:
        // LIFE-UI-11: kayıt türleri; iz varsa var.
        if (!kRecordKinds.contains(w.kind)) return null;
        final left = await ref
            .read(captureRecordEraserProvider)
            .traces(_specOf(w));
        return left.isEmpty ? null : left;
    }
  }

  Future<void> _editCard(
    ChatWrite w,
    LocalEditIntent intent,
    ChatStrings s,
  ) async {
    Object? cur;
    try {
      // Yarım kalmış silmede ana kayıt gitmiş olabilir; kalanı yine silinir.
      cur = w.eraseStarted ? w : await _lookupWrite(w);
    } catch (_) {
      if (mounted) _add(_Msg.text(_Who.assistant, s.saveFailed));
      return;
    }
    if (!mounted) return;
    // Bu arada başka karttan silinmiş de olabilir.
    if (cur == null || !_writes.contains(w)) {
      final known = _writes.remove(w);
      _add(_Msg.text(_Who.assistant, known ? s.editChanged : s.eraseGone));
      return;
    }
    final del = intent.op == EditOp.delete;
    // Silmeyi kaskadla geri alınamaz hâle getirecek durumlar BURADA durur.
    if (del && w.kind == EditKind.habit) {
      final repo = ref.read(habitRepositoryProvider);
      if (repo.getLogsForHabit(w.id).isNotEmpty) {
        _add(_Msg.text(_Who.assistant, s.editHabitHasLogs));
        return;
      }
    }
    if (del && w.kind == EditKind.goal) {
      final g = (cur as (QuarterlyPlan, QuarterlyGoal)).$2;
      if (g.currentValue != 0 || g.weeklyMilestones.isNotEmpty) {
        _add(_Msg.text(_Who.assistant, s.editGoalProgress));
        return;
      }
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final newDose = intent.newDose;
    final newTarget = intent.newNumber;
    final toText = w.kind == EditKind.med
        ? newDose ?? ''
        : _num(newTarget ?? 0) + (w.unit.isEmpty ? '' : ' ${w.unit}');
    final rows = del
        ? [
            s.delRow(w),
            if (w.kind == EditKind.med) s.healthDeleteNote,
            if (kRecordKinds.contains(w.kind)) s.delTraces,
          ]
        : [
            s.fixRow(w, toText),
            if (w.kind == EditKind.med) s.healthDeleteNote.split('.').first,
          ];
    _add(
      _Msg.card(
        _Card(
          original: '',
          day: DateTime.now(),
          health: _HealthItem(
            edit: true,
            edits: w,
            title: del ? s.editDeleteTitle : s.editFixTitle,
            confirmLabel: del ? s.confirmDelete : s.confirmFix,
            okText: del ? s.deletedOk : s.fixedOk,
            rows: rows,
            write: () => _oneAtATime(w, s, () async {
              // Onay anında yeniden doğrula: hâlâ var mı, değişmemiş mi.
              final fresh = w.eraseStarted ? w : await _lookupWrite(w);
              if (fresh == null) {
                _writes.remove(w);
                return false;
              }
              switch (w.kind) {
                case EditKind.med:
                  final repo = ref.read(medsManagementRepoProvider);
                  final all = repo.load();
                  final e = fresh as MedManagementModel;
                  await repo.saveAll(
                    del
                        ? [
                            for (final x in all)
                              if (x.id != e.id) x,
                          ]
                        : [
                            for (final x in all)
                              if (x.id == e.id)
                                x.copyWith(
                                  dose: newDose,
                                  updatedAt: DateTime.now(),
                                )
                              else
                                x,
                          ],
                  );
                  container.invalidate(medsManagementProvider);
                  if (del) {
                    _writes.remove(w);
                  } else {
                    w.dose = newDose!;
                  }
                case EditKind.habit:
                  final repo = ref.read(habitRepositoryProvider);
                  // Onay anında da: işaretli gün varsa kaskad silme yapılmaz.
                  if (repo.getLogsForHabit(w.id).isNotEmpty) return false;
                  await repo.deleteHabit(w.id);
                  container.invalidate(habitProvider);
                  _writes.remove(w);
                case EditKind.goal:
                  final repo = ref.read(quarterlyPlanRepositoryProvider);
                  final (p, g) = fresh as (QuarterlyPlan, QuarterlyGoal);
                  if (del &&
                      (g.currentValue != 0 || g.weeklyMilestones.isNotEmpty)) {
                    return false;
                  }
                  await repo.savePlan(
                    p.copyWith(
                      goals: del
                          ? [
                              for (final x in p.goals)
                                if (x.id != g.id) x,
                            ]
                          : [
                              for (final x in p.goals)
                                if (x.id == g.id)
                                  x.copyWith(targetValue: newTarget)
                                else
                                  x,
                            ],
                    ),
                  );
                  container.invalidate(quarterlyPlanProvider);
                  if (del) {
                    _writes.remove(w);
                  } else {
                    w.target = newTarget;
                  }
                case EditKind.gratitude:
                  final store = ref.read(chatGratitudeStoreProvider);
                  final lines = await store.readDay(w.day);
                  final i = fresh as int;
                  if (i >= lines.length ||
                      foldTr(lines[i]).trim() != foldTr(w.label).trim()) {
                    return false;
                  }
                  await store.writeDay(w.day, [...lines]..[i] = '');
                  _writes.remove(w);
                case EditKind.lifestyle:
                  if (!del) return false;
                  // Tek satırlık kayıt; türev/aday izi yok (AI/beyin yazımı yok).
                  await ref.read(chatLifestyleStoreProvider).delete(w.id);
                  container.invalidate(lifestyleActivitiesProvider);
                  _writes.remove(w);
                default:
                  if (!del || !kRecordKinds.contains(w.kind)) return false;
                  await _eraseRecord(w, s, container);
              }
              return true;
            }),
          ),
        ),
      ),
    );
  }

  Future<int> _applyAi(_Card c) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final parse = ref.read(aiParseServiceProvider);
    final apply = ref.read(aiEntryApplyServiceProvider);
    final grant = c.grant;
    final input = c.input!;
    final count = await apply.apply(
      c.ai!,
      source: c.aiSource!,
      checkCurrent: () {
        if (grant != null) parse.checkApproved(input, grant);
      },
    );
    if (count > 0) {
      if (mounted && !_flowStale) _lastWriteKind = EditKind.multi;
      invalidateEducationProviders(container.invalidate);
      container.invalidate(aiSleepMinutesProvider);
      container.invalidate(sleepEntriesProvider);
      invalidateFinanceProviders(container.invalidate);
    }
    return count;
  }

  Future<int> _applyCandidates(_Card c, String owner, int revision) async {
    if (BackupLifecycle.isWiping) return 0;
    final container = ProviderScope.containerOf(context, listen: false);
    final list = c.candidates!;
    final needs = list.any(captureCandidateNeedsCurrencyContext);
    final code = needs ? await ref.refresh(currencyCodeProvider.future) : null;
    // Kur yenilemesi sürerken hesap değiştiyse HİÇBİR depoya yazılmaz.
    if (!mounted ||
        BackupLifecycle.isWiping ||
        revision != BackupLifecycle.revision ||
        _flowStale ||
        owner != currentCaptureOwnerRef()) {
      return 0;
    }
    if (list.any((x) => !captureCandidateCurrencyMatches(x, code))) {
      throw CaptureCurrencyChanged();
    }
    final commit = ref.read(captureCommitProvider);
    // Onay kartına basıldı: aday açıkça onaylanır (canPersist şartı); eksik
    // alan varsa confirm() fırlatır, hiçbir şey yazılmaz.
    final at = DateTime.now();
    final approved = [for (final x in list) x.canPersist ? x : x.confirm(at)];
    c.applyStarted = true;
    final r = await commit.commit(
      approved,
      day: c.day,
      ownerRef: owner,
      currencyCode: code,
      replaceMood: c.moodSwap != null,
    );
    if (r.heldTwins.isNotEmpty && r.written == 0 && mounted) {
      _add(_Msg.text(_Who.assistant, ChatStrings.of(context).twinSkipped));
    }
    if (r.written > 0) {
      if (mounted && !_flowStale) {
        final before = _writes.length;
        final tracked = _trackCommitted(approved, r, c.day, owner);
        // L2-054: the card's visible undo erases exactly these records; only
        // when every record the card wrote is among them (else no undo: it
        // would leave a record and say all were taken back).
        final mine = _writes.sublist(before);
        final written = r.outcomes
            .where((o) => o == CandidateWriteOutcome.written)
            .length;
        c.writes = mine.length == written ? mine : const [];
        _lastWriteKind = tracked.length == 1 ? tracked.single : EditKind.multi;
      }
      invalidateFinanceProviders(container.invalidate);
      // Yazılan türün ekranı bayat kalmasın (Today mood kartı, Sağlık uyku
      // özeti, korelasyon, öncelik kartları); eski giriş çubuğuyla aynı küme.
      container.invalidate(moodTodayProvider);
      container.invalidate(moodHistoryProvider);
      container.invalidate(sleepEntriesProvider);
      container.invalidate(brainCrossMetricInsightsProvider);
      container.invalidate(todayPriorityCardsProvider);
    }
    return r.written;
  }

  static const _eraseToEdit = {
    EraseKind.water: EditKind.water,
    EraseKind.sleep: EditKind.sleep,
    EraseKind.expense: EditKind.expense,
    EraseKind.income: EditKind.income,
    EraseKind.mood: EditKind.mood,
    EraseKind.lab: EditKind.lab,
  };

  /// LIFE-UI-11: yazılan ölçüm/finans adaylarını oturum günlüğüne ekler (silme
  /// adayı). Dönen küme: izlenen türler.
  Set<EditKind> _trackCommitted(
    List<CaptureCandidate> approved,
    CaptureCommitResult r,
    DateTime day,
    String owner,
  ) {
    final kinds = <EditKind>{};
    for (var i = 0; i < approved.length && i < r.outcomes.length; i++) {
      if (r.outcomes[i] != CandidateWriteOutcome.written) continue;
      final cand = approved[i];
      final ek = eraseKindOf(cand.kind);
      final a = cand.amount;
      if (ek == null || a == null) continue;
      final unit = cand.unit ?? '';
      final kind = _eraseToEdit[ek]!;
      kinds.add(kind);
      _writes.add(
        ChatWrite(
          kind: kind,
          id: '',
          label:
              '${_num(a)} ${unit.isNotEmpty ? unit : (ek == EraseKind.water
                            ? 'ml'
                            : ek == EraseKind.sleep
                            ? 'h'
                            : '')}'
                  .trim(),
          amount: a,
          raw: cand.raw,
          candidateId: i < r.ids.length ? r.ids[i] : null,
          ownerRef: owner,
          // Silme, kaydın yazıldığı günde arar ("dün" → dün).
          day: _ymd(cand.date ?? day),
        ),
      );
    }
    return kinds;
  }

  static String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  CaptureRecordSpec _specOf(ChatWrite w) => CaptureRecordSpec(
    kind: _eraseToEdit.entries.firstWhere((e) => e.value == w.kind).key,
    day: DateTime.parse(w.day),
    amount: w.amount,
    raw: w.raw,
    candidateId: w.candidateId,
    ownerRef: w.ownerRef,
    labId: w.kind == EditKind.lab ? w.id : null,
  );

  Future<void> _fix(_Card c) async {
    if (c.state != _CardState.idle) return;
    final s = ChatStrings.of(context);
    final id = c.pendingId;
    // Önce metni kutuya geri yaz; yalnız yazılabildiyse bekleyen not silinir.
    final canRestore = _ctrl.text.isEmpty;
    setState(() {
      c.state = _CardState.dismissed;
      if (canRestore) {
        _ctrl.text = _fixText(c);
        _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      }
    });
    if (id != null && canRestore) {
      await ref.read(chatPendingNotesProvider.notifier).remove(id);
    }
    if (!mounted) return;
    _add(
      _Msg.text(
        _Who.assistant,
        id != null && !canRestore ? s.fixKeptPending : s.fixHint,
      ),
    );
  }

  Future<bool> _markNote(
    String id, {
    required bool on,
    bool again = false,
  }) async {
    try {
      return await ref
          .read(chatPendingNotesProvider.notifier)
          .markStarted(id, on: on, again: again);
    } on Object {
      return false;
    }
  }

  /// L2-054: a note whose write had started (the app was cut before it was
  /// removed) may already be saved: it is shown with "send again" and
  /// "delete", never written by itself. The next unmarked note is processed.
  Future<void> _processPending() async {
    final notes = ref.read(chatPendingNotesProvider);
    if (notes.isEmpty || _busy) return;
    final s = ChatStrings.of(context);
    for (final n in notes) {
      if (n.startedAt == null || !_toldStarted.add(n.id)) continue;
      _add(
        _Msg.text(
          _Who.assistant,
          s.pendingMaybeSaved(n.text),
          deleteId: n.id,
          retryId: n.id,
        ),
      );
    }
    final next = notes.where((n) => n.startedAt == null).firstOrNull;
    if (next == null) return;
    await _handle(next.text, pendingId: next.id, refDate: next.createdAt);
  }

  /// The person's word for a note that may already be saved: processed
  /// again as a new card (nothing is written before its approve).
  Future<void> _retryNote(String id) async {
    if (_busy) return;
    final n = ref
        .read(chatPendingNotesProvider)
        .where((x) => x.id == id)
        .firstOrNull;
    if (n == null || _writingNotes.contains(id)) return;
    // The mark stays until a card of it writes or nothing was written: a cut
    // in between still shows "may already be saved".
    _retriedNotes.add(id);
    await _handle(n.text, pendingId: n.id, refDate: n.createdAt);
  }

  // ── Ekle (+) ──────────────────────────────────────────────────────
  Future<void> _plus() async {
    final s = ChatStrings.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LifeGlass(
            level: GlassLevel.sheet,
            borderRadius: BorderRadius.circular(LifeTokens.radiusSheetTop),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (id, label, icon) in [
                  ('photo', s.photo, Icons.photo_camera_outlined),
                  ('receipt', s.receipt, Icons.receipt_long_outlined),
                  ('gallery', s.gallery, Icons.photo_library_outlined),
                ])
                  ListTile(
                    minTileHeight: kLifeTouchTarget,
                    leading: Icon(icon, color: LifePalette.of(ctx).accent),
                    title: Text(label, style: LifeType.body(ctx)),
                    onTap: () => Navigator.of(ctx).pop(id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    switch (choice) {
      case 'photo':
        await _pickPhoto(gallery: false);
      case 'gallery':
        await _pickPhoto(gallery: true);
      case 'receipt':
        await _scanReceipt();
    }
  }

  /// Bu konuşmada gösterilen fotoğraf kopyaları; sohbet kapanınca silinir.
  final _photos = <String>[];

  void _deletePhotos() {
    for (final path in _photos) {
      unawaited(AppTempFiles.deleteAfterUse(path));
    }
    _photos.clear();
  }

  Future<void> _pickPhoto({required bool gallery}) async {
    final svc = ref.read(photoCaptureServiceProvider);
    final epoch = _epoch;
    final owner = currentCaptureOwnerRef();
    final path = gallery ? await svc.pickFromGallery() : await svc.takePhoto();
    if (path == null) return;
    // Seçici açıkken hesap değiştiyse fotoğraf yeni hesabın sohbetine girmez.
    if (!mounted ||
        epoch != _epoch ||
        owner != currentCaptureOwnerRef() ||
        BackupLifecycle.isWiping) {
      return AppTempFiles.deleteAfterUse(path);
    }
    _photos.add(path);
    _add(_Msg.image(path));
    _add(_Msg.text(_Who.assistant, ChatStrings.of(context).photoReceived));
  }

  Future<void> _scanReceipt() async {
    if (_busy || BackupLifecycle.isWiping) return;
    final l10n = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (prefs.getBool(kReceiptScanRationaleSeenKey) != true) {
      final go = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(l10n.receiptScanRationaleTitle),
          content: Text(l10n.receiptScanRationaleBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(d).pop(false),
              child: Text(l10n.receiptScanCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(d).pop(true),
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
    setState(() => _busy = true);
    final ReceiptScanOutcome out;
    try {
      out = await ref
          .read(receiptScanServiceProvider)
          .scan(today: DateTime.now());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted || revision != BackupLifecycle.revision) return;
    final reading = out.reading;
    String? msg;
    switch (out.status) {
      case ReceiptScanStatus.cancelled:
        return;
      case ReceiptScanStatus.unavailable:
        msg = l10n.receiptScanUnavailable;
      case ReceiptScanStatus.noTotal:
        msg = l10n.receiptScanNoTotal;
      case ReceiptScanStatus.found:
        break;
    }
    final entry = reading == null
        ? null
        : receiptCaptureEntry(
            reading,
            fallbackLabel: l10n.receiptScanFallbackLabel,
          );
    if (msg != null || entry == null) {
      _add(_Msg.text(_Who.assistant, msg ?? l10n.receiptScanNoTotal));
      return;
    }
    final DateTime date = reading!.date ?? ref.read(todayDateProvider);
    final dateText = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
    _add(
      _Msg.card(
        _Card(
          original: '',
          day: date,
          note: reading.date != null
              ? l10n.receiptScanSheetDated(dateText)
              : l10n.receiptScanSheetUndated(dateText),
          candidates: [
            CaptureCandidate.fromCapturedEntry(
              entry,
              createdAt: DateTime.now(),
              source: CaptureSource.photoOcr,
              date: date,
            ),
          ],
        ),
      ),
    );
  }

  // ── Ses ───────────────────────────────────────────────────────────
  Future<void> _toggleVoice() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (_listening) {
      final t = (await _voice?.stopListening() ?? '').trim();
      if (!mounted) return;
      setState(() => _listening = false);
      if (t.isNotEmpty) {
        final cur = _ctrl.text.trim();
        _ctrl.text = cur.isEmpty ? t : '$cur $t';
        _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      }
      return;
    }
    if (_voiceStarting || _busy) return;
    setState(() => _voiceStarting = true);
    final startRevision = BackupLifecycle.revision;
    try {
      final v = _voice ??=
          (widget.createVoiceService ?? VoiceRecordingService.new)();
      final tag = Localizations.localeOf(context).toLanguageTag();
      final ok =
          await v.initialize() &&
          await v.startListening(localeId: tag) == SpeechListenResult.requested;
      if (!mounted) return;
      if (ok && startRevision != BackupLifecycle.revision) {
        // Başlarken hesap değişti: dikte kapatılır, yeni hesapta açık kalmaz.
        unawaited(v.stopListening());
      } else if (ok) {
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

  // ── Görünüm ───────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final s = ChatStrings.of(context);
    ref.watch(sharedCaptureInboxProvider);
    ref.watch(voiceCaptureRequestProvider);
    _consumeLaunchRequests();
    final pending = ref.watch(chatPendingNotesProvider);
    final aiAsync = ref.watch(aiAvailableProvider);
    final aiOn = aiAsync.asData?.value ?? false;
    if (aiOn && pending.isNotEmpty && !_promptShown) {
      _promptShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _add(_Msg.pendingPrompt(pending.length));
      });
    }
    final aiOff = aiAsync.hasValue && !aiOn;
    return Scaffold(
      backgroundColor: p.bgPrimary,
      resizeToAvoidBottomInset: true,
      body: AuroraBackdrop(
        child: LifeGlass(
          level: GlassLevel.sheet,
          borderRadius: BorderRadius.zero,
          padding: EdgeInsets.zero,
          child: SafeArea(
            child: Column(
              children: [
                _header(context, s, aiOff ? pending.length : 0),
                Expanded(
                  child: _msgs.isEmpty
                      ? _guide(context, s)
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          itemCount: _msgs.length + (_busy ? 1 : 0),
                          itemBuilder: (ctx, i) => i == _msgs.length
                              ? _bubble(
                                  ctx,
                                  _Who.assistant,
                                  Text(
                                    s.thinking,
                                    style: LifeType.caption(ctx),
                                  ),
                                )
                              : _msgView(ctx, _msgs[i], s),
                        ),
                ),
                if (_strip case final strip?)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .45,
                    ),
                    child: SingleChildScrollView(
                      child: ConfirmStripHost(
                        strip: strip,
                        ownerRefNow: currentCaptureOwnerRef,
                        inputOf: (t, o) => typedStoryInput(
                          t,
                          o,
                          appLanguage: Localizations.localeOf(
                            context,
                          ).languageCode,
                          profileCurrency: ref
                              .read(currencyCodeProvider)
                              .asData
                              ?.value,
                        ),
                      ),
                    ),
                  ),
                _composer(context, s, aiOff),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
