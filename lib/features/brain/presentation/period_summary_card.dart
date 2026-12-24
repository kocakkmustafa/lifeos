/// LIFE-120d: alan + dönem özeti kartı (İçgörüler ekranı).
///
/// Yalnız hesaplanmış sayıları gösterir (LIFE-120a..c). AI çağrısı yok, ağ
/// yok, yazım yok; "AI üretimi" etiketi taşımaz. Hassas alanlar (sağlık,
/// finans) hafıza kategori anahtarı ([memoryCategoryPreferencesProvider])
/// kapalıyken ne seçicide görünür ne de hesaplanır; anahtar okunamazsa
/// hepsi kapalı sayılır.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_ai_switch.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';
import 'package:lifeos/features/brain/domain/period_summary.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show brainCrossMetricInsightsProvider;
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/brain/presentation/period_ai_summary.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;
import 'package:lifeos/shared/widgets/failure_detail.dart';

/// Özetin "şimdi"si; testler sabit saat verir.
final periodSummaryNowProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// Etkin hassas kategoriler; okunamazsa ya da yükleniyorsa boş küme (kapalı).
Set<String> _enabledOrClosed(AsyncValue<Set<String>> v) =>
    v.asData?.value ?? const <String>{};

typedef PeriodSummaryRequest = ({LifeDomain area, SummaryPeriodKind period});

/// Bir alan + dönem için özet. Alan gösterilemezse depoya hiç sorulmaz.
final periodSummaryProvider = FutureProvider.autoDispose
    .family<PeriodSummary, PeriodSummaryRequest>((ref, req) async {
      Set<String> enabled;
      try {
        enabled = await ref.watch(memoryCategoryPreferencesProvider.future);
      } catch (_) {
        enabled = const <String>{};
      }
      if (!periodSummaryAreaVisible(req.area, enabled)) {
        return const PeriodSummaryHidden();
      }
      // Yeni kayıttan sonra içgörü görünümünü yenileyen yerler (sohbet,
      // Nehir, içe aktarma) bu özeti de yeniler: aynı sinyale abone olunur.
      // Değeri kullanılmaz; hatası özete taşınmaz.
      ref.watch(brainCrossMetricInsightsProvider);
      final now = ref.watch(periodSummaryNowProvider)();
      final window = switch (req.period) {
        SummaryPeriodKind.week => SummaryWindow.weekOf(now),
        SummaryPeriodKind.month => SummaryWindow.monthOf(now),
      };
      // Sorgu penceresi saat dilimi kaymasına karşı iki gün geniş; kesin
      // süzme özet hesabındadır.
      final cells = await ref
          .watch(brainRepositoryProvider)
          .queryCells(
            domain: req.area,
            since: window.previous.start.subtract(const Duration(days: 2)),
            until: window.end.add(const Duration(days: 2)),
          );
      return buildPeriodSummary(
        cells,
        area: req.area,
        period: req.period,
        now: now,
        enabledSensitive: enabled,
      );
    });

String _areaName(AppLocalizations l, LifeDomain d) => switch (d) {
  LifeDomain.health => l.homeDomainHealth,
  LifeDomain.life => l.homeDomainLife,
  LifeDomain.education => l.homeDomainEducation,
  LifeDomain.vehicle => l.homeDomainVehicle,
  LifeDomain.finance => l.homeDomainFinance,
};

/// Dönem özeti kartı: alan ve dönem seçici, sayılar, kıyas, kaynaklar.
class PeriodSummaryCard extends ConsumerStatefulWidget {
  const PeriodSummaryCard({super.key});

  @override
  ConsumerState<PeriodSummaryCard> createState() => _PeriodSummaryCardState();
}

class _PeriodSummaryCardState extends ConsumerState<PeriodSummaryCard> {
  LifeDomain? _area;
  SummaryPeriodKind _period = SummaryPeriodKind.week;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final prefs = ref.watch(memoryCategoryPreferencesProvider);
    final enabled = _enabledOrClosed(prefs);
    final areas = visiblePeriodSummaryAreas(enabled);
    final area = areas.contains(_area)
        ? _area!
        : (areas.isEmpty ? null : areas.first);
    // Not yalnız gerçekten gizlenen bir alan varken (ilişkiler bir alana
    // eşlenmez; yalnız onun kapalı olması bir alanı gizlemez).
    final anyOff = LifeDomain.values.any(
      (d) => !periodSummaryAreaVisible(d, enabled),
    );

