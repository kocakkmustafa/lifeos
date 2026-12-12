import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureExplicitCurrencyCode;
import 'package:lifeos/domain/compute/receipt_parser.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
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
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show todayDateProvider;
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';
import 'package:lifeos/shared/widgets/consent_required_card.dart';

enum _Who { user, assistant }

enum _CardState { idle, busy, done, dismissed }

/// Birden çok aday olduğunda kullanıcıdan seçim beklenen düzelt/sil isteği.
class _PendingEdit {
  _PendingEdit(this.intent, this.candidates);
  final LocalEditIntent intent;
  final List<ChatWrite> candidates;
}

class _Msg {
  _Msg.text(this.who, this.text, {this.deleteId})
    : image = null,
      card = null,
      pendingCount = 0;
  _Msg.image(this.image)
    : who = _Who.user,
      text = null,
      deleteId = null,
      card = null,
      pendingCount = 0;
  _Msg.card(this.card)
    : who = _Who.assistant,
      deleteId = null,
      text = null,
      image = null,
      pendingCount = 0;
  _Msg.aiOff()
    : who = _Who.assistant,
      deleteId = null,
      text = null,
      image = null,
      card = null,
      pendingCount = -1;
  _Msg.pendingPrompt(this.pendingCount)
    : who = _Who.assistant,
      deleteId = null,
      text = null,
      image = null,
      card = null;

  final _Who who;
  final String? text;
  final String? image;
  final _Card? card;
  final int pendingCount;

  /// Doluysa mesajda "Notu sil" düğmesi çıkar; kullanıcı seçmedikçe bekleyen
  /// not silinmez.
  final String? deleteId;
}

/// LIFE-UI-08b: sağlık kartı satırı; yazma YALNIZ onayda çağrılır.
class _HealthItem {
  _HealthItem({
    required this.rows,
    required this.write,
    this.track,
    this.edit = false,
    this.title,
    this.confirmLabel,
    this.okText,
    this.heading,
  });
  final List<String> rows;

  /// Doluysa kart başlığı (varsayılan "N kayıt çıkardım" yerine).
  final String? heading;

  /// Başarılı yazımdan sonra oturum günlüğüne eklenir (düzelt/sil adayı).
  final ChatWrite? track;

  /// LIFE-UI-08e: silme/düzeltme kartı (başlık, düğme ve sonuç metni özel).
  final bool edit;
  final String? title;
  final String? confirmLabel;
  final String? okText;

  /// true: yazıldı. Onaydan önce ASLA çağrılmaz.
  final Future<bool> Function() write;
}

/// Sohbetteki kayıt adayı kartı: ya AI eylemleri ya da cihazda okunan aday.
class _Card {
  _Card({
    required this.original,
    this.ai,
    this.input,
    this.grant,
    this.candidates,
    this.pendingId,
    this.health,
    this.note,
    required this.day,
  });
  final String original;

  /// Kartın altında gösterilen açıklama (örn. fiş tarihi, görüntü saklanmadı).
  final String? note;
  final AiParseResult? ai;
  final AiInput? input;
  final AiTextGrant? grant;
  final List<CaptureCandidate>? candidates;
  final _HealthItem? health;
  final String? pendingId;
  final DateTime day;
  _CardState state = _CardState.idle;
  String? result;

  /// Yazım başladı: sonrasında hata olursa kısmi yazım olabilir; aynı kart
  /// bir daha onaylanmaz (çift kayıt olmasın).
  bool applyStarted = false;

