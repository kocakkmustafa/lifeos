import 'dart:async';

import 'package:lifeos/features/brain/presentation/on_this_day_card.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/shared/widgets/ai_safety.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:go_router/go_router.dart';

import 'package:intl/intl.dart';

import 'package:lifeos/domain/ai/amount_like_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/domain/mentor_answer.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/brain/presentation/mentor_answer_card.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/features/brain/presentation/twin.dart';
import 'package:lifeos/features/nehir/nehir_degisimler.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/shared/design/atoms.dart';
// tokens.dart kendi LifeDomain enum'unu tanımlar; biz beynin LifeDomain'ini
// (cell.dart) kullanıyoruz → çakışmayı önlemek için tokens'ınkini gizle.
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';

/// Beynin alanlar-arası içgörü taramasında izlediği temel ölçüm metrikleri.
/// Beyinde gerçekten bulunan tüm `measurement` kind'leriyle birleşir (dinamik).
const List<String> kTrackedMetricKinds = <String>[
  'sleep',
  'mood',
  'energy',
  'water',
  'steps',
  'weight',
  'screen_time',
  'caffeine',
  'workout',
  'cycle_phase',
];

/// Beyin içgörü görünümü — Cross-Domain Insights ekranının tüm verisi.
class BrainInsightsView {
  final List<CrossMetricInsight> insights;

  /// Henüz yeterli ortak günü olmayan çiftler ("N gün daha").
  final List<PendingInsightPair> pending;

  /// kind → okunur etiket (rutin adı / Z-rapor / kanonik).
  final Map<String, String> labels;

  /// kind → ait olduğu yaşam alanı (nokta rengi için).
  final Map<String, LifeDomain> domains;

  /// kind → günlük değer serisi (sparkline için, tarih ASC).
  final Map<String, List<double>> series;

  /// kind → `YYYY-MM-DD` → değer; FK2 kayda dayalı mentör yanıtı için.
  final Map<String, Map<String, double>> byKindDay;

  const BrainInsightsView({
    required this.insights,
    this.pending = const [],
    required this.labels,
    required this.domains,
    required this.series,
    this.byKindDay = const {},
  });

  static const BrainInsightsView empty = BrainInsightsView(
    insights: [],
    labels: {},
    domains: {},
    series: {},
  );
}

String _dayKey(DateTime d) {
  // Daily capture uses the device's local calendar day. Drift returns UTC
  // instants; convert only at this daily grouping boundary, not in storage.
  // This follows the current device timezone, without recording a travel zone.
  final local = d.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}

/// `/brain/insights` çapraz-alan örüntüleri. Sabit [kTrackedMetricKinds] +
/// beyinde GERÇEKTEN bulunan tüm `measurement` kind'leri DİNAMİK keşfedilir →
/// elle girilen rutin/mood/cycle verisi de korele edilir. Saf
/// [BrainInsightService]; Gemma'ya HİÇ dokunmaz → model olmadan da çalışır.
final brainCrossMetricInsightsProvider = FutureProvider<BrainInsightsView>((
  ref,
) async {
  final repo = ref.watch(brainRepositoryProvider);
  final cells = await repo.queryCells(family: CellFamily.measurement);

  final kinds = <String>{...kTrackedMetricKinds};
  final labels = <String, String>{};
  final domains = <String, LifeDomain>{};
  final byKindDay = <String, Map<String, double>>{};

  for (final c in cells) {
    kinds.add(c.kind);
    if (c.label != c.kind) labels[c.kind] = c.label;
    domains[c.kind] = c.domain;
    final v = c.data['value'];
    if (v is num) {
      (byKindDay[c.kind] ??= <String, double>{})[_dayKey(c.occurredAt)] = v
          .toDouble(); // gün-içi son kazanır
    }
  }

  final series = <String, List<double>>{};
  byKindDay.forEach((kind, dayMap) {
    final days = dayMap.keys.toList()..sort();
    series[kind] = [for (final d in days) dayMap[d]!];
  });

  final scan = await BrainInsightService(
    repo,
  ).scanV2(kinds.toList(), domains: domains);
  // Hafıza türetmesi ekranı bekletmez; hata/yavaşlık içgörüyü etkilemez.
  unawaited(_syncMentorMemory(ref, scan.insights, domains));
  return BrainInsightsView(
    insights: scan.insights,
    pending: scan.pending,
    labels: labels,
    domains: domains,
    series: series,
    byKindDay: byKindDay,
  );
});

/// F3.1 — mentör hafızası içgörü taramasıyla eşitlenir: olgular onaylı
/// kayıtlardan türetilir, kaynağı kaybolan olgu silinir. Hafıza ya da tercih
/// okunamazsa içgörüler yine gösterilir (hafıza ikincil bir yan üründür).
/// FK4 — bu oturumda hafızaya yeni eklenen türetilmiş olgular. Ekran
/// "hafızaya eklendi · geri al" satırını bundan çizer; kapatılınca boşalır.
class RecentlyDerivedFacts extends Notifier<List<MemoryFact>> {
  @override
  List<MemoryFact> build() => const [];

