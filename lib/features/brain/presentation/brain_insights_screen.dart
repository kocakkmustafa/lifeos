import 'dart:async';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/decisions/experiment_card.dart';
import 'package:lifeos/features/brain/presentation/on_this_day_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:go_router/go_router.dart';

import 'package:intl/intl.dart';

import 'package:lifeos/domain/ai/amount_like_text.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/features/brain/data/brain_store.dart' show BrainSession;
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/brain/presentation/period_summary_card.dart';
import 'package:lifeos/features/brain/presentation/smart_question_card.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/features/brain/presentation/twin.dart';
import 'package:lifeos/features/nehir/nehir_degisimler.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
// tokens.dart kendi LifeDomain enum'unu tanımlar; biz beynin LifeDomain'ini
// (cell.dart) kullanıyoruz → çakışmayı önlemek için tokens'ınkini gizle.
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;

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

  /// kind -> tüm hücrelerinin alanları (yalnız SON hücre değil). Akıllı soru
  /// (LIFE-118c) kapalı-varsayılan kuralı bunu kullanır.
  final Map<String, Set<LifeDomain>> kindAreas;

  /// Rutin tamamlamasından gelen hücresi olan türler.
  final Set<String> routineKinds;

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
    this.kindAreas = const {},
    this.routineKinds = const {},
  });

  static const BrainInsightsView empty = BrainInsightsView(
    insights: [],
    labels: {},
    domains: {},
    series: {},
  );
}