    return LifeCard(
      key: const ValueKey('period-summary-card'),
      title: l.periodSummaryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.periodSummaryComputedNote, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space2),
          Wrap(
            spacing: 4,
            children: [
              for (final d in areas)
                LifeChip(
                  key: ValueKey('period-summary-area-${d.name}'),
                  label: _areaName(l, d),
                  selected: d == area,
                  onTap: () => setState(() => _area = d),
                ),
            ],
          ),
          Wrap(
            spacing: 4,
            children: [
              LifeChip(
                key: const ValueKey('period-summary-week'),
                label: l.periodSummaryWeek,
                selected: _period == SummaryPeriodKind.week,
                onTap: () => setState(() => _period = SummaryPeriodKind.week),
              ),
              LifeChip(
                key: const ValueKey('period-summary-month'),
                label: l.periodSummaryMonth,
                selected: _period == SummaryPeriodKind.month,
                onTap: () => setState(() => _period = SummaryPeriodKind.month),
              ),
            ],
          ),
          if (anyOff) ...[
            const SizedBox(height: LifeTokens.space2),
            Text(
              l.periodSummaryHiddenNote,
              key: const ValueKey('period-summary-hidden-note'),
              style: LifeType.caption(context),
            ),
          ],
          const SizedBox(height: LifeTokens.space3),
          if (prefs.isLoading && !prefs.hasValue)
            const _Loading()
          else if (area != null)
            _SummaryBody(request: (area: area, period: _period)),
          if (kPeriodAiSummary && area != null)
            PeriodAiSummary(
              key: ValueKey('period-ai-${area.name}-${_period.name}'),
              area: area,
              period: _period,
            ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 16),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _SummaryBody extends ConsumerWidget {
  const _SummaryBody({required this.request});

  final PeriodSummaryRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ref
        .watch(periodSummaryProvider(request))
        .when(
          loading: () => const _Loading(),
          error: (e, st) => FailureDetailBlock(
            failure: appFailureFrom(e, st),
            style: LifeType.caption(context),
          ),
          data: (s) => switch (s) {
            // Seçici gizli alanı sunmaz; buraya düşerse hiçbir şey gösterilmez.
            PeriodSummaryHidden() => const SizedBox.shrink(),
            final PeriodSummaryReady r => _ReadyView(
              summary: r,
              period: request.period,
              l: l,
            ),
          },
        );
  }
}

/// Sayı biçimi: en çok iki ondalık. Sıfır olmayan küçük bir değer iki
/// ondalıkta "0" görünecekse altı ondalığa kadar yazılır; yine "0" ise
/// "neredeyse 0" denir (sıfır olmayanı sıfır diye göstermemek için).
String _num(AppLocalizations l, double v) {
  final locale = l.localeName;
  final f = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 2;
  final zero = f.format(0);
  var s = f.format(v.abs());
  if (v != 0 && s == zero) {
    final fine = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 6;
    s = fine.format(v.abs());
    if (s == fine.format(0)) return l.periodSummaryNearZero;
  }
  return v < 0 ? '-$s' : s;
}

