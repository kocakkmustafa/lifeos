import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Beynin alanlar-arası içgörü taramasında izlediği ölçüm metrikleri.
///
/// Bunlar Z-rapor / yakalama hattının ürettiği `measurement` hücrelerinin
/// `kind` anahtarlarıdır. Liste büyüdükçe (yeni metrik eklendikçe) burası
/// genişler; motor yalnız İKİ metriğin de ölçüldüğü ortak günleri hizalar,
/// yetersiz veride sessizce atlar.
const List<String> kTrackedMetricKinds = <String>[
  'sleep',
  'mood',
  'water',
  'steps',
  'weight',
  'screen_time',
  'caffeine',
  'workout',
];

/// Beyin içgörü görünümü: alanlar-arası örüntüler + (kind → okunur etiket)
/// haritası. Etiketler kartlarda ham `kind` yerine insan-okur ad gösterir.
class BrainInsightsView {
  final List<CrossMetricInsight> insights;
  final Map<String, String> labels;
  const BrainInsightsView({required this.insights, required this.labels});

  static const BrainInsightsView empty =
      BrainInsightsView(insights: [], labels: {});
}

/// `/brain/insights` ekranının taradığı alanlar-arası örüntüler.
///
/// Sabit [kTrackedMetricKinds] + beyinde GERÇEKTEN bulunan tüm `measurement`
/// kind'leri **DİNAMİK** keşfedilir → kullanıcının ELLE girdiği rutin verisi
/// (RoutineBrainSync köprüsü) ve Z-rapor metrikleri de korele edilir. Saf
/// [BrainInsightService] üstüne kurulu; Gemma'ya HİÇ dokunmaz → model olmadan,
/// simülatörde bile çalışır.
final brainCrossMetricInsightsProvider =
    FutureProvider<BrainInsightsView>((ref) async {
  final repo = ref.watch(brainRepositoryProvider);
  // Beyindeki tüm ölçüm hücrelerinden mevcut kind + okunur etiketleri keşfet.
  final cells = await repo.queryCells(family: CellFamily.measurement);
  final kinds = <String>{...kTrackedMetricKinds};
  final labels = <String, String>{};
  for (final c in cells) {
    kinds.add(c.kind);
    if (c.label != c.kind) labels[c.kind] = c.label; // anlamlı etiketi tut
  }
  final insights = await BrainInsightService(repo).scan(kinds.toList());
  return BrainInsightsView(insights: insights, labels: labels);
});

/// `/brain/insights` — Beyin İçgörü ekranı.
///
/// İki bölüm:
///  1. **İçgörüler** — kullanıcının KENDİ verisinden dürüstçe derecelenmiş
///     alanlar-arası örüntüler ("X ↔ Y", r/n + verdict, korelasyon≠nedensellik).
///  2. **Beyne sor** — serbest soru → GraphRAG + cihaz-içi Gemma; model yoksa
///     deterministik fallback (asla boş ekran).
///
/// [RoutineInsightsScreen] ile aynı iskelet: [LifePageScaffold] + [LifeTopBar],
/// async durumlar `.when` ile; renk/tipo yalnız tokens'tan.
class BrainInsightsScreen extends ConsumerStatefulWidget {
  const BrainInsightsScreen({super.key});

  @override
  ConsumerState<BrainInsightsScreen> createState() =>
      _BrainInsightsScreenState();
}

class _BrainInsightsScreenState extends ConsumerState<BrainInsightsScreen> {
  final TextEditingController _askCtrl = TextEditingController();

  bool _asking = false;
  BrainAnswer? _answer;

