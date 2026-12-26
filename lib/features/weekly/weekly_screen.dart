import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/decisions/weekly_support_card.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/weekly` — Refleksiyon / Z-Raporu.
///
/// v2 L-044: bu ekran 60 satırdı, `ref` hiç kullanılmıyordu ve ÜÇ bölümü de
/// koşulsuz `EmptyState` gösteriyordu — ama metinleri *"…takip ettikçe burada
/// belirir"* diyordu. Ekranın vaadi ile kodu arasındaki fark tam olarak bu
/// dalganın avladığı sınıftı. Paywall'daki `pw2RowWeekly` satırı da üç tierde
/// ✓ gösteriyordu, yani var olmayan bir yetenek satılıyordu.
///
/// Şimdi:
///  • **Bu haftanın özü** → `WeeklySummaryCalculator` metriklerinden gerçek
///    değerler. Veri olmayan metrik satırı ÇİZİLMEZ (sıfır göstermek "veri
///    yok"tan farklı bir şey iddia eder); hiç kayıt yoksa dürüst boş durum.
///  • **Refleksiyon** → `SmartMemoryService`'in Hive'a yazdığı ama bugüne
///    kadar hiçbir ekranda GÖSTERİLMEYEN haftalık AI içgörüsü. Kayıt kendi
///    tarih aralığıyla etiketlenir (7 günlük not bloğu takvim haftasıyla
///    hizalı değil).
///  • **Tema bulutu** → SÖKÜLDÜ. Kod tabanında onu üreten hiçbir şey yok
///    (`themeCloud` araması: 0 sonuç) — L12.2'de Pro'ya paralı boş iki sağlık
///    kartının sökülmesiyle aynı gerekçe.
class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key, this.weeklySupport = kWeeklySupport});

  /// L2-224d: weekly support for the goals the person chose.
  final bool weeklySupport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    final cursor = ref.watch(weekCursorProvider);
    final weekStart = _fmtKey(cursor);
    final weekEnd = DateTime(cursor.year, cursor.month, cursor.day + 6);

    final summaryAsync = ref.watch(weeklySummaryProvider(weekStart));
    final insightAsync = ref.watch(weeklyInsightProvider(weekStart));
    final atCurrentWeek = ref.watch(weekCursorAtCurrentProvider);

    return LifeScreenScaffold(
      title: l10n.miscWeeklyTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _WeekNavigator(
            label: l10n.weeklyRangeLabel(
              _fmtShort(cursor, locale),
              _fmtShort(weekEnd, locale),
            ),
            prevTooltip: l10n.weeklyPrevWeek,
            nextTooltip: l10n.weeklyNextWeek,
            onPrev: () => ref.read(weekCursorProvider.notifier).prev(),
            onNext: atCurrentWeek
                ? null
                : () => ref.read(weekCursorProvider.notifier).next(),
          ),
          if (weeklySupport) ...[
            const SizedBox(height: LifeTokens.space5),
            const WeeklySupportCard(),
          ],
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.miscWeeklySectionEssence,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          summaryAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: LifeTokens.space5),
              child: Center(
                child: CircularProgressIndicator(
                  color: LifePalette.of(context).accent,
                ),
              ),
            ),
            error: (_, _) => EmptyState(
              icon: Icons.insights_outlined,
              message: l10n.weeklyEssenceEmpty,
            ),
            data: (summary) => weeklySummaryHasData(summary)
                ? _EssenceMetrics(summary: summary!, locale: locale)
                : EmptyState(
                    icon: Icons.insights_outlined,
                    message: l10n.weeklyEssenceEmpty,
                  ),
          ),
          // Refleksiyon bölümü — ÜRETİCİSİ ÇALIŞABİLİYORSA çizilir.
          //
          // Adversarial tur (2026-07-27) yakaladı: bu bölümü eklemek, tam da
          // bu dalganın avladığı hatayı üretiyordu. Tek üreticisi
          // `SmartMemoryService` ve o BULUT AI gerektiriyor; `build_store.sh`
          // `ENABLE_CLOUD_AI`/`GEMINI_API_KEY` define'larını BİLİNÇLİ olarak
          // geçmiyor (gizlilik kapısı). Yani mağaza build'inde bu bölüm
          // YAPISAL OLARAK asla dolamazdı — ama boş-durum metni
          // "…takip ettikçe burada görünür" diyordu. Karşılıksız söz.
          //
          // Kural: elde gösterilecek bir içgörü VARSA göster (eski bir
          // build'den kalmış olabilir); yoksa yalnız üretici gerçekten
          // koşabiliyorken "birikince gelecek" DE. İkisi de değilse bölümü
          // hiç açma — olmayan bir şeyi vaat etme.
          ...insightAsync.when(
            loading: () => const <Widget>[SizedBox(height: LifeTokens.space5)],
            error: (_, _) => const <Widget>[],
            data: (insight) {
              if (insight == null && !AiConfig.isConfigured) {
                return const <Widget>[];
              }
              return <Widget>[
                const SizedBox(height: LifeTokens.space5),
                Text(
                  l10n.miscWeeklySectionRetreat,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: LifeTokens.space2),
                if (insight == null)
                  EmptyState(
                    icon: Icons.self_improvement_outlined,
                    message: l10n.weeklyReflectionEmpty,
                  )
                else
                  _ReflectionCard(insight: insight, locale: locale),
              ];
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          LifeChatLink(label: LifeStrings.of(context).chatReply),
          const SizedBox(height: LifeTokens.space3),
          Text(
            LifeStrings.of(context).notMedical,
            style: LifeType.caption(context),
          ),
        ],
      ),
    );
  }

  static String _fmtKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _fmtShort(DateTime d, String locale) =>
      DateFormat.MMMd(locale).format(d);
}

// ─────────────────────────────────────────────────────────────────────────────

class _WeekNavigator extends StatelessWidget {
  const _WeekNavigator({
    required this.label,
    required this.prevTooltip,
    required this.nextTooltip,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final String prevTooltip;
  final String nextTooltip;
  final VoidCallback onPrev;

  /// `null` → içinde bulunulan haftadayız; ileri gidilecek hafta yok.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Tooltip(
          message: prevTooltip,
          child: InkWell(
            onTap: onPrev,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Icon(
                Icons.chevron_left,
                size: 22,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: LifeType.numCaption(
              context,
            ).copyWith(color: LifePalette.of(context).inkPrimary),
          ),
        ),
        Tooltip(
          message: nextTooltip,
          child: InkWell(
            onTap: onNext,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Icon(
                Icons.chevron_right,
                size: 22,
                color: onNext == null
                    ? LifePalette.of(context).inkTertiary
                    : LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Yalnız GERÇEKTEN kaydı olan metrikler çizilir. Sıfır bir değer değil,
/// veri yokluğudur — "0 sa uyku" göstermek uydurmadır.
class _EssenceMetrics extends StatelessWidget {
  const _EssenceMetrics({required this.summary, required this.locale});

  final WeeklySummary summary;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = summary.metrics;
    num n(String key) => m[key] as num? ?? 0;

    final decimal = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;

    final rows = <(String, String)>[];

    if (n(WeeklySummaryCalculator.kHealthLogCount) > 0) {
      rows.add((
        l10n.weeklyMetricSleep,
        l10n.weeklyValueHours(
          decimal.format(n(WeeklySummaryCalculator.kSleepAvg)),
        ),
      ));
      final liters = n(WeeklySummaryCalculator.kWaterSum) / 1000.0;
      if (liters > 0) {
        rows.add((
          l10n.weeklyMetricWater,
          l10n.weeklyValueLiters(decimal.format(liters)),
        ));
      }
    }

    if (n(WeeklySummaryCalculator.kStudyLogCount) > 0) {
      final mins = n(WeeklySummaryCalculator.kStudyMinutes).toInt();
      rows.add((
        l10n.weeklyMetricFocus,
        l10n.unitHoursMinutesShort('${mins ~/ 60}', '${mins % 60}'),
      ));
    }

    // v2 L-060: bu satır "Alışkanlık tamamlama" diye etiketliydi ama ölçtüğü
    // şey Drift `routineLogs` — yani RUTİNLER. Uygulamada ayrı bir alışkanlık
    // sistemi var (`/life/habits`, Hive `life_habits`) ve o buraya HİÇ
    // girmiyor: kullanıcı 5 alışkanlık işaretleyip bu satırı boş görüyordu.
    // Katman kuralı gereği domain-saf hesaplayıcı Hive'a uzanamaz, bu yüzden
    // doğru düzeltme metriği GERÇEKTE ölçtüğü şeyle adlandırmaktır.
    // Alışkanlıkların özete katılması ayrı bir iş (DEFTER L-060 notu).
    if (n(WeeklySummaryCalculator.kRoutineLogCount) > 0) {
      final pct = (n(WeeklySummaryCalculator.kRoutinesRate) * 100).round();
      rows.add((l10n.weeklyMetricRoutines, l10n.weeklyValuePercent(pct)));
    }

    // v2 L-069: alışkanlıklar artık özete giriyor. ORAN DEĞİL SAYIM —
    // "atlandı" logu olmadığı için dürüst bir payda üretilemez.
    final habitCompletions = n(
      WeeklySummaryCalculator.kHabitsCompleted,
    ).toInt();
    if (habitCompletions > 0) {
      rows.add((
        l10n.weeklyMetricHabits,
        l10n.weeklyValueCompletions(habitCompletions),
      ));
    }

    if (n(WeeklySummaryCalculator.kAlignmentDayCount) > 0) {
      rows.add((
        l10n.weeklyMetricAlignment,
        l10n.weeklyValueScore(n(WeeklySummaryCalculator.kAlignmentAvg).round()),
      ));
    }

    final journalDays = n(WeeklySummaryCalculator.kLifeEntryCount).toInt();
    if (journalDays > 0) {
      rows.add((l10n.weeklyMetricJournal, l10n.unitDaysShort('$journalDays')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++)
                LifeRow(
                  title: rows[i].$1,
                  value: rows[i].$2,
                  divider: i < rows.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.insight, required this.locale});

  final Map<String, dynamic> insight;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = '${insight['weekly_summary'] ?? ''}'.trim();
    if (body.isEmpty) {
      return EmptyState(
        icon: Icons.self_improvement_outlined,
        message: l10n.weeklyReflectionEmpty,
      );
    }

    final start = DateTime.tryParse('${insight['startDate']}');
    final end = DateTime.tryParse('${insight['endDate']}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeInsightCard(tag: l10n.miscWeeklyAiRoleTag, text: body),
        if (start != null && end != null) ...[
          const SizedBox(height: LifeTokens.space2),
          // İçgörü 7 günlük NOT bloğuna göre tarihlenir; takvim haftasıyla
          // birebir örtüşmeyebilir → gerçek aralığı yazmak zorunda.
          Text(
            l10n.weeklyInsightRange(
              DateFormat.MMMd(locale).format(start),
              DateFormat.MMMd(locale).format(end),
            ),
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ],
      ],
    );
  }
}