/// İki ortalamanın farkı kayan nokta gürültüsünden büyük mü. 0,1 + 0,2 gibi
/// toplamlar tam sayıya inmez; "+3E-17" gibi bir değişim gösterilmez.
bool _realChange(double delta, double a, double b) {
  final scale = math.max(1.0, math.max(a.abs(), b.abs()));
  return delta.abs() > scale * 1e-9;
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.summary,
    required this.period,
    required this.l,
  });

  final PeriodSummaryReady summary;
  final SummaryPeriodKind period;
  final AppLocalizations l;

  String _label(String kind) =>
      canonicalInsightLabel(l, kind) ?? summary.labels[kind] ?? kind;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (s.isEmpty) {
      return Text(
        l.periodSummaryEmpty,
        key: const ValueKey('period-summary-empty'),
        style: LifeType.body(context),
      );
    }
    final children = <Widget>[
      Text(
        period == SummaryPeriodKind.week
            ? l.periodSummaryWeekSoFar
            : l.periodSummaryMonthSoFar,
        style: LifeType.caption(context),
      ),
      const SizedBox(height: LifeTokens.space2),
    ];
    for (final c in s.changes) {
      children.add(
        _KindBlock(
          key: ValueKey('period-summary-kind-${c.kind}'),
          title: _label(c.kind),
          lines: _kindLines(c),
        ),
      );
    }
    children.add(_Sources(summary: s, l: l, labelOf: _label));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  List<String> _kindLines(KindChange c) {
    final cur = summary.currentKind(c.kind);
    final prev = summary.previousKind(c.kind);
    final lines = <String>[];
    final allAbsent =
        cur != null && cur.valueCount > 0 && cur.absentCount == cur.valueCount;
    if (cur == null) {
      lines.add(l.periodSummaryNoneThisPeriod);
    } else {
      lines.add(
        '${l.periodSummaryRecords(cur.count)} · ${l.periodSummaryDays(cur.days)}',
      );
      // Yalnız "olmadı" kayıtları varsa (hepsi 0 sayılır) ortalama, tek değer
      // ve kıyas satırı gösterilmez: hesaplanmış bir sıfır sonuç gibi
      // okunmasın; yalnız "olmadı" sayısı söylenir.
      if (allAbsent) {
        // boş
      } else if (cur.valueCount >= kPeriodSummaryMinValuesForMean) {
        lines.add(
          l.periodSummaryMean(
            _num(l, cur.mean!),
            _num(l, cur.min!),
            _num(l, cur.max!),
          ),
        );
      } else if (cur.valueCount == 1) {
        lines.add(l.periodSummarySingleValue(_num(l, cur.min!)));
      }
      if (cur.absentCount > 0) {
        lines.add(l.periodSummaryAbsent(cur.absentCount));
      }
    }
    if (prev == null) {
      lines.add(l.periodSummaryNoPrevious);
      return lines;
    }
    lines.add(l.periodSummaryPrevious(l.periodSummaryRecords(prev.count)));
    if (cur == null || allAbsent) return lines;
    if (summary.meanDeltaShown(c)) {
      final d = c.meanDelta!;
      lines.add(
        !_realChange(d, c.currentMean!, c.previousMean!)
            ? l.periodSummaryMeanSame
            : l.periodSummaryMeanChange(d > 0 ? '+${_num(l, d)}' : _num(l, d)),
      );
    } else if (c.meanDeltaStatus == MeanDeltaStatus.notRepresentable) {
      lines.add(l.periodSummaryMeanNotComparable);
    } else if (cur.valueCount > 0 || prev.valueCount > 0) {
      lines.add(l.periodSummaryMeanTooLittle);
    }
    return lines;
  }
}

class _KindBlock extends StatelessWidget {
  const _KindBlock({super.key, required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: LifeTokens.space3),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: LifeType.body(context)),
          ),
          for (final line in lines)
            Text(line, style: LifeType.caption(context)),
        ],
      ),
    ),
  );
}

class _Sources extends StatelessWidget {
  const _Sources({
    required this.summary,
    required this.l,
    required this.labelOf,
  });

  final PeriodSummaryReady summary;
  final AppLocalizations l;
  final String Function(String kind) labelOf;

  String _line(String locale, Cell c) {
    final when = DateFormat.MMMd(
      locale,
    ).add_Hm().format(c.occurredAt.toLocal());
    final base = '${labelOf(c.kind)} · $when';
    if (c.family != CellFamily.measurement) return base;
    final o = DailyObservation.fromData(c.data);
    if (o is DidNotHappenDay) return '$base · ${l.periodSummarySourceAbsent}';
    final v = o.observed;
    return v != null && v.isFinite ? '$base · ${_num(l, v)}' : base;
  }

  @override
  Widget build(BuildContext context) {
    final cited = summary.cited;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const ValueKey('period-summary-sources'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: LifeTokens.space2),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          l.periodSummarySources(cited.total),
          style: LifeType.body(context),
        ),
        children: [
          for (final c in summary.sources)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                _line(l.localeName, c),
                style: LifeType.caption(context),
              ),
            ),
          if (cited.truncated)
            Text(
              l.periodSummarySourcesMore(cited.omitted),
              style: LifeType.caption(context),
            ),
        ],
      ),
    );
  }
}