  void show(List<MemoryFact> facts) => state = facts;

  void dismiss(String id) => state = [
    for (final f in state)
      if (f.id != id) f,
  ];
}

final recentlyDerivedFactsProvider =
    NotifierProvider<RecentlyDerivedFacts, List<MemoryFact>>(
      RecentlyDerivedFacts.new,
    );

Future<void> _syncMentorMemory(
  Ref ref,
  List<CrossMetricInsight> insights,
  Map<String, LifeDomain> domains,
) async {
  try {
    // Sağlayıcı değil doğrudan okuma: tercih okunamazsa hata catch'te kalır,
    // sağlayıcı hatası olarak bölgeye sızmaz.
    final enabled = MemoryCategoryPreferences.enabledIn(
      await SharedPreferences.getInstance(),
    );
    final derived = deriveInsightFacts(
      insights,
      domains: domains,
      enabledSensitive: enabled,
      now: DateTime.now(),
    );
    final svc = ref.read(memoryFactsServiceProvider);
    final before = {
      for (final f in svc.all())
        if (f.isDerived) f.id,
    };
    final changed = await svc.syncDerived(derived);
    if (changed > 0) {
      // FK4 / K3 şeffaflık: yeni eklenen olgular ekranda "geri al" ile görünür.
      final added = [
        for (final f in svc.all())
          if (f.isDerived && !before.contains(f.id)) f,
      ];
      if (added.isNotEmpty) {
        ref.read(recentlyDerivedFactsProvider.notifier).show(added);
      }
      await ref.read(memoryFactsProvider.notifier).refresh();
      // FK1: bildirim içeriği hafızadan kurulur; yeni olgu bildirime yansısın.
      ref.read(routineNotificationServiceProvider).rearmMentorNotice().ignore();
    }
  } catch (_) {
    // Hafıza kutusu kapalı / tercih okunamadı: türetme atlanır.
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Etiket + renk + cümle yardımcıları
// ─────────────────────────────────────────────────────────────────────────

/// Hafıza ekranı gibi içgörü dışı yüzeyler için: kanonik etiket ya da tür.
String insightMetricLabel(BuildContext context, String kind) =>
    insightLabelFor(AppLocalizations.of(context)!, kind);

/// Türetilmiş hafıza olgusunun yerelleştirilmiş cümlesi (içgörü cümlesiyle
/// aynı dil; nedensellik ima etmez).
String insightFactSentence(
  BuildContext context, {
  required String a,
  required String b,
  required int lagDays,
  required bool positive,
}) => insightSentenceFor(
  AppLocalizations.of(context)!,
  a: a,
  b: b,
  lagDays: lagDays,
  positive: positive,
);

String? _canonicalLabel(BuildContext context, String kind) =>
    canonicalInsightLabel(AppLocalizations.of(context)!, kind);

String _metricLabel(
  BuildContext context,
  Map<String, String> labels,
  String kind,
) {
  // ÖNCELİK: lokalize kanonik etiket > hücrede saklanan etiket.
  // Eskiden tersiydi ve hücre etiketleri yazım anında HARDCODED TÜRKÇE
  // konuyor ('Ruh hali', 'Enerji', 'Döngü fazı', 'Boy', 'Kilo' —
  // mood/cycle controller + identity seeder), bu yüzden 10 dilin tamamında
  // İçgörü ekranı Türkçe metrik adı gösteriyordu (2026-07-25 tarama bulgusu).
  // Kanonik karşılığı OLMAYAN kind'lar (kullanıcının kendi adlandırdığı
  // rutin metrikleri) hâlâ saklanan etiketi kullanır — kullanıcının verdiği
  // ad çevrilmez, korunur.
  final l = _canonicalLabel(context, kind) ?? labels[kind];
  if (l != null) return l;
  var s = kind.startsWith('routine_') ? kind.substring(8) : kind;
  s = s.replaceAll('_', ' ').trim();
  return s.isEmpty ? kind : '${s[0].toUpperCase()}${s.substring(1)}';
}

Color _domainColor(BuildContext context, LifeDomain? d) {
  switch (d) {
    case LifeDomain.health:
      return LifePalette.of(context).domainHealth;
    case LifeDomain.finance:
      return LifePalette.of(context).domainFinance;
    case LifeDomain.education:
      return LifePalette.of(context).domainEducation;
    case LifeDomain.life:
      return LifePalette.of(context).domainLife;
    case LifeDomain.vehicle:
      return LifePalette.of(context).domainVehicle;
    case null:
      return LifePalette.of(context).inkTertiary;
  }
}

/// Yön-farkında, dürüst içgörü cümlesi (nedensellik İMA ETMEZ).
String _insightSentence(
  BuildContext context,
  CrossMetricInsight ins,
  String a,
  String b,
) {
  final l10n = AppLocalizations.of(context)!;
  if (ins.lagDays > 0) {
    return ins.r >= 0
        ? l10n.brainInsightSentenceLaggedPositive(a, b)
        : l10n.brainInsightSentenceLaggedNegative(a, b);
  }
  return ins.r >= 0
      ? l10n.brainInsightSentencePositive(a, b)
      : l10n.brainInsightSentenceNegative(a, b);
}

// ─────────────────────────────────────────────────────────────────────────
// Ekran
// ─────────────────────────────────────────────────────────────────────────

/// `/brain/insights` — Çapraz-Alan İçgörüleri (Claude Design v2).
class BrainInsightsScreen extends StatelessWidget {
  /// Tab modu (İçgörü sekmesi): alt 4-tab bar gösterilir, geri butonu yok.
  /// Pushed mod (Ayarlar → Beyin içgörüleri): tab-bar yok, geri otomatik.
  final bool asTab;

  /// LIFE-UX-05f: Değişimler çerçevesi (zaman bandı + kaynak/güven çipleri).
  /// Varsayılan `ENABLE_NEHIR` bayrağıdır; kapalıyken ekran eskisiyle aynıdır.
  final bool degisimler;

  /// Yalnız test: Değişimler aralık hesabı için sabit saat.
  @visibleForTesting
  final DateTime? degisimSimdi;
  const BrainInsightsScreen({
    super.key,
    this.asTab = false,
    this.degisimler = kNehirPrototype,
    this.degisimSimdi,
  });

  @override
  Widget build(BuildContext context) => BrainPrivacyBoundary(
    child: _BrainInsightsBody(
      asTab: asTab,
      degisimler: degisimler,
      degisimSimdi: degisimSimdi,
    ),
  );
}

class _BrainInsightsBody extends ConsumerStatefulWidget {
  const _BrainInsightsBody({
    required this.asTab,
    required this.degisimler,
    this.degisimSimdi,
  });
  final DateTime? degisimSimdi;
  final bool asTab;
  final bool degisimler;

  @override
  ConsumerState<_BrainInsightsBody> createState() =>
      _BrainInsightsScreenState();
}

class _BrainInsightsScreenState extends ConsumerState<_BrainInsightsBody>
    with BrainPrivateState {
  final TextEditingController _askCtrl = TextEditingController();
  final TextEditingController _recordsCtrl = TextEditingController();
  MentorAnswer? _recordsAnswer;

  bool _asking = false;

  /// Çok turlu mentör sohbeti (2026-11-04): yalnız bellekte, bu ekran
  /// açıkken. Diske, senkrona ya da sunucuya yazılmaz; ekrandan çıkınca,
  /// "Yeni sohbet"te, kriz ifadesinde ve beyin sıfırlamasında silinir.
  final List<_ChatEntry> _chat = [];

  /// Gateway'e bağlam olarak gidebilecek tamamlanmış çiftler (eskiden yeniye).
  List<AiChatExchange> get _conversation => [
    for (final c in _chat)
      if (c.answer.text.trim().isNotEmpty)
        AiChatExchange(c.question, c.answer.text),
  ];

  /// "Güçlü" filtresi (motor hükmü: CorrelationVerdict.strong).
  bool _strongOnly = false;

  /// Kullanıcının "yanlış · gizle" dediği örüntüler. Kalıcı store'dan yüklenir
  /// (initState) — gizlenen örüntü oturumlar arasında gizli KALIR.
  final Set<String> _hidden = <String>{};

  String _key(CrossMetricInsight i) => i.key;

  @override
  void initState() {
    super.initState();
    loadHiddenInsightKeys().then((keys) {
      if (brainIsCurrent && keys.isNotEmpty) {
        setState(() => _hidden.addAll(keys));
      }
    });
  }

  /// "Yanlış · gizle": ekranda gizle + kalıcı yaz + cihaz-içi geri bildirim
  /// kaydı düş (kullanıcı bu çıkarımın yanlış olduğunu beyan etti — hangi
  /// örüntü olduğu contextId'de; hiçbir veri cihazdan çıkmaz).
  void _hideInsight(CrossMetricInsight i) {
    final key = _key(i);
    setState(() => _hidden.add(key));
    persistHiddenInsightKey(key);
    saveAiFeedback(
      reason: 'inaccurate',
      contextType: 'brain_correlation',
      contextId: key,
      note: 'r=${i.r.toStringAsFixed(2)} n=${i.n}',
    );
  }

  @override
  void dispose() {
    _askCtrl.dispose();
    _recordsCtrl.dispose();
    super.dispose();
  }

  /// FK2: çevrimdışı, kayda dayalı yanıt. Ağ ve AI kullanmaz; sayıyı motor
  /// üretir, kaynak gün sayısı yanıtın altında yazar.
  void _askRecords(BrainInsightsView view) {
    final query = _recordsCtrl.text.trim();
    if (query.isEmpty) return;
    if (looksLikeCrisis(query)) {
      FocusScope.of(context).unfocus();
      setState(() => _recordsAnswer = null);
      showCrisisSupport(context);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    setState(() {
      _recordsAnswer = answerFromRecords(
        query,
        byKindDay: view.byKindDay,
        termsFor: {
          for (final kind in view.byKindDay.keys)
            kind: [
              insightLabelFor(l10n, kind),
              if (view.labels[kind] != null) view.labels[kind]!,
            ],
        },
        insights: view.insights,
        today: DateTime.now(),
      );
    });
  }

  Future<void> _ask() async {
    final query = _askCtrl.text.trim();
    if (query.isEmpty || _asking || !brainIsCurrent) return;
    // F4 + çok turlu sohbet: kriz ifadesi her turda kontrol edilir. Metin
    // gönderilmez, sohbet sürdürülmez (bellekteki geçmiş silinir) ve
    // yardım kaynağı gösterilir.
    if (looksLikeCrisis(query)) {
      FocusScope.of(context).unfocus();
      setState(_chat.clear);
      await showCrisisSupport(context);
      return;
    }
    // Owner rule 2026-10-23: AI is offered only while the provider is live
    // (entry points are hidden otherwise); the server then decides the
    // trial/subscription and entitlement_required opens the paywall below.
    final aiAvailable = await ref.read(aiAvailableProvider.future);
    if (!mounted) return;
    if (!aiAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiGatewayMessage(AppLocalizations.of(context)!, 'unavailable'),
          ),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _asking = true);
    BrainAnswer? result;
    var contextMessages = 0;
    try {
      final service = ref.read(brainServiceProvider);
      if (service.gateway != null) {
        final sharing = await requestAiTextSharing(
          context,
          ref,
          AiTextTask.ask,
          query,
          conversation: _conversation,
        );
        if (!brainIsCurrent) return;
        if (sharing == null) {
          setState(() => _asking = false);
          return;
        }
        contextMessages = sharing.history.length;
        result = await service.answerApproved(query, sharing);
      } else {
        result = await service.answer(query);
      }
    } on AiGatewayException catch (e) {
      if (!mounted || !brainIsCurrent) return;
      setState(() => _asking = false);
      if (e.code == 'entitlement_required') {
        await showPaywall(
          context,
          contextLabel: AppLocalizations.of(context)!.paywallLabelCrossDomain,
        );
        return;
      }
      // Soru alanda kalır; yanıtsız tur sohbete eklenmez.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiGatewayMessage(AppLocalizations.of(context)!, e.code),
          ),
        ),
      );
      return;
    } catch (_) {
      result = const BrainAnswer(text: '', usedCells: [], grounded: false);
    }
    if (!brainIsCurrent) return;
    setState(() {
      _asking = false;
      _chat.add(_ChatEntry(query, result!, contextMessages));
      _askCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(brainCrossMetricInsightsProvider);
    // Motorun kendi "strong" hükmü (|r|≥0.85) varsa twin "yeni içgörü" nabzı
    // atar (D.3) — UI ayrı bir eşik uydurmaz, tek doğruluk kaynağı motor.
    final hasStrongInsight =
        insightsAsync.asData?.value.insights.any(
          (i) => i.verdict == CorrelationVerdict.strong,
        ) ??
        false;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.brainTopBarLabel,
      ),
      bottomBar: widget.asTab ? const LifeMainTabs(activeId: 'insights') : null,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          // Keep the dedicated Brain identity; the main Insights tab is data-first.
          if (!widget.asTab)
            Center(
              child: Column(
                children: [
                  Twin(
                    state: ref.watch(twinStateProvider),
                    size: 104,
                    threads: switch (ref.watch(twinStateProvider)) {
                      TwinState.empty => 0,
                      TwinState.sparse => 2,
                      TwinState.dormant => 1,
                      TwinState.rich => 4,
                    },
                    insightPulse: hasStrongInsight,
                    semanticLabel: AppLocalizations.of(context)!.twinLabel,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '"${twinMicrocopy(AppLocalizations.of(context)!, ref.watch(twinStateProvider))}"',
                    textAlign: TextAlign.center,
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 13,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: LifeTokens.space5),
          // ── Hero ──────────────────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainCrossPatternsHero,
            style: LifeType.h1(context).copyWith(fontSize: 28),
          ),
          const SizedBox(height: LifeTokens.space2),

          insightsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                AppLocalizations.of(context)!.brainInsightsLoadError('$e'),
                style: LifeType.caption(context),
              ),
            ),
            data: (view) => Column(
              children: [
                if (ref.watch(onThisDayProvider).asData?.value
                    case final memory?)
                  OnThisDayCard(memory: memory, view: view),
                for (final f in ref.watch(recentlyDerivedFactsProvider))
                  _MemoryAddedLine(fact: f),
                if (widget.degisimler && widget.asTab)
                  NehirDegisimlerBlogu(
                    byKindDay: view.byKindDay,
                    simdi: widget.degisimSimdi,
                  ),
                _InsightsSection(
                  degisimler: widget.degisimler && widget.asTab,
                  view: view,
                  strongOnly: _strongOnly,
                  hidden: _hidden,
                  onToggleStrong: () =>
                      setState(() => _strongOnly = !_strongOnly),
                  onHide: _hideInsight,
                ),
              ],
            ),
          ),

          // ── Kayıtlarına sor (FK2, çevrimdışı) ─────────────────────
          if (insightsAsync.asData?.value case final view?) ...[
            const SizedBox(height: LifeTokens.space6),
            Text(
              AppLocalizations.of(context)!.mentorAskSectionLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(
              AppLocalizations.of(context)!.mentorAskHelper,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: LifeTokens.space3),
            TextField(
              controller: _recordsCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _askRecords(view),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.mentorAskHint,
                suffixIcon: IconButton(
                  tooltip: AppLocalizations.of(context)!.mentorAskButton,
                  icon: const Icon(Icons.arrow_upward_rounded),
                  onPressed: () => _askRecords(view),
                ),
              ),
            ),
            if (_recordsAnswer != null) ...[
              const SizedBox(height: LifeTokens.space4),
              MentorAnswerCard(answer: _recordsAnswer!, view: view),
            ],
          ],

          // ── Beyne sor ─────────────────────────────────────────────
          // Online AI only: hidden until the provider is live (2026-10-23).
          if (watchAiAvailable(ref)) ...[
            const SizedBox(height: LifeTokens.space6),
            Text(
              AppLocalizations.of(context)!.brainAskSectionLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(
              AppLocalizations.of(context)!.brainAskHelper,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(
              AppLocalizations.of(context)!.brainChatDeviceOnly,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
            for (final (i, entry) in _chat.indexed) ...[
              const SizedBox(height: LifeTokens.space4),
              _QuestionBubble(
                key: ValueKey('brain-chat-question-$i'),
                text: entry.question,
              ),
              const SizedBox(height: LifeTokens.space3),
              BrainAnswerView(
                answer: entry.answer,
                contextMessages: entry.contextMessages,
              ),
            ],
            if (_asking) ...[
              const SizedBox(height: LifeTokens.space4),
              const Center(child: CircularProgressIndicator()),
            ],
            const SizedBox(height: LifeTokens.space3),
            _AskField(controller: _askCtrl, enabled: !_asking, onSubmit: _ask),
            const SizedBox(height: LifeTokens.space3),
            SizedBox(
              width: double.infinity,
              child: LifeButton.accent(
                label: _asking
                    ? AppLocalizations.of(context)!.brainAskThinking
                    : AppLocalizations.of(context)!.brainAskButton,
                icon: Icons.auto_awesome,
                onPressed: _asking ? null : _ask,
              ),
            ),
            if (_chat.isNotEmpty && !_asking)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const ValueKey('brain-chat-new'),
                  onPressed: () => setState(_chat.clear),
                  icon: const Icon(Icons.add_comment_outlined, size: 16),
                  label: Text(AppLocalizations.of(context)!.brainChatNew),
                ),
              ),
          ],

          const SizedBox(height: LifeTokens.space7),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.brainDisclaimerShort,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// İçgörü bölümü: AI özet satırı + filtre çipleri + örüntü satırları + dipnot.
/// FK4 — "hafızaya eklendi · geri al". Geri al olguyu kalıcı siler
/// (kullanıcının sildiği türetilmiş olgu bir daha türetilmez).
class _MemoryAddedLine extends ConsumerWidget {
  const _MemoryAddedLine({required this.fact});

  final MemoryFact fact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sentence = fact.sourceRefs.length == 2 && fact.positive != null
        ? insightSentenceFor(
            l10n,
            a: fact.sourceRefs[0],
            b: fact.sourceRefs[1],
            lagDays: fact.lagDays ?? 0,
            positive: fact.positive!,
          )
        : fact.content;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.bookmark_added_outlined, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.memoryAddedLine(sentence),
              style: LifeType.caption(context),
            ),
          ),
          TextButton(
            onPressed: () async {
              ref.read(recentlyDerivedFactsProvider.notifier).dismiss(fact.id);
              if (await ref.read(memoryFactsServiceProvider).delete(fact.id)) {
                await ref.read(memoryFactsProvider.notifier).refresh();
              }
            },
            child: Text(l10n.memoryAddedUndo),
          ),
        ],
      ),
    );
  }
}