  int get count => health != null
      ? 1
      : ai != null
      ? ai!.actions.where((a) => a.type != 'unknown').length
      : candidates!.length;
}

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
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  VoiceRecordingService? _voice;
  bool _listening = false;
  bool _voiceStarting = false;
  bool _busy = false;
  bool _promptShown = false;

  /// LIFE-UI-08d: sürmekte olan PSS-10 sohbet akışının yanıtları (null = yok).
  List<int>? _pss;
  String _pssTrigger = '';

  /// LIFE-UI-08e: bu oturumda sohbetle yazılan kayıtlar (yalnız bellek).
  final _writes = <ChatWrite>[];
  _PendingEdit? _pendingEdit;

  /// En son sohbetle yazılan kaydın türü; izlenmeyen türler (su, uyku, harcama,
  /// ruh hâli, tahlil…) için [EditKind.multi]. Düzelt/sil bunu DEĞİŞTİRMEZ.
  EditKind? _lastWriteKind;

  @override
  void initState() {
    super.initState();
    // LIFE-UI-12: rotadan çıkınca yarım taslak bellekte korunur, dönünce gelir.
    _ctrl.text = ref.read(chatDraftProvider);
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
    _ctrl.dispose();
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

  void _add(_Msg m) {
    if (!mounted || _flowStale) return;
    setState(() => _msgs.add(m));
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
    final s = ChatStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final dayFirst = Localizations.localeOf(context).languageCode != 'en';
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
        // LIFE-UI-08a: kriz kontrolünden SONRA, cihazda kural tabanlı tanıma.
        // Ağ/AI yok; yazma yalnız onay kartından sonra. Tanınmayan metin
        // eskisi gibi bekleyen nota gider.
        if (await _handleLocalEdit(text, s)) return;
        if (!mounted) return;
        if (await _handleLocalLife(text, s)) return;
        if (!mounted) return;
        if (await _handleLocalLifestyle(text, s)) return;
        if (!mounted) return;
        final rest = _handleLocalHealth(text, s);
        if (rest == null) {
          await _localCapture(text, s, dayFirst);
        } else if (rest.isNotEmpty) {
          // Tahlil parçası çıkarıldı; kalan metin kaybolmaz (08a yolu).
          await _localCapture(rest, s, dayFirst);
        }
        return;
      }
      if (!mounted) return;
      final input = AiInput(
        sourceType: 'text',
        rawText: text,
        // Bekleyen not sonraki gün işlenirse göreli tarih ('bugün') notun
        // yazıldığı güne göre okunur.
        createdAt: refDate ?? DateTime.now(),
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
      _add(
        _Msg.card(
          _Card(
            original: text,
            ai: result,
            input: input,
            grant: grant,
            pendingId: pendingId,
            day: DateTime.now(),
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
    if (c.state != _CardState.idle) return;
    final s = ChatStrings.of(context);
    final startRevision = BackupLifecycle.revision;
    final startOwner = currentCaptureOwnerRef();
    bool stale() =>
        !mounted ||
        BackupLifecycle.isWiping ||
        startRevision != BackupLifecycle.revision ||
        startOwner != currentCaptureOwnerRef();
    setState(() => c.state = _CardState.busy);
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
      if (n > 0 && c.pendingId != null) {
        await ref.read(chatPendingNotesProvider.notifier).remove(c.pendingId!);
      }
      setState(() {
        c.state = n > 0 ? _CardState.done : _CardState.idle;
        c.result = n > 0
            ? (c.health?.okText ?? s.applied(n))
            : (c.health?.edit == true ? s.editNotDone : s.nothingApplied);
      });
    } on CaptureCurrencyChanged {
      if (stale()) return _revoke(c);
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
    }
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
      final t = c.health!.track;
      if (mounted && !_flowStale) {
        if (t != null) _writes.add(t);
        if (!c.health!.edit) _lastWriteKind = t?.kind ?? EditKind.multi;
      }
    }
    return ok ? 1 : 0;
  }

  /// LIFE-UI-08a: cihazda kural tabanlı tanıma; tanınmayan metin bekleyen nota.
  Future<void> _localCapture(String text, ChatStrings s, bool dayFirst) async {
    final local = parseLocalChat(text, now: DateTime.now(), dayFirst: dayFirst);
    if (local.recognized) {
      // Her aday kendi kartında: kısmi yazma hatasında diğer adayın yeniden
      // onayı çift yazım üretmez.
      for (final cand in local.ready) {
        _add(
          _Msg.card(
            _Card(original: text, candidates: [cand], day: DateTime.now()),
          ),
        );
      }
      if (local.needAmount.isNotEmpty) {
        _add(_Msg.text(_Who.assistant, s.askAmount(local.needAmount)));
      }
      if (local.leftover.isNotEmpty) {
        final ok = await ref
            .read(chatPendingNotesProvider.notifier)
            .add(local.leftover.join('; '));
        if (mounted && !ok) _add(_Msg.text(_Who.assistant, s.saveFailed));
      }
      return;
    }
    final ok = await ref.read(chatPendingNotesProvider.notifier).add(text);
    if (!mounted) return;
    if (ok) {
      _add(_Msg.aiOff());
    } else {
      _ctrl.text = text;
      _add(_Msg.text(_Who.assistant, s.saveFailed));
    }
  }

  /// LIFE-UI-08c: ilaç/takviye planı + alışkanlık. true = tanındı (kart ve/veya
  /// soru eklendi); yazma YALNIZ onayda.
  Future<bool> _handleLocalLife(String text, ChatStrings s) async {
    final habitRepo = ref.read(habitRepositoryProvider);
    var habits = <Habit>[];
    if (mayNeedHabitList(text)) {
      await readOr<void>(habitRepo.ensureBoxOpen, null);
      habits = await readOr(habitRepo.getHabits, habits);
    }
    if (!mounted) return false;
    final parsed = parseLocalLife(
      text,
      habits: [for (final h in habits) HabitInfo(h.id, h.name)],
    );
    if (!parsed.recognized) return false;
    if (parsed.mixed.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.mixedLife(parsed.mixed)));
      return true;
    }
    final container = ProviderScope.containerOf(context, listen: false);

    for (final m in parsed.meds) {
      final medsRepo = ref.read(medsManagementRepoProvider);
      final dupe = medsRepo.load().any(
        (e) =>
            e.isActive &&
            foldTr(e.name) == foldTr(m.name) &&
            foldTr(e.dose) == foldTr(m.dose),
      );
      if (dupe) {
        _add(_Msg.text(_Who.assistant, s.medExists(m.name)));
        continue;
      }
      final medId = const Uuid().v4();
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.med,
                id: medId,
                label: m.name,
                dose: m.dose,
              ),
              rows: [s.medRow(m), s.rawLine(m.raw), if (m.hedged) s.hedgeNote],
              write: () async {
                final now = DateTime.now();
                final item = MedManagementModel(
                  id: medId,
                  name: m.name,
                  type: m.type,
                  dose: m.dose,
                  frequency: m.frequency,
                  intakeTiming: m.timing,
                  startDate: DateTime(now.year, now.month, now.day),
                  createdAt: now,
                  updatedAt: now,
                );
                final cur = medsRepo.load();
                if (cur.any(
                  (e) =>
                      e.isActive &&
                      foldTr(e.name) == foldTr(m.name) &&
                      foldTr(e.dose) == foldTr(m.dose),
                )) {
                  return false;
                }
                await medsRepo.saveAll([...cur, item]);
                container.invalidate(medsManagementProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final h in parsed.habitAdds) {
      final dupe = habits.any((e) => foldTr(e.name) == foldTr(h.name));
      if (dupe) {
        _add(_Msg.text(_Who.assistant, s.habitExists(h.name)));
        continue;
      }
      final newHabit = Habit(
        name: h.name,
        frequency: h.weeklyTarget == null
            ? HabitFrequency.daily
            : HabitFrequency.flexible,
        weeklyTarget: h.weeklyTarget ?? 4,
      );
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.habit,
                id: newHabit.id,
                label: h.name,
              ),
              rows: [
                s.habitAddRow(h),
                s.rawLine(h.raw),
                if (h.hedged) s.hedgeNote,
              ],
              write: () async {
                if ((await habitRepo.getHabits()).any(
                  (e) => foldTr(e.name) == foldTr(h.name),
                )) {
                  return false;
                }
                await habitRepo.addHabit(newHabit);
                container.invalidate(habitProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final d in parsed.habitDones) {
      // toggleHabit işaretliyi KALDIRIR: bugün zaten işaretliyse kart yok.
      if (habitRepo.isHabitDone(d.habitId, DateTime.now())) {
        _add(_Msg.text(_Who.assistant, s.habitAlreadyDone(d.habitName)));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              rows: [
                s.habitDoneRow(d),
                s.rawLine(d.raw),
                if (d.hedged) s.hedgeNote,
              ],
              write: () async {
                if (habitRepo.isHabitDone(d.habitId, DateTime.now())) {
                  return false;
                }
                await habitRepo.toggleHabit(d.habitId, DateTime.now());
                container.invalidate(habitProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final g in parsed.goals) {
      final repo = ref.read(quarterlyPlanRepositoryProvider);
      final plan = await readOr<QuarterlyPlan?>(repo.getActivePlan, null);
      if (!mounted) return false;
      if (plan == null) {
        _add(_Msg.text(_Who.assistant, s.goalNoPlan));
        continue;
      }
      if (plan.goals.any((e) => foldTr(e.title) == foldTr(g.title))) {
        _add(_Msg.text(_Who.assistant, s.goalExists(g.title)));
        continue;
      }
      if (plan.goals.length >= 4) {
        _add(_Msg.text(_Who.assistant, s.goalPlanFull));
        continue;
      }
      final goalId = const Uuid().v4();
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.goal,
                id: goalId,
                label: g.title,
                target: g.target,
                unit: g.unit,
              ),
              rows: [s.goalRow(g), s.rawLine(g.raw)],
              write: () async {
                final cur = await repo.getActivePlan();
                if (cur == null ||
                    cur.goals.length >= 4 ||
                    cur.goals.any((e) => foldTr(e.title) == foldTr(g.title))) {
                  return false;
                }
                await repo.savePlan(
                  cur.copyWith(
                    goals: [
                      ...cur.goals,
                      QuarterlyGoal(
                        id: goalId,
                        title: g.title,
                        module: 'life',
                        targetValue: g.target,
                        unit: g.unit,
                        priority: cur.goals.length + 1,
                      ),
                    ],
                  ),
                );
                container.invalidate(quarterlyPlanProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final p in parsed.plans) {
      final repo = ref.read(quarterlyPlanRepositoryProvider);
      final start = DateTime(p.year, (p.quarter - 1) * 3 + 1, 1);
      final end = DateTime(
        p.year,
        p.quarter * 3 + 1,
        1,
      ).subtract(const Duration(seconds: 1));
      bool clash(List<QuarterlyPlan> all) => all.any(
        (e) =>
            e.title == p.title ||
            (!e.startDate.isAfter(end) && !e.endDate.isBefore(start)),
      );
      final all = await readOr(repo.getAllPlans, <QuarterlyPlan>[]);
      if (!mounted) return false;
      if (clash(all)) {
        _add(_Msg.text(_Who.assistant, s.planExists(p.title)));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              rows: [s.planRow(p), s.rawLine(p.raw)],
              write: () async {
                if (clash(await repo.getAllPlans())) return false;
                await repo.savePlan(
                  QuarterlyPlan(
                    id: const Uuid().v4(),
                    title: p.title,
                    startDate: start,
                    endDate: end,
                  ),
                );
                container.invalidate(quarterlyPlanProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final g in parsed.gratitudes) {
      final store = ref.read(chatGratitudeStoreProvider);
      final day = DateTime.now().toIso8601String().substring(0, 10);
      List<String> lines;
      try {
        lines = await store.readDay(day);
      } catch (_) {
        if (mounted) _add(_Msg.text(_Who.assistant, s.saveFailed));
        continue;
      }
      if (!mounted) return false;
      final norm = foldTr(g.text).trim();
      if (lines.any((l) => foldTr(l).trim() == norm)) {
        _add(_Msg.text(_Who.assistant, s.gratitudeExists));
        continue;
      }
      final slot = lines.indexWhere((l) => l.trim().isEmpty);
      if (slot < 0) {
        _add(_Msg.text(_Who.assistant, s.gratitudeFull));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.gratitude,
                id: '',
                label: g.text,
                day: day,
              ),
              rows: [s.gratitudeRow(g, slot + 1), s.rawLine(g.raw)],
              write: () async {
                // Var olan satır EZİLMEZ: onay anında boş yer yeniden aranır.
                final cur = await store.readDay(day);
                if (cur.any((l) => foldTr(l).trim() == norm)) return false;
                final i = cur.indexWhere((l) => l.trim().isEmpty);
                if (i < 0) return false;
                final next = [...cur]..[i] = g.text;
                await store.writeDay(day, next);
                return true;
              },
            ),
          ),
        ),
      );
    }

    if (parsed.asks.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.askLife(parsed.asks)));
    }
    return true;
  }

  /// LIFE-UI-10: izlenen/okunan/oynanan/hobi. true = tanındı (kart ve/veya
  /// soru eklendi); yazma YALNIZ onayda. Sağlık verisi değildir; para yoktur.
  Future<bool> _handleLocalLifestyle(String text, ChatStrings s) async {
    final parsed = parseLocalLifestyle(text);
    if (!parsed.recognized) return false;
    if (parsed.mixed.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.mixedLife(parsed.mixed)));
      return true;
    }
    if (parsed.askTitle) {
      _add(_Msg.text(_Who.assistant, s.askLifestyleTitle));
      return true;
    }
    final store = ref.read(chatLifestyleStoreProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    for (final c in parsed.candidates) {
      LifestyleActivity? same() {
        for (final e in store.all()) {
          if (e.category == c.category &&
              foldTr(e.title).trim() == foldTr(c.title).trim()) {
            return e;
          }
        }
        return null;
      }

      final done = c.status == ActivityStatus.completed;
      final when = DateTime.now().subtract(Duration(days: c.yesterday ? 1 : 0));
      final cur = same();
      if (cur != null) {
        // Aynı ad var. Durum ilerliyorsa (bitmemiş → bitti, listede → sürüyor)
        // YENİ satır değil, onay kartıyla durum güncellemesi; aksi hâlde
        // "zaten var" (yinelenen satır yazılmaz).
        final advances =
            (done && cur.status != ActivityStatus.completed) ||
            (!done &&
                (cur.status == ActivityStatus.todo ||
                    cur.status == ActivityStatus.dropped));
        if (!advances) {
          _add(_Msg.text(_Who.assistant, s.lifestyleExists(c.title)));
          continue;
        }
        final before = cur.status;
        _add(
          _Msg.card(
            _Card(
              original: text,
              day: DateTime.now(),
              health: _HealthItem(
                rows: [s.lifestyleRow(c), s.rawLine(c.raw)],
                write: () async {
                  final now = same();
                  if (now == null || now.id != cur.id || now.status != before) {
                    return false;
                  }
                  await store.update(
                    now.copyWith(
                      status: c.status,
                      completedAt: done ? when : null,
                    ),
                  );
                  container.invalidate(lifestyleActivitiesProvider);
                  return true;
                },
              ),
            ),
          ),
        );
        continue;
      }
      final act = LifestyleActivity.create(
        category: c.category,
        title: c.title,
        status: c.status,
      ).copyWith(completedAt: done ? when : null);
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.lifestyle,
                id: act.id,
                label: c.title,
                unit: c.category.name,
              ),
              rows: [s.lifestyleRow(c), s.rawLine(c.raw)],
              write: () async {
                // Çift onayda/aynı adla ikinci satır yazılmaz.
                if (same() != null) return false;
                await store.add(act);
                container.invalidate(lifestyleActivitiesProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }
    return true;
  }

  // ── LIFE-UI-08e: düzelt / sil ────────────────────────────────────
  void _cancelEditCard(_Card c) {
    if (c.state != _CardState.idle) return;
    setState(() => c.state = _CardState.dismissed);
    _add(_Msg.text(_Who.assistant, ChatStrings.of(context).editCancelled));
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
      setState(() {
        _pendingEdit = null;
        for (final m in _msgs) {
          final c = m.card;
          if (c != null &&
              c.health?.edit == true &&
              c.state == _CardState.idle) {
            c.state = _CardState.dismissed;
          }
        }
      });
      _add(_Msg.text(_Who.assistant, s.editCancelled));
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
        _add(_Msg.text(_Who.assistant, s.editChoiceDropped));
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
      cur = await _lookupWrite(w);
    } catch (_) {
      if (mounted) _add(_Msg.text(_Who.assistant, s.saveFailed));
      return;
    }
    if (!mounted) return;
    if (cur == null) {
      _writes.remove(w);
      _add(_Msg.text(_Who.assistant, s.editChanged));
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
            title: del ? s.editDeleteTitle : s.editFixTitle,
            confirmLabel: del ? s.confirmDelete : s.confirmFix,
            okText: del ? s.deletedOk : s.fixedOk,
            rows: rows,
            write: () async {
              // Onay anında yeniden doğrula: hâlâ var mı, değişmemiş mi.
              final fresh = await _lookupWrite(w);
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
                  final out = await ref
                      .read(captureRecordEraserProvider)
                      .erase(_specOf(w));
                  if (out == CaptureEraseOutcome.notFound) {
                    _writes.remove(w);
                    return false;
                  }
                  if (out == CaptureEraseOutcome.blocked) {
                    if (mounted) _add(_Msg.text(_Who.assistant, s.editBlocked));
                    return false;
                  }
                  _writes.remove(w);
                  invalidateFinanceProviders(container.invalidate);
                  container.invalidate(moodTodayProvider);
                  container.invalidate(moodHistoryProvider);
                  container.invalidate(sleepEntriesProvider);
                  container.invalidate(brainCrossMetricInsightsProvider);
                  container.invalidate(todayPriorityCardsProvider);
                  container.invalidate(bloodworkEntriesProvider);
              }
              return true;
            },
          ),
        ),
      ),
    );
  }

  /// LIFE-UI-08b: tahlil değeri. null = tahlil tanınmadı (yerel yola devam);
  /// aksi hâlde kartlar/sorular eklendi ve dönen değer işlenmemiş KALAN metindir
  /// ('' = kalan yok).
  String? _handleLocalHealth(String text, ChatStrings s) {
    final parsed = parseLocalHealth(
      text,
      markers: {
        for (final m in kBloodMarkers)
          m.id: LabMarkerInfo(m.id, m.name, m.unit),
      },
    );
    if (!parsed.recognized) return null;
    for (final lab in parsed.labs) {
      final labId = const Uuid().v4();
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.lab,
                id: labId,
                label: '${lab.markerId} ${_num(lab.value)}',
                amount: lab.value,
                day: _ymd(DateTime.now()),
              ),
              rows: [
                s.labRow(lab, _num(lab.value)),
                s.rawLine(lab.raw),
                if (lab.hedged) s.hedgeNote,
              ],
              write: () async {
                await ref
                    .read(healthWriteRepositoryProvider)
                    .saveBloodworkEntry({
                      'id': labId,
                      'markerId': lab.markerId,
                      'value': lab.value,
                      'date': DateTime.now().toIso8601String(),
                    });
                return true;
              },
            ),
          ),
        ),
      );
    }
    if (parsed.labAsks.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.askLab(parsed.labAsks)));
    }
    return parsed.rest;
  }

  Future<int> _applyAi(_Card c) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final parse = ref.read(aiParseServiceProvider);
    final apply = ref.read(aiEntryApplyServiceProvider);
    final grant = c.grant;
    final input = c.input!;
    final count = await apply.apply(
      c.ai!,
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
    );
    if (r.heldTwins.isNotEmpty && r.written == 0 && mounted) {
      _add(_Msg.text(_Who.assistant, ChatStrings.of(context).twinSkipped));
    }
    if (r.written > 0) {
      if (mounted && !_flowStale) {
        final tracked = _trackCommitted(approved, r, c.day, owner);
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
          day: _ymd(day),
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
        _ctrl.text = c.original;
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

  Future<void> _processPending() async {
    final notes = ref.read(chatPendingNotesProvider);
    if (notes.isEmpty || _busy) return;
    await _handle(
      notes.first.text,
      pendingId: notes.first.id,
      refDate: notes.first.createdAt,
    );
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

  Future<void> _pickPhoto({required bool gallery}) async {
    final svc = ref.read(photoCaptureServiceProvider);
    final path = gallery ? await svc.pickFromGallery() : await svc.takePhoto();
    if (path == null || !mounted) return;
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
                _composer(context, s, aiOff),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, ChatStrings s, int pending) {
    final p = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('chat-close'),
            tooltip: s.close,
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.inkPrimary),
          ),
          Expanded(child: Text(s.title, style: LifeType.h2(context))),
          if (pending > 0)
            LifeChip(label: s.pending(pending), selected: false, onTap: null),
        ],
      ),
    );
  }

  Widget _guide(BuildContext context, ChatStrings s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: LifeEnter(
          index: 4,
          child: Text(
            s.guide,
            key: const ValueKey('chat-guide'),
            textAlign: TextAlign.center,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, _Who who, Widget child) {
    final p = LifePalette.of(context);
    final user = who == _Who.user;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: math.min(MediaQuery.sizeOf(context).width * .82, 640),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: user ? p.accent : p.glassCard,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: user ? null : Border.all(color: p.line),
        ),
        child: child,
      ),
    );
  }

  TextStyle _msgStyle(BuildContext context, {Color? color}) =>
      LifeType.body(context).copyWith(fontSize: 17, color: color);

  Widget _msgView(BuildContext context, _Msg m, ChatStrings s) {
    final p = LifePalette.of(context);
    if (m.image != null) {
      return _bubble(
        context,
        _Who.user,
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(m.image!),
            width: 180,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Icon(Icons.image_outlined, color: p.onAccent),
          ),
        ),
      );
    }
    if (m.card != null) return _cardView(context, m.card!, s);
    if (m.pendingCount == -1) {
      return _bubble(
        context,
        _Who.assistant,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.aiOffTitle,
              style: _msgStyle(context).copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(s.aiOffBody, style: _msgStyle(context)),
          ],
        ),
      );
    }
    if (m.pendingCount > 0) {
      return _bubble(
        context,
        _Who.assistant,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.pendingReady(m.pendingCount), style: _msgStyle(context)),
            const SizedBox(height: 8),
            _pill(context, s.processNow, _processPending, filled: true),
          ],
        ),
      );
    }
    final user = m.who == _Who.user;
    return _bubble(
      context,
      m.who,
      m.deleteId == null
          ? Text(
              m.text!,
              style: _msgStyle(context, color: user ? p.onAccent : null),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.text!, style: _msgStyle(context)),
                const SizedBox(height: 8),
                _pill(context, s.deleteNote, () async {
                  await ref
                      .read(chatPendingNotesProvider.notifier)
                      .remove(m.deleteId!);
                }, filled: false),
              ],
            ),
    );
  }

  Widget _pill(
    BuildContext context,
    String label,
    VoidCallback? onTap, {
    required bool filled,
  }) {
    final p = LifePalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: kLifeTouchTarget,
        minWidth: kLifeTouchTarget,
      ),
      child: Material(
        color: filled ? p.accent : p.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: LifeType.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: filled ? p.onAccent : p.inkPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _symbols = {'TRY': '₺', 'USD': r'$', 'EUR': '€'};

  /// Kartın para adayları metinde açık ve profilinkinden FARKLI bir para birimi
  /// taşıyorsa eyleme dönük uyarı (tutar dönüştürülmez, yazılmaz); yoksa null.
  String? _currencyNote(_Card c, String? profile) {
    final list = c.candidates;
    if (list == null || profile == null) return null;
    for (final x in list) {
      if (!captureCandidateNeedsCurrencyContext(x)) continue;
      final code = captureExplicitCurrencyCode(x.raw);
      if (code == null) return NehirB.of(context).currencyUnclear;
      if (code != profile.toUpperCase()) {
        return NehirB.of(context).currencyMismatchDetail(code, profile);
      }
    }
    return null;
  }

  /// Açık birim varsa onun sembolü; birim işareti hiç yoksa profil sembolü;
  /// işaret var ama anlaşılamıyorsa (GBP, çoklu) sembol gösterilmez.
  String _moneySymbol(CaptureCandidate x, String profileSymbol) {
    if (!captureCandidateNeedsCurrencyContext(x)) return profileSymbol;
    return _symbols[captureExplicitCurrencyCode(x.raw)] ?? '';
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  List<String> _rows(BuildContext context, _Card c, ChatStrings s) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = ref.watch(currencySymbolProvider).asData?.value ?? '';
    final profile = ref.watch(currencyCodeProvider).asData?.value;
    if (c.health != null) return c.health!.rows;
    if (c.ai != null) {
      return [
        for (final a in c.ai!.actions)
          if (a.type == 'unknown')
            '${s.unknownRow}: ${a.reason ?? '—'}'
          else
            aiActionSummary(l10n, a, currencySymbol: symbol),
      ];
    }
    return [
      for (final x in c.candidates!)
        [
          x.raw,
          if (x.amount != null)
            x.kind == CandidateKind.expense ||
                    x.kind == CandidateKind.receipt ||
                    x.kind == CandidateKind.income
                // Metindeki açık para birimi gösterilir (profil sembolü
                // uydurulmaz); açık işaret yoksa profil sembolü.
                ? '${_moneySymbol(x, symbol)}${_num(x.amount!)}'
                : '${_num(x.amount!)}${x.unit == null ? '' : ' ${x.unit}'}',
          ?_currencyNote(c, profile),
        ].join(' · '),
    ];
  }

  Widget _cardView(BuildContext context, _Card c, ChatStrings s) {
    final p = LifePalette.of(context);
    final rows = _rows(context, c, s);
    final done = c.state == _CardState.done;
    final dismissed = c.state == _CardState.dismissed;
    return _bubble(
      context,
      _Who.assistant,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.health?.title ?? c.health?.heading ?? s.candidates(c.count),
            style: _msgStyle(context),
          ),
          const SizedBox(height: 8),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(r, style: LifeType.body(context)),
            ),
          if (c.note != null) ...[
            const SizedBox(height: 4),
            Text(c.note!, style: LifeType.caption(context)),
          ],
          if (c.result != null) ...[
            const SizedBox(height: 4),
            Text(
              c.result!,
              style: LifeType.caption(context).copyWith(
                color: done ? p.success : p.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (!done && !dismissed) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill(
                  context,
                  c.health?.confirmLabel ?? s.approve,
                  c.state == _CardState.busy || c.count == 0
                      ? null
                      : () => _approve(c),
                  filled: true,
                ),
                _pill(
                  context,
                  c.health?.edit == true ? s.cancelEdit : s.fix,
                  c.state == _CardState.busy
                      ? null
                      : c.health?.edit == true
                      ? () => _cancelEditCard(c)
                      : () => _fix(c),
                  filled: false,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _composer(BuildContext context, ChatStrings s, bool aiOff) {
    final p = LifePalette.of(context);
    final hasText = _ctrl.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            key: const ValueKey('chat-plus'),
            tooltip: s.add,
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            onPressed: _busy || _listening ? null : _plus,
            icon: Icon(Icons.add_rounded, color: p.accent),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.bgInset,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: p.line),
              ),
              child: TextField(
                key: const ValueKey('chat-input'),
                controller: _ctrl,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: LifeType.body(context).copyWith(fontSize: 17),
                decoration: InputDecoration(
                  hintText: aiOff ? s.hintAiOff : s.hint,
                  hintStyle: LifeType.body(
                    context,
                  ).copyWith(fontSize: 17, color: p.inkSecondary),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          if (hasText && !_listening)
            IconButton(
              key: const ValueKey('chat-send'),
              tooltip: s.send,
              constraints: const BoxConstraints(
                minWidth: kLifeTouchTarget,
                minHeight: kLifeTouchTarget,
              ),
              onPressed: _busy ? null : _send,
              icon: Icon(Icons.arrow_upward_rounded, color: p.accent),
            )
          else
            IconButton(
              key: const ValueKey('chat-voice'),
              tooltip: _listening ? s.voiceStop : s.voiceStart,
              constraints: const BoxConstraints(
                minWidth: kLifeTouchTarget,
                minHeight: kLifeTouchTarget,
              ),
              onPressed: _busy || _voiceStarting ? null : _toggleVoice,
              icon: Icon(
                _listening
                    ? Icons.stop_circle_outlined
                    : Icons.mic_none_rounded,
                color: p.accent,
              ),
            ),
        ],
      ),
    );
  }
}