/// `/brain/insights` çapraz-alan örüntüleri. Sabit [kTrackedMetricKinds] +
/// beyinde GERÇEKTEN bulunan tüm `measurement` kind'leri DİNAMİK keşfedilir →
/// elle girilen rutin/mood/cycle verisi de korele edilir. Saf
/// [BrainInsightService]; Model/ağ çağrısı yoktur → çevrimdışı da çalışır.
final brainCrossMetricInsightsProvider = FutureProvider<BrainInsightsView>((
  ref,
) async {
  final repo = ref.watch(brainRepositoryProvider);
  final session = ref.watch(brainSessionProvider);
  final cells = await repo.queryCells(family: CellFamily.measurement);

  final kinds = <String>{...kTrackedMetricKinds};
  final labels = <String, String>{};
  final domains = <String, LifeDomain>{};
  final kindAreas = <String, Set<LifeDomain>>{};
  final routineKinds = <String>{};
  for (final c in cells) {
    (kindAreas[c.kind] ??= <LifeDomain>{}).add(c.domain);
    if (c.data['source'] == 'routine' ||
        c.data.containsKey('routineId') ||
        c.id.startsWith('rt:')) {
      routineKinds.add(c.kind);
    }
    kinds.add(c.kind);
    if (c.label != c.kind) labels[c.kind] = c.label;
    domains[c.kind] = c.domain;
  }

  // L2-098: the small charts and the engine read the same daily series from
  // the one reader (E18: not mentioned is left out, "did not happen" is 0,
  // the last record of a day wins); each kind is read once.
  final source = defaultInsightSeriesSource(repo);
  final byKindDay = <String, Map<String, double>>{
    for (final kind in kinds) kind: await source.dailySeries(kind),
  };
  final series = <String, List<double>>{};
  byKindDay.forEach((kind, dayMap) {
    if (dayMap.isEmpty) return;
    final days = dayMap.keys.toList()..sort();
    series[kind] = [for (final d in days) dayMap[d]!];
  });

  // L2-222: the calculation does not hold up the screen.
  final scan = await ref.read(insightScanRunnerProvider)((
    kinds: kinds.toList(),
    byKindDay: byKindDay,
    domains: domains,
  ));
  // The account may have changed or the records may be erased by now: nothing
  // of the old ones is shown or offered to the memory. Not an error, which
  // would leave a reader of the old future waiting through the retries; the
  // provider reads again for the new session.
  if (!session.isCurrent) return BrainInsightsView.empty;
  // Hafıza türetmesi ekranı bekletmez; hata/yavaşlık içgörüyü etkilemez.
  unawaited(_syncMentorMemory(ref, session, scan.insights, domains));
  return BrainInsightsView(
    insights: scan.insights,
    pending: scan.pending,
    labels: labels,
    domains: domains,
    series: series,
    byKindDay: byKindDay,
    kindAreas: kindAreas,
    routineKinds: routineKinds,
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
  BrainSession session,
  List<CrossMetricInsight> insights,
  Map<String, LifeDomain> domains,
) async {
  try {
    // Sağlayıcı değil doğrudan okuma: tercih okunamazsa hata catch'te kalır,
    // sağlayıcı hatası olarak bölgeye sızmaz.
    final prefs = await SharedPreferences.getInstance();
    if (!session.isCurrent) return;
    // L2-096: all learning off = nothing new and nothing derived before is
    // changed; a category not answered yet adds nothing and keeps what it
    // stored. The memory screen still shows and erases what is stored.
    final svc = ref.read(memoryFactsServiceProvider);
    final plan = planInsightFacts(
      insights,
      decided: svc.decidedDerivedIds(),
      domains: domains,
      learning: MemoryLearningPreference.isOn(prefs),
      enabledSensitive: MemoryCategoryPreferences.enabledIn(prefs),
      unanswered: MemoryCategoryPreferences.unansweredIn(prefs),
      now: DateTime.now(),
    );
    if (plan == null) return;
    final before = {
      for (final f in svc.all())
        if (f.isDerived) f.id,
    };
    final changed = await svc.syncDerived(plan.derived, hold: plan.hold);
    // YENİ-61c: silmelerin 30 günlük süresi eşitleme sonunda da işler (günde
    // en çok bir kez; açılıştaki çağrı zaten koştuysa bu atlanır).
    unawaited(svc.purgeIfDue().then((_) {}, onError: (Object _) {}));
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
      // FK1: bildirim ancak uygun olgu varken kurulur; yeni olgu sayılsın.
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

/// Ölçüm adı: yerelleştirilmiş kanonik etiket > kayıtta saklanan etiket.
String brainMetricLabel(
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
  if (ins.lagDays >= 2) {
    return ins.r >= 0
        ? l10n.brainInsightSentenceLaterPositive(a, b, ins.lagDays)
        : l10n.brainInsightSentenceLaterNegative(a, b, ins.lagDays);
  }
  if (ins.lagDays > 0) {
    return ins.r >= 0
        ? l10n.brainInsightSentenceLaggedPositive(a, b)
        : l10n.brainInsightSentenceLaggedNegative(a, b);
  }
  return ins.r >= 0
      ? l10n.brainInsightSentencePositive(a, b)
      : l10n.brainInsightSentenceNegative(a, b);
}

/// LIFE-106: "güven düzeyi · N gün veri · ilişki, neden değil" satırı.
String _confidenceLine(BuildContext context, CrossMetricInsight ins) {
  final l10n = AppLocalizations.of(context)!;
  final level = switch (ins.confidence!.level) {
    InsightConfidence.high => l10n.brainInsightConfHigh,
    InsightConfidence.medium => l10n.brainInsightConfMedium,
    InsightConfidence.low => l10n.brainInsightConfLow,
    InsightConfidence.uncertain ||
    InsightConfidence.insufficient => l10n.brainInsightConfUncertain,
  };
  return '$level · ${l10n.brainInsightConfDays(ins.n)} · '
      '${l10n.brainInsightConfNotCausationShort}';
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

  /// L2-224a: a personal experiment, with consent.
  final bool experiment;
  const BrainInsightsScreen({
    super.key,
    this.asTab = false,
    this.degisimler = kNehirPrototype,
    this.degisimSimdi,
    this.experiment = kExperiment,
  });

  @override
  Widget build(BuildContext context) => BrainPrivacyBoundary(
    child: _BrainInsightsBody(
      asTab: asTab,
      degisimler: degisimler,
      degisimSimdi: degisimSimdi,
      experiment: experiment,
    ),
  );
}

class _BrainInsightsBody extends ConsumerStatefulWidget {
  const _BrainInsightsBody({
    required this.asTab,
    required this.degisimler,
    required this.experiment,
    this.degisimSimdi,
  });
  final DateTime? degisimSimdi;
  final bool asTab;
  final bool degisimler;
  final bool experiment;

  @override
  ConsumerState<_BrainInsightsBody> createState() =>
      _BrainInsightsScreenState();
}

class _BrainInsightsScreenState extends ConsumerState<_BrainInsightsBody>
    with BrainPrivateState {
  /// "Güçlü" filtresi (CrossMetricInsight.isStrong: strong ve güven belirsiz değil).
  bool _strongOnly = false;

  /// Kullanıcının "yanlış · gizle" dediği örüntüler. Kalıcı store'dan yüklenir
  /// (initState) — gizlenen örüntü oturumlar arasında gizli KALIR.
  final Set<String> _hidden = <String>{};

  String _key(CrossMetricInsight i) => i.key;

  @override
  void initState() {
    super.initState();
    ref.listenManual(ownedRecordsProvider, (before, now) {
      if (before != null && before.generation != now.generation) {
        setState(_hidden.clear);
      }
      _loadHidden(AccountScope.current());
    }, fireImmediately: true);
  }

  Future<void> _loadHidden(AccountScope scope) async {
    final keys = await loadHiddenInsightKeys();
    if (brainIsCurrent &&
        keys.isNotEmpty &&
        ref.read(accountScopeProvider) == scope) {
      setState(() => _hidden.addAll(keys));
    }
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
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(brainCrossMetricInsightsProvider);
    // Motorun kendi "strong" hükmü (|r|≥0.85) varsa twin "yeni içgörü" nabzı
    // atar (D.3) — UI ayrı bir eşik uydurmaz, tek doğruluk kaynağı motor.
    final hasStrongInsight =
        insightsAsync.asData?.value.insights.any((i) => i.isStrong) ?? false;

    final l10n = AppLocalizations.of(context)!;
    final ls = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: widget.asTab ? ls.insights : l10n.brainTopBarLabel,
      showBack: !widget.asTab,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Keep the dedicated Brain identity; the main Insights tab is data-first.
          if (!widget.asTab) ...[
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
                    semanticLabel: l10n.twinLabel,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '"${twinMicrocopy(l10n, ref.watch(twinStateProvider))}"',
                    textAlign: TextAlign.center,
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 13,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LifeTokens.space4),
          ],
          Text(
            LifeType.upperOf(context, l10n.brainCrossPatternsHero),
            style: LifeType.label(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          insightsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, st) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: FailureDetailBlock(
                failure: appFailureFrom(e, st),
                style: LifeType.caption(context),
              ),
            ),
            data: (view) => Column(
              children: [
                // LIFE-118c: en çok bir akıllı soru (cihazda hesaplanır).
                const SmartQuestionCard(),
                if (ref.watch(onThisDayProvider).asData?.value
                    case final memory?)
                  OnThisDayCard(memory: memory, view: view),
                // L2-099: every relation offered and not kept yet, also
                // after a restart; memory takes it only with the yes.
                for (final f in ref.watch(memoryFactsProvider))
                  if (f.isDerived && f.pending) _MemoryAddedLine(fact: f),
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
          // LIFE-120d: alan + dönem özeti (hesaplanmış sayılar; AI yok).
          const SizedBox(height: LifeTokens.space4),
          const PeriodSummaryCard(),
          if (widget.experiment) ...[
            const SizedBox(height: LifeTokens.space4),
            const ExperimentCard(),
          ],
          if (widget.asTab) ...[
            const SizedBox(height: LifeTokens.space4),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  LifeRow(
                    key: const ValueKey('insights-link-weekly'),
                    title: l10n.miscWeeklyTopBarLabel,
                    onTap: () => context.push('/weekly'),
                  ),
                  LifeRow(
                    key: const ValueKey('insights-link-monthly'),
                    title: l10n.monthlyTitle(
                      DateTime.now().year,
                      DateTime.now().month.toString().padLeft(2, '0'),
                    ),
                    divider: false,
                    onTap: () => context.push('/monthly'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          // Sorular ve düzeltmeler artık sohbette ("ekranlar gösterir").
          LifeChatLink(label: ls.chatAsk),
          const SizedBox(height: LifeTokens.space3),
          Text(
            '${l10n.brainDisclaimerShort} ${ls.notMedical}',
            style: LifeType.caption(context),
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
              l10n.memoryProposalLine(sentence),
              style: LifeType.caption(context),
            ),
          ),
          TextButton(
            key: ValueKey('memory-proposal-keep-${fact.id}'),
            onPressed: () async {
              ref.read(recentlyDerivedFactsProvider.notifier).dismiss(fact.id);
              await ref
                  .read(memoryFactsServiceProvider)
                  .approveDerived(fact.id);
              await ref.read(memoryFactsProvider.notifier).refresh();
              // A kept relation may now be the evening note's sentence.
              ref
                  .read(routineNotificationServiceProvider)
                  .rearmMentorNotice()
                  .ignore();
            },
            child: Text(l10n.memoryProposalKeep),
          ),
          // No: rejected for good, the same relation is not offered again.
          TextButton(
            key: ValueKey('memory-proposal-no-${fact.id}'),
            onPressed: () async {
              ref.read(recentlyDerivedFactsProvider.notifier).dismiss(fact.id);
              if (await ref.read(memoryFactsServiceProvider).delete(fact.id)) {
                await ref.read(memoryFactsProvider.notifier).refresh();
              }
            },
            child: Text(l10n.memoryProposalNo),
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

  bool _isStrong(CrossMetricInsight i) => i.isStrong;
  String _key(CrossMetricInsight i) => i.key;

  /// "Yetersiz veri" dürüstlüğü: en çok veriye sahip bekleyen çift için kaç
  /// ortak gün daha gerektiğini söyler; içgörü UYDURMAZ.
  Widget? _pendingNote(BuildContext context) {
    if (view.pending.isEmpty) return null;
    final p = view.pending.first;
    return Text(
      AppLocalizations.of(context)!.brainInsightPendingNote(
        brainMetricLabel(context, view.labels, p.metricA),
        brainMetricLabel(context, view.labels, p.metricB),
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
      // Eşik gerçek: scanV2 en az kMinConfidenceDays (14) ortak gün ister.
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
        LifeInsightCard(
          tag: LifeStrings.of(context).insightTag,
          text: AppLocalizations.of(
            context,
          )!.brainInsightsSummary(all.length, strongN),
        ),
        const SizedBox(height: LifeTokens.space4),

        // Filtre çipleri.
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            LifeChip(
              label: AppLocalizations.of(context)!.brainFilterAll(all.length),
              selected: !strongOnly,
              onTap: strongOnly ? onToggleStrong : () {},
            ),
            LifeChip(
              label: AppLocalizations.of(context)!.brainFilterStrong(strongN),
              selected: strongOnly,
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
              labelA: brainMetricLabel(context, view.labels, ins.metricA),
              labelB: brainMetricLabel(context, view.labels, ins.metricB),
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
              fontSize: 12,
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
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifePalette.of(context).glassCard,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.zero,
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
                          ).copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          // n < 14: ilişki cümlesi kurulmaz (E7); yalnız
                          // "yetersiz veri (n gün)" denir.
                          ins.insufficientData
                              ? AppLocalizations.of(
                                  context,
                                )!.brainInsightConfInsufficient(ins.n)
                              : _insightSentence(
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
                        if (ins.confidence != null &&
                            !ins.insufficientData) ...[
                          const SizedBox(height: 6),
                          Text(
                            _confidenceLine(context, ins),
                            key: const ValueKey('insight-confidence'),
                            style: LifeType.caption(context).copyWith(
                              color: LifePalette.of(context).inkSecondary,
                            ),
                          ),
                        ] else if (ins.insufficientData) ...[
                          const SizedBox(height: 6),
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.brainInsightConfNotCausationShort,
                            key: const ValueKey('insight-confidence'),
                            style: LifeType.caption(context).copyWith(
                              color: LifePalette.of(context).inkSecondary,
                            ),
                          ),
                        ],
                        if (widget.degisimler) ...[
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.nehirChangesRelationLabel,
                            style: LifeType.sectionLabel(
                              context,
                            ).copyWith(fontSize: 12),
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
                                  metin: ins.isStrong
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
                  // n < 14: güç/hüküm gösterilmez (güçlü iddia yok).
                  if (!ins.insufficientData)
                    // The verdict is a word: at large text it wraps inside
                    // its part instead of pushing the row off the screen.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(conf, style: LifeType.numCaption(context)),
                          // Güven etiketi = motorun hükmü (strong/candidate) —
                          // UI kendi eşiğini uydurmaz, hüküm sözcüğünü lokalize eder.
                          Text(
                            ins.isStrong
                                ? AppLocalizations.of(context)!.brainVerdictStrong
                                : AppLocalizations.of(
                                    context,
                                  )!.brainVerdictCandidate,
                            style: LifeType.sectionLabel(
                              context,
                            ).copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_expanded) _detail(context, ins),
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
        ? '\n${ins.lagDays >= 2 ? l10n.brainInsightDetailSplitLater(widget.labelA, widget.labelB, ins.lagDays, ins.highDays!, fmt.format(ins.meanBWhenAHigh), ins.lowDays!, fmt.format(ins.meanBWhenALow)) : (ins.lagDays > 0 ? l10n.brainInsightDetailSplitLagged : l10n.brainInsightDetailSplit)(widget.labelA, widget.labelB, ins.highDays!, fmt.format(ins.meanBWhenAHigh), ins.lowDays!, fmt.format(ins.meanBWhenALow))}'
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
              fontSize: 13,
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
            style: LifeType.sectionLabel(context).copyWith(fontSize: 12),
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
                        fontSize: 12,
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
              Icons.info_outline,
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