class _InsightsSection extends StatelessWidget {
  const _InsightsSection({
    this.degisimler = false,
    required this.view,
    required this.strongOnly,
    required this.hidden,
    required this.onToggleStrong,
    required this.onHide,
  });

  final bool degisimler;
  final BrainInsightsView view;
  final bool strongOnly;
  final Set<String> hidden;
  final VoidCallback onToggleStrong;
  final void Function(CrossMetricInsight) onHide;

  bool _isStrong(CrossMetricInsight i) =>
      i.verdict == CorrelationVerdict.strong;
  String _key(CrossMetricInsight i) => i.key;

  /// "Yetersiz veri" dürüstlüğü: en çok veriye sahip bekleyen çift için kaç
  /// ortak gün daha gerektiğini söyler; içgörü UYDURMAZ.
  Widget? _pendingNote(BuildContext context) {
    if (view.pending.isEmpty) return null;
    final p = view.pending.first;
    return Text(
      AppLocalizations.of(context)!.brainInsightPendingNote(
        _metricLabel(context, view.labels, p.metricA),
        _metricLabel(context, view.labels, p.metricB),
        p.daysNeeded,
      ),
      style: LifeType.caption(
        context,
      ).copyWith(color: LifePalette.of(context).inkSecondary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = view.insights.where((i) => !hidden.contains(_key(i))).toList();

    final pendingNote = _pendingNote(context);
    if (all.isEmpty) {
      // Bearable pattern: eşiği görünür yap ("ne loglarsam ne görürüm") +
      // boş ekrandan tek dokunuşla aksiyona (şablon kütüphanesi) çıkış ver.
      // Eşik gerçek: InsightService pearson minN=5 ortak gün ister.
      final empty = EmptyState(
        icon: Icons.insights_outlined,
        message: AppLocalizations.of(context)!.brainInsightsEmpty,
        cta: AppLocalizations.of(context)!.brainInsightsEmptyCta,
        onCta: () => context.push('/templates/library'),
      );
      if (pendingNote == null) return empty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          empty,
          const SizedBox(height: LifeTokens.space3),
          pendingNote,
        ],
      );
    }

    final strongN = all.where(_isStrong).length;
    final shown = strongOnly ? all.where(_isStrong).toList() : all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI özet satırı (italic, accent kenar).
        Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: LifePalette.of(context).accent, width: 2),
            ),
          ),
          child: Text(
            AppLocalizations.of(
              context,
            )!.brainInsightsSummary(all.length, strongN),
            style: LifeType.h2(context).copyWith(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: LifePalette.of(context).inkSecondary,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: LifeTokens.space4),

        // Filtre çipleri.
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _FilterChip(
              label: AppLocalizations.of(context)!.brainFilterAll(all.length),
              on: !strongOnly,
              onTap: strongOnly ? onToggleStrong : () {},
            ),
            _FilterChip(
              label: AppLocalizations.of(context)!.brainFilterStrong(strongN),
              on: strongOnly,
              onTap: onToggleStrong,
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space4),

        Text(
          AppLocalizations.of(context)!.brainInsightsRecordedData,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),

        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              AppLocalizations.of(context)!.brainNoStrongInFilter,
              style: LifeType.caption(context),
            ),
          )
        else
          for (final ins in shown)
            _InsightRow(
              degisimler: degisimler,
              insight: ins,
              labelA: _metricLabel(context, view.labels, ins.metricA),
              labelB: _metricLabel(context, view.labels, ins.metricB),
              colorA: _domainColor(context, view.domains[ins.metricA]),
              colorB: _domainColor(context, view.domains[ins.metricB]),
              seriesA: view.series[ins.metricA] ?? const [],
              seriesB: view.series[ins.metricB] ?? const [],
              onHide: () => onHide(ins),
            ),

        if (pendingNote != null) ...[
          const SizedBox(height: LifeTokens.space3),
          pendingNote,
        ],
        const SizedBox(height: LifeTokens.space4),
        Container(
          padding: const EdgeInsets.only(top: 16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: LifePalette.of(context).line),
            ),
          ),
          child: Text(
            AppLocalizations.of(context)!.brainCorrelationFootnote,
            style: LifeType.caption(context).copyWith(
              fontSize: 11,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tek bir örüntü satırı: 2 alan-noktası + tag + italic cümle + güç; tıkla →
/// genişle (açıklama + 2 sparkline + gizle).
class _InsightRow extends StatefulWidget {
  const _InsightRow({
    this.degisimler = false,
    required this.insight,
    required this.labelA,
    required this.labelB,
    required this.colorA,
    required this.colorB,
    required this.seriesA,
    required this.seriesB,
    required this.onHide,
  });

  final bool degisimler;
  final CrossMetricInsight insight;
  final String labelA;
  final String labelB;
  final Color colorA;
  final Color colorB;
  final List<double> seriesA;
  final List<double> seriesB;
  final VoidCallback onHide;

  @override
  State<_InsightRow> createState() => _InsightRowState();
}

class _InsightRowState extends State<_InsightRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ins = widget.insight;
    final conf = ins.r.abs().toStringAsFixed(2);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: EdgeInsets.symmetric(vertical: _expanded ? 8 : 0),
        padding: EdgeInsets.all(_expanded ? 14 : 0),
        decoration: BoxDecoration(
          color: _expanded ? LifePalette.of(context).bgElevated : null,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border(
            top: _expanded
                ? BorderSide.none
                : BorderSide(color: LifePalette.of(context).line),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: _expanded ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DomainDots(a: widget.colorA, b: widget.colorB),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.labelA} × ${widget.labelB}'.toUpperCase(),
                          style: LifeType.sectionLabel(
                            context,
                          ).copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _insightSentence(
                            context,
                            ins,
                            widget.labelA,
                            widget.labelB,
                          ),
                          style: LifeType.h2(context).copyWith(
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w400,
                            height: 1.45,
                          ),
                        ),
                        if (widget.degisimler) ...[
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.nehirChangesRelationLabel,
                            style: LifeType.sectionLabel(
                              context,
                            ).copyWith(fontSize: 10),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              DegisimCipi(
                                key: const ValueKey('degisim-kaynak'),
                                simge: Icons.source_outlined,
                                metin: AppLocalizations.of(
                                  context,
                                )!.nehirChangesSourcePairDays(ins.n),
                              ),
                              // Aynı güveni sağdaki verdict etiketi zaten okutur;
                              // çip görsel kalır, ekran okuyucuda tek okuma.
                              ExcludeSemantics(
                                child: DegisimCipi(
                                  key: const ValueKey('degisim-guven'),
                                  simge: Icons.verified_outlined,
                                  metin:
                                      ins.verdict == CorrelationVerdict.strong
                                      ? AppLocalizations.of(
                                          context,
                                        )!.nehirChangesConfStrong
                                      : AppLocalizations.of(
                                          context,
                                        )!.nehirChangesConfCandidate,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(conf, style: LifeType.numCaption(context)),
                      // Güven etiketi = motorun hükmü (strong/candidate) —
                      // UI kendi eşiğini uydurmaz, hüküm sözcüğünü lokalize eder.
                      Text(
                        ins.verdict == CorrelationVerdict.strong
                            ? AppLocalizations.of(context)!.brainVerdictStrong
                            : AppLocalizations.of(
                                context,
                              )!.brainVerdictCandidate,
                        style: LifeType.sectionLabel(
                          context,
                        ).copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_expanded) _detail(context, ins),
            if (_expanded)
              // Faz 2.5 (Exist dersi): korelasyon ham madde, ürün eylemdir —
              // içgörüden tek dokunuşla rutin kurulumuna geçilir.
              Padding(
                padding: const EdgeInsets.only(left: 24, top: 4),
                child: TextButton.icon(
                  onPressed: () => context.push('/routines/new'),
                  style: TextButton.styleFrom(
                    foregroundColor: LifePalette.of(context).accent,
                    padding: EdgeInsets.zero,
                    textStyle: LifeType.body(
                      context,
                    ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  icon: const Icon(Icons.add_task, size: 16),
                  label: Text(
                    AppLocalizations.of(context)!.brainInsightActionCta,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, CrossMetricInsight ins) {
    final l10n = AppLocalizations.of(context)!;
    // "Kaynak göster": bu örüntünün dayandığı gerçek pencere — gün sayısı,
    // tarih aralığı ve katsayı. Motor Türkçe note üretir ama UI onu render
    // etmez (servis-metni kuralı); görünür metin burada l10n ile kurulur.
    final locale = Localizations.localeOf(context).toString();
    final range = (ins.firstDay != null && ins.lastDay != null)
        ? '\n${l10n.brainInsightDetailRange(DateFormat.yMMMd(locale).format(ins.firstDay!), DateFormat.yMMMd(locale).format(ins.lastDay!))}'
        : '';
    final interval = (ins.ciLow != null && ins.ciHigh != null)
        ? '\n${l10n.brainInsightDetailInterval(ins.ciLow!.toStringAsFixed(2), ins.ciHigh!.toStringAsFixed(2))}'
        : '';
    final fmt = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 1;
    final split =
        (ins.meanBWhenAHigh != null &&
            ins.meanBWhenALow != null &&
            ins.highDays != null &&
            ins.lowDays != null)
        ? '\n${(ins.lagDays > 0 ? l10n.brainInsightDetailSplitLagged : l10n.brainInsightDetailSplit)(widget.labelA, widget.labelB, ins.highDays!, fmt.format(ins.meanBWhenAHigh), ins.lowDays!, fmt.format(ins.meanBWhenALow))}'
        : '';
    return Padding(
      padding: const EdgeInsets.only(left: 24, top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.brainInsightDetailStats(ins.n, ins.r.toStringAsFixed(2))}'
            '$range$interval$split\n${l10n.brainInsightNotCausation}',
            style: LifeType.caption(context).copyWith(
              fontSize: 12.5,
              color: LifePalette.of(context).inkSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: LifeTokens.space3),
          Row(
            children: [
              Expanded(
                child: _MiniChart(
                  label: widget.labelA,
                  data: widget.seriesA,
                  color: widget.colorA,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniChart(
                  label: widget.labelB,
                  data: widget.seriesB,
                  color: widget.colorB,
                ),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space3),
          GestureDetector(
            onTap: widget.onHide,
            child: Text(
              AppLocalizations.of(context)!.brainInsightHideWrong,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

/// İki alan-noktası, aralarında ince dikey bağ.
class _DomainDots extends StatelessWidget {
  const _DomainDots({required this.a, required this.b});
  final Color a;
  final Color b;

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c) => Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        children: [
          dot(a),
          Container(
            width: 1,
            height: 8,
            color: LifePalette.of(context).inkTertiary,
          ),
          dot(b),
        ],
      ),
    );
  }
}

/// Etiketli mini sparkline kartı.
class _MiniChart extends StatelessWidget {
  const _MiniChart({
    required this.label,
    required this.data,
    required this.color,
  });
  final String label;
  final List<double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final last = data.length > 14 ? data.sublist(data.length - 14) : data;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgPrimary,
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: LifeType.sectionLabel(context).copyWith(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 28,
            width: double.infinity,
            child: last.length < 2
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppLocalizations.of(context)!.brainMiniChartInsufficient,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 10,
                        color: LifePalette.of(context).inkTertiary,
                      ),
                    ),
                  )
                : CustomPaint(painter: _SparkPainter(last, color)),
          ),
        ],
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.data, this.color);
  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    var lo = data.first, hi = data.first;
    for (final v in data) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = (hi - lo).abs() < 1e-9 ? 1.0 : (hi - lo);
    final dx = data.length > 1 ? size.width / (data.length - 1) : size.width;
    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = dx * i;
      final y = size.height - ((data[i] - lo) / span) * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.data != data || old.color != color;
}

/// Yatay scroll edilebilir filtre çipi (pill).
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.on,
    required this.onTap,
  });
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // A11Y-03b: dokunma alanı en az 48 dp; görünen hap aynı kalır.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: on
                  ? LifePalette.of(context).inkPrimary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
              border: Border.all(
                color: on
                    ? LifePalette.of(context).inkPrimary
                    : LifePalette.of(context).line,
              ),
            ),
            child: Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 12,
                color: on
                    ? LifePalette.of(context).bgPrimary
                    : LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Beyne sor" giriş alanı.
class _AskField extends StatelessWidget {
  const _AskField({
    required this.controller,
    required this.enabled,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('brain-ask-field'),
      controller: controller,
      enabled: enabled,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onSubmit(),
      style: LifeType.body(context).copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context)!.brainAskFieldHint,
        hintStyle: LifeType.body(
          context,
        ).copyWith(fontSize: 15, color: LifePalette.of(context).inkTertiary),
        filled: true,
        fillColor: LifePalette.of(context).bgInset,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).accent),
        ),
      ),
    );
  }
}

