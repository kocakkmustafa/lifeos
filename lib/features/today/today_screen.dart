import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/features/today/widgets/hydration_card.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/today/widgets/now_card.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/brain/presentation/twin.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today` — the heart screen of LifeOS.
///
/// Layout (Brief B, handoff 2026-06-11 — 8+ blok → 5):
///  1 Hero: minimal greeting + tek "şimdi kartı" (AI koç cümlesi kartın
///    alt satırı — ayrı kart değil)
///  2 Rutinler: maks 3 + "tümünü gör"
///  3 Alan nabzı: 5 domain TEK kompakt şerit (detay domain sayfasında)
///  4 Hızlı giriş: tek satır yatay çip
///  5 Günlük + arşiv en altta; cycle yalnız opt-in
/// Every value is sourced from a real provider; elements without a real
/// data source are intentionally omitted.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _journalCtrl = TextEditingController();

  @override
  void dispose() {
    _journalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final health = ref.watch(healthAggregatesProvider(date));
    final finance = ref.watch(financeSummaryProvider(date));
    final currencySymbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final education = ref.watch(educationSummaryProvider(date));
    final alignment = ref.watch(alignmentScoreProvider(date));

    final streak = StreakService.computeOverallStreak();
    final coachLine =
        alignmentSuggestionText(AppLocalizations.of(context)!, alignment.suggestion);

    final l10n = AppLocalizations.of(context)!;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _turkishDate(context, date),
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'today'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Row(
            children: [
              // Brief D yüzey 1: mini-twin — tek bakışta durum, tap → Brain.
              GestureDetector(
                onTap: () => context.push('/brain/insights'),
                child: Twin(
                  state: ref.watch(twinStateProvider),
                  size: 46,
                  threads: [
                    health.dietKcal > 0,
                    finance.dailyNet != 0,
                    education.totalTasks > 0,
                    alignment.score > 0,
                  ].where((x) => x).length,
                  semanticLabel: l10n.twinLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child:
                    _greeting(context, streakDays: streak.currentStreak),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space4),
          // 1 · Tek "şimdi kartı" — eski AiCard + ayrı mood kartı + ayrı
          //     Z-Raporu CTA'sının yerini saat-bağlamlı tek kart aldı.
          NowCard(coachLine: coachLine),
          const SizedBox(height: LifeTokens.space3),
          // 1b · Çapraz-özet: bugün ders/rutin/antrenman sayısı (v2 L8.3).
          // Üçü de 0 ise kendini gizler (SizedBox.shrink).
          const DaySummaryCard(),
          const SizedBox(height: LifeTokens.space6),
          // Apple Health / Health Connect nudge — yalnız BAĞLI DEĞİLKEN
          // görünür (primary feature görünürlüğü, 2.5.1). Bağlanınca gizlenir,
          // Today sadeliği korunur; tam kart Health panosunda.
          if (!ref.watch(healthSyncProvider).connected) ...[
            const HealthConnectCard(compact: true),
            const SizedBox(height: LifeTokens.space6),
          ],
          // Opt-in olmadıkça kendini gizler (SizedBox.shrink).
          const CycleSection(),
          // 2 · Rutinler: maks 3 (spec) + "tümünü gör".
          const TodayRoutinesSection(maxItems: 3),
          const SizedBox(height: LifeTokens.space6),
          // 3 · Alan nabzı — 5 domain tek kompakt şerit.
          Text(l10n.todaySectionPulse, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _DomainPulseStrip(
            segments: [
              (
                LifeDomain.health,
                '${health.dietKcal}',
                'kcal',
                () => context.push('/health'),
              ),
              (
                LifeDomain.finance,
                _signedTry(finance.dailyNet, currencySymbol),
                l10n.todayDomainFinance,
                () => context.push('/finance'),
              ),
              (
                LifeDomain.education,
                '${education.completedTasks}/${education.totalTasks}',
                l10n.todayDomainEducation,
                () => context.push('/education'),
              ),
              (
                LifeDomain.life,
                (alignment.score / 10).toStringAsFixed(1),
                l10n.todayDomainLife,
                () => context.push('/life-dashboard'),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space6),
          // 3.5 · Su — günün hidrasyon toplamı + tek dokunuş ekleme.
          // DEFTER L-014: hidrasyon ekranı ORPHAN'dı (hiç nav kaynağı yoktu),
          // bu yüzden onboarding'in ilk su logu ve L3'ün "su 500" kaydı
          // kullanıcıya hiçbir yerde görünmüyordu. Bu kart o verinin görünür
          // yüzeyi VE hidrasyon ekranının giriş kapısı.
          Text(l10n.todayHydrationTitle,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          const HydrationCard(),
          const SizedBox(height: LifeTokens.space6),
          // 4 · Hızlı giriş — önce doğal-dil çubuğu (v2 L3), altında çipler.
          Text(l10n.todaySectionQuickAdd, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          const CaptureBar(),
          const SizedBox(height: LifeTokens.space3),
          _quickChips(context),
          const SizedBox(height: LifeTokens.space6),
          // 5 · Günlük + arşiv.
          Text(l10n.todaySectionJournal, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _journal(context),
          const SizedBox(height: LifeTokens.space2),
          _archiveRow(context),
        ],
      ),
    );
  }

  // ── Turkish date label ────────────────────────────────────────────
  String _turkishDate(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final months = [
      l10n.todayMonthJanuary,
      l10n.todayMonthFebruary,
      l10n.todayMonthMarch,
      l10n.todayMonthApril,
      l10n.todayMonthMay,
      l10n.todayMonthJune,
      l10n.todayMonthJuly,
      l10n.todayMonthAugust,
      l10n.todayMonthSeptember,
      l10n.todayMonthOctober,
      l10n.todayMonthNovember,
      l10n.todayMonthDecember,
    ];
    final weekdays = [
      l10n.todayWeekdayMonday,
      l10n.todayWeekdayTuesday,
      l10n.todayWeekdayWednesday,
      l10n.todayWeekdayThursday,
      l10n.todayWeekdayFriday,
      l10n.todayWeekdaySaturday,
      l10n.todayWeekdaySunday,
    ];
    final month = months[date.month - 1];
    final weekday = weekdays[date.weekday - 1];
    return '${date.day} $month · $weekday';
  }

  String _signedTry(double value, String symbol) {
    final sign = value > 0 ? '+' : (value < 0 ? '-' : '');
    return '$sign$symbol${value.abs().round()}';
  }

  // ── Greeting ──────────────────────────────────────────────────────
  Widget _greeting(BuildContext context, {required int streakDays}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text('${_timeGreeting(context)}.', style: LifeType.hero(context)),
        ),
        if (streakDays > 0) ...[
          const SizedBox(width: LifeTokens.space3),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _streakChip(context, days: streakDays),
          ),
        ],
      ],
    );
  }

  String _timeGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return l10n.todayGreetingMorning;
    if (hour >= 12 && hour < 18) return l10n.todayGreetingAfternoon;
    if (hour >= 18 && hour < 22) return l10n.todayGreetingEvening;
    return l10n.todayGreetingNight;
  }

  Widget _streakChip(BuildContext context, {required int days}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: LifeTokens.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(AppLocalizations.of(context)!.todayStreakDays(days),
              style: LifeType.caption(context).copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  // ── Quick chips ───────────────────────────────────────────────────
  /// Hızlı çipler — her çip KENDİ giriş ekranına gider.
  ///
  /// ESKİ HATA (DEFTER L-020, 2026-07-25 canlı UI turu): altı çip de aynı
  /// `/quick-add`'e gidiyordu; tıklanan TÜR bilgisi hiç taşınmıyordu. O ekran
  /// "sabitlenmiş izleyici" listeliyor, yeni kullanıcıda hiç olmadığı için
  /// "Sabitlenmiş kategori yok" boş durumu geliyordu — üstelik sabitlemeye
  /// giden bir aksiyon da yoktu. Yani ana ekrandaki ALTI görünür buton, her
  /// yeni kullanıcı için çıkmaz sokaktı ("ölü buton yok" kuralının ihlali).
  ///
  /// Kural: çipin etiketi ne vaat ediyorsa hedefi onu vermeli.
  Widget _quickChips(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <(String, String)>[
      (l10n.todayQuickChipWeight, '/health/body-measurements'),
      (l10n.todayQuickChipMeal, '/today/health/diet'),
      (l10n.todayQuickChipTransaction, '/finance/quick-entry'),
      (l10n.todayQuickChipPomodoro, '/education/pomodoro'),
      (l10n.todayQuickChipMood, '/today/mood'),
      (l10n.todayQuickChipKm, '/assets'),
      // v2 E-bağla: /today/lifecenter, hizalama skorunu besleyen TEK manuel
      // giriş kanalıydı ve hiçbir yerden ulaşılamıyordu (skor kartı her yerde
      // görünüyor, besleyeni görünmüyordu).
      (l10n.todayQuickChipLifeCenter, '/today/lifecenter'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChipAtom(
                  label: item.$1,
                  onTap: () => context.push(item.$2),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Journal ───────────────────────────────────────────────────────
  Widget _journal(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: LifeTokens.line)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: TextField(
            controller: _journalCtrl,
            maxLines: null,
            minLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              hintText: AppLocalizations.of(context)!.todayJournalHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.6),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () => context.push('/ai-journal'),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome,
                        size: 14, color: LifeTokens.accent),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context)!.aiJournalSubmitButton,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifeTokens.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: _saveJournal,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  AppLocalizations.of(context)!.todayJournalSave,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.accent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _saveJournal() async {
    final text = _journalCtrl.text.trim();
    if (text.isEmpty) return;

    final firstLine = text.split('\n').first.trim();
    final title = firstLine.isEmpty
        ? AppLocalizations.of(context)!.todayJournalDefaultTitle
        : firstLine;

    // v2 L-067: buradaki `try/catch` ÖLÜ KODDU — `addEntry` hatayı içeride
    // yakalayıp `state.error`'a yazıyor, hiçbir zaman FIRLATMIYORDU. Yani
    // yazma başarısız olsa bile catch dalı hiç çalışmıyor, kullanıcı
    // "Kaydedildi" görüyor ve metni siliniyordu. (Aynı sınıfın
    // `life_dashboard` dışındaki ikinci vakası.) Artık yazmanın dönüş
    // değerine bakılır.
    final saved = await ref.read(journalProvider.notifier).addEntry(
          JournalEntry.create(
            date: DateTime.now(),
            title: title,
            content: text,
          ),
        );

    if (!mounted) return;
    if (!saved) {
      // Kullanıcının metni TEK NÜSHA — silme.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.lifeJournalSaveFailed),
          backgroundColor: LifeTokens.danger,
        ),
      );
      return;
    }

    _journalCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.todaySaved)),
    );
  }

  // ── Arşiv satırı (Brief B blok 5) ─────────────────────────────────
  Widget _archiveRow(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/settings/archive-center'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: LifeTokens.line)),
        ),
        child: Row(
          children: [
            Text(
              AppLocalizations.of(context)!.todayArchiveRow,
              style: LifeType.body(context)
                  .copyWith(fontSize: 13, color: LifeTokens.inkSecondary),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right,
                size: 16, color: LifeTokens.inkTertiary),
          ],
        ),
      ),
    );
  }
}

/// Brief B blok 3 — 5 domain TEK kompakt şerit: renkli üst çizgi + değer +
/// etiket; detay domain sayfasında. Eski 5 uzun satırın yerini alır.
class _DomainPulseStrip extends StatelessWidget {
  const _DomainPulseStrip({required this.segments});

  /// (domain, value, label, onTap)
  final List<(LifeDomain, String, String, VoidCallback)> segments;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            Expanded(
              child: InkWell(
                onTap: segments[i].$4,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: LifeTokens.domain(segments[i].$1),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        segments[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LifeType.numCaption(context)
                            .copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        segments[i].$3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LifeType.caption(context).copyWith(
                            fontSize: 9.5, color: LifeTokens.inkTertiary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i < segments.length - 1)
              Container(width: 1, height: 44, color: LifeTokens.line),
          ],
        ],
      ),
    );
  }
}
