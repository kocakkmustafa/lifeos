import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/today/widgets/memory_ask_section.dart';
import 'package:lifeos/features/today/widgets/today_priority_section.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/features/today/widgets/today_domain_panel.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

/// `/today` — the heart screen of LifeOS.
///
/// Approved V6: named domains and real modular records, then daily actions.
/// Providers and write paths are retained; no score or coaching hero.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _journalCtrl = TextEditingController();
  final _journalFocus = FocusNode();
  final _scrollCtrl = ScrollController();
  final _journalKey = GlobalKey();

  @override
  void dispose() {
    _journalCtrl.dispose();
    _journalFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final selected = ref.watch(selectedTodayDomainProvider);
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _turkishDate(context, date),
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'today'),
      child: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          TodayDomainHeader(onJournalFocus: _focusJournal),
          const SizedBox(height: 16),
          // "Anlat" kapısı ilk ekranda: ana giriş yolu bu ve FK7 widget'ı
          // mikrofonu yalnız çubuk kurulup görünür olduğunda başlatır (tembel
          // ListView'da ekranın altında kalan çubuk hiç kurulmuyordu).
          const CaptureBar(key: ValueKey('today-capture')),
          const SizedBox(height: 12),
          _quickChips(context),
          const SizedBox(height: 18),
          // LIFE-P0-04: onaylı fatura/randevu/garanti yoksa hiçbir şey çizmez.
          const TodayPrioritySection(),
          // LIFE-P0-05: onaylı kayıtlardan yerel sorgu; AI/ağ yok.
          const MemoryAskEntry(),
          TodayDomainPanel(date: date, onJournalFocus: _focusJournal),
          // Keep one stable sliver slot so changing domains cannot replace drafts.
          Column(
            children: [
              if (selected == LifeDomain.health) ...[
                if (!ref.watch(healthSyncProvider).connected) ...[
                  const HealthConnectCard(compact: true),
                  const SizedBox(height: 12),
                ],
                const CycleSection(),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.v6DailyFlow,
            style: LifeType.h2(context).copyWith(fontSize: 17),
          ),
          const SizedBox(height: 10),
          LifeGlass(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                  onPressed: () => context.push('/today/mood'),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.v6Mood),
                  ),
                ),
                const TodayRoutinesSection(maxItems: 3),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const DaySummaryCard(),
          const SizedBox(height: 22),
          Text(l10n.todaySectionJournal, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          LifeGlass(key: _journalKey, child: _journal(context)),
          const SizedBox(height: 10),
          _archiveRow(context),
          Wrap(
            spacing: 12,
            children: [
              if (watchAiAvailable(ref))
                TextButton(
                  onPressed: () => context.push('/brain/z-report'),
                  child: Text(l10n.settingsRowZReportTitle),
                ),
              TextButton(
                onPressed: () => context.push('/programs'),
                child: Text(l10n.settingsRowProgramsTitle),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _focusJournal() async {
    if (!_scrollCtrl.hasClients) return;
    if (AuroraSettings.still(context)) {
      _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
      await WidgetsBinding.instance.endOfFrame;
    } else {
      await _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: LifeTokens.motionBase,
        curve: Curves.easeOut,
      );
    }
    if (!mounted) return;
    final target = _journalKey.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: Duration.zero,
        alignment: .1,
      );
    }
    if (mounted) _journalFocus.requestFocus();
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
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: LifePalette.of(context).line),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: TextField(
            controller: _journalCtrl,
            focusNode: _journalFocus,
            maxLines: null,
            minLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              hintText: AppLocalizations.of(context)!.todayJournalHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.6),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 8,
          children: [
            if (watchAiAvailable(ref))
              InkWell(
                onTap: () => context.push('/ai-journal'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: LifePalette.of(context).accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context)!.aiJournalSubmitButton,
                        style: LifeType.body(context).copyWith(
                          fontSize: 13,
                          color: LifePalette.of(context).accent,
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
                    color: LifePalette.of(context).accent,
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
    final saved = await ref
        .read(journalProvider.notifier)
        .addEntry(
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
          content: Text(AppLocalizations.of(context)!.lifeJournalSaveFailed),
          backgroundColor: LifePalette.of(context).danger,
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
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          children: [
            Text(
              AppLocalizations.of(context)!.todayArchiveRow,
              style: LifeType.body(context).copyWith(
                fontSize: 13,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              size: 16,
              color: LifePalette.of(context).inkTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