  @override
  void dispose() {
    _askCtrl.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final query = _askCtrl.text.trim();
    if (query.isEmpty || _asking) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _asking = true;
      _answer = null;
    });
    BrainAnswer? result;
    try {
      result = await ref.read(brainServiceProvider).answer(query);
    } catch (_) {
      // Beyin patlamaz: hata = "henüz hazır değil" deterministik fallback.
      result = const BrainAnswer(text: '', usedCells: [], grounded: false);
    }
    if (!mounted) return;
    setState(() {
      _asking = false;
      _answer = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(brainCrossMetricInsightsProvider);

    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Beyin'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text('Beyin İçgörüleri',
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            'Beynin, yalnızca SENİN verinden örüntüler arar — cihazında, '
            'gizli kalarak.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── 1. İçgörü bölümü ───────────────────────────────────────
          Text('ÖRÜNTÜLER', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          insightsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'İçgörüler yüklenemedi: $e',
                style: LifeType.caption(context),
              ),
            ),
            data: (view) {
              if (view.insights.isEmpty) {
                return const EmptyState(
                  icon: Icons.insights_outlined,
                  message:
                      'Yeterli veri toplandıkça örüntüler burada belirir.\n'
                      'Rutinlerini birkaç gün işaretledikçe beyin, alanlar '
                      'arası bağları yüzeye çıkarmaya başlar.',
                );
              }
              return Column(
                children: [
                  for (final ins in view.insights) ...[
                    _InsightCard(insight: ins, labels: view.labels),
                    const SizedBox(height: LifeTokens.space3),
                  ],
                ],
              );
            },
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── 2. Beyne sor bölümü ────────────────────────────────────
          Text('BEYNE SOR', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          Text(
            'Kendi yaşam verine dayalı bir soru sor — örn. "en iyi uyuduğum '
            'günlerde ne yapıyorum?"',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          _AskField(
            controller: _askCtrl,
            enabled: !_asking,
            onSubmit: _ask,
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: _asking ? 'Beyin düşünüyor…' : 'Beyne sor',
              icon: Icons.auto_awesome,
              onPressed: _asking ? null : _ask,
            ),
          ),
          if (_asking) ...[
            const SizedBox(height: LifeTokens.space4),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_answer != null) ...[
            const SizedBox(height: LifeTokens.space4),
            _AnswerView(answer: _answer!),
          ],

          // ── Disclaimer dipnotu ─────────────────────────────────────
          const SizedBox(height: LifeTokens.space7),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              'Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi '
              'değildir.',
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tek bir alanlar-arası örüntü kartı: "X ↔ Y" + r/n + verdict rozeti + dürüst
/// "korelasyon ≠ nedensellik" notu.
class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight, this.labels = const {}});

  final CrossMetricInsight insight;

  /// kind → okunur etiket (rutin adı / Z-rapor). Yoksa kanonik Türkçe ada düşer.
  final Map<String, String> labels;

  /// Bilinen kanonik metrik kind'leri için Türkçe görünen ad.
  static const Map<String, String> _canonicalLabel = {
    'water': 'Su',
    'sleep': 'Uyku',
    'steps': 'Adım',
    'mood': 'Ruh hali',
    'workout': 'Antrenman',
    'weight': 'Kilo',
    'caffeine': 'Kafein',
    'screen_time': 'Ekran süresi',
    'meditation': 'Meditasyon',
    'reading': 'Okuma',
    'gratitude': 'Şükran',
    'energy': 'Enerji',
  };

  String _label(String kind) =>
      labels[kind] ?? _canonicalLabel[kind] ?? _prettify(kind);

  /// Etiketsiz `kind`'i okunur hâle getirir: `routine_` ön-eki + `_`→boşluk.
  static String _prettify(String kind) {
    var s = kind.startsWith('routine_') ? kind.substring(8) : kind;
    s = s.replaceAll('_', ' ').trim();
    if (s.isEmpty) return kind;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final rStr = insight.r.toStringAsFixed(2);
    return Container(
      width: double.infinity,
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
              Expanded(
                child: Text(
                  '${_label(insight.metricA)} ↔ ${_label(insight.metricB)}',
                  style: LifeType.h2(context).copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              _VerdictBadge(verdict: insight.verdict),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'r = $rStr · n = ${insight.n} gözlem',
            style: LifeType.numCaption(context),
          ),
          const SizedBox(height: 8),
          Text(
            insight.note,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifeTokens.inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Verdict rozeti — strong=accent (terracotta), candidate=amber. Diğerleri
/// (zaten filtrelendiği için pratikte gelmez) tertiary çizgiyle gösterilir.
class _VerdictBadge extends StatelessWidget {
  const _VerdictBadge({required this.verdict});

  final CorrelationVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (verdict) {
      CorrelationVerdict.strong => ('Güçlü', LifeTokens.accent),
      CorrelationVerdict.candidate => ('Aday', LifeTokens.warning),
      CorrelationVerdict.weak => ('Zayıf', LifeTokens.inkTertiary),
      CorrelationVerdict.insufficient => ('Yetersiz', LifeTokens.inkTertiary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Text(
        label,
        style: LifeType.body(context).copyWith(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// "Beyne sor" giriş alanı — bgInset, hairline, gönderim klavyeden de tetiklenir.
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
      controller: controller,
      enabled: enabled,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onSubmit(),
      style: LifeType.body(context).copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: 'Beynine bir soru sor…',
        hintStyle: LifeType.body(context).copyWith(
          fontSize: 15,
          color: LifeTokens.inkTertiary,
        ),
        filled: true,
        fillColor: LifeTokens.bgInset,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.accent),
        ),
      ),
    );
  }
}

/// Beynin cevabı. grounded ise [AiCard] (AI sesi) + "dayandığı N hücre" notu;
/// değilse dürüst deterministik fallback metni.
class _AnswerView extends StatelessWidget {
  const _AnswerView({required this.answer});

  final BrainAnswer answer;

  @override
  Widget build(BuildContext context) {
    if (!answer.grounded) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.cloud_download_outlined,
                size: 18, color: LifeTokens.inkTertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sohbet için cihaz-içi AI modeli gerekir (Ayarlar → "Beyin '
                'AI\'sını indir"). O zamana dek yukarıdaki ÖRÜNTÜLER bölümü, '
                'rutinlerini işaretledikçe verinden çıkan bağları gösterir.',
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  color: LifeTokens.inkSecondary,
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
        AiCard(body: answer.text, roleTag: 'BEYİN'),
        const SizedBox(height: 6),
        Text(
          'Dayandığı ${answer.usedCells.length} hücre — yalnızca senin verin.',
          style: LifeType.numCaption(context),
        ),
      ],
    );
  }
}