/// Beynin cevabı (grounded → AiCard; değilse dürüst fallback).
/// Sohbetin bir turu: soru, yanıt ve yanıtla birlikte gönderilen önceki
/// mesaj sayısı (0 = tek tur).
class _ChatEntry {
  const _ChatEntry(this.question, this.answer, this.contextMessages);
  final String question;
  final BrainAnswer answer;
  final int contextMessages;
}

class _QuestionBubble extends StatelessWidget {
  const _QuestionBubble({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Text(text, style: LifeType.body(context).copyWith(fontSize: 15)),
      ),
    );
  }
}

/// Cevap gövdesi; yalnız etiket/uyarı davranışını doğrudan sınamak için açık.
@visibleForTesting
class BrainAnswerView extends StatelessWidget {
  const BrainAnswerView({required this.answer, this.contextMessages = 0});
  final BrainAnswer answer;
  final int contextMessages;

  @override
  Widget build(BuildContext context) {
    if (answer.text.trim().isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.cloud_download_outlined,
              size: 18,
              color: LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.brainAnswerNeedsModel,
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiCard(
          body: answer.text,
          roleTag: AppLocalizations.of(context)!.brainAnswerRoleTag,
        ),
        // Play üretken AI politikası: yanıt uygulama içinden bildirilebilir
        // (mevcut cihaz-içi rapor penceresi, hangi çıktı olduğu bağlamıyla).
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const ValueKey('ai-answer-report'),
            onPressed: () => showAiReportSheet(
              context,
              contextType: 'brain_answer',
              answerText: answer.text,
            ),
            icon: const Icon(Icons.flag_outlined, size: 16),
            label: Text(AppLocalizations.of(context)!.aiReportTitle),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          answer.grounded
              ? AppLocalizations.of(
                  context,
                )!.brainAnswerGroundedCells(answer.usedCells.length)
              : contextMessages > 0
              ? AppLocalizations.of(context)!.aiAnswerConversationOnly
              : AppLocalizations.of(context)!.aiAnswerQuestionOnly,
          style: LifeType.numCaption(context),
        ),
        // SEC-LIFE-03: kayda dayanmayan cevapta tutar-benzeri metin varsa
        // metin filtrelenmez, ama kaynaksız olduğu açıkça söylenir.
        if (!answer.grounded && containsAmountLikeText(answer.text)) ...[
          const SizedBox(height: 6),
          Row(
            key: const ValueKey('ai-answer-unsourced-amounts'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 15,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.aiAnswerUnsourcedAmountsNote,
                  style: LifeType.numCaption(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkSecondary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
