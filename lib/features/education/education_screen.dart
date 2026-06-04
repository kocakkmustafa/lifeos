import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education` — Claude Design V2 (REFACTORED).
///
/// Pill nav sayfa değiştirmez — alt liste değişir. Kurslar/Kitaplar
/// içeride listelenir, Pomodoro/Plan/Değerlendirme için de detay
/// liste gösterilir. Tüm şablon + araç hub'ları tek "+ Görev / Şablon"
/// bottom sheet'in arkasında.
class EducationScreen extends ConsumerStatefulWidget {
  const EducationScreen({super.key});

  @override
  ConsumerState<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends ConsumerState<EducationScreen> {
  int _pill = 0;

  /// Display-only nav labels; selection is index-driven (`_pill`), so these
  /// are localized at build time without affecting any state comparison.
  List<String> _pillLabels(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.educationPillToday,
      l10n.educationPillCourses,
      l10n.educationPillBooks,
      l10n.educationPillPomodoro,
      l10n.educationPillPlan,
      l10n.educationPillReview,
    ];
  }

  static const _weekDays = [
    ('Pzt', '2s 30d', false),
    ('Sal', '1s 50d', false),
    ('Çar', '2s 10d', false),
    ('Per', '1s 20d', true),
    ('Cum', '—', false),
    ('Cmt', '—', false),
    ('Paz', '—', false),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationAreaTitle,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'MENTOR',
            body:
                '"Pomodoro verimliliğin sabah 09–11 arası %40 daha yüksek. Matematik o saate kayar mı?"',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pillLabels(context),
            selectedIndex: _pill,
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: AppLocalizations.of(context)!.educationAddTaskTemplateChip,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Pill-driven içerik
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent(BuildContext context) {
    switch (_pill) {
      case 1:
        return _coursesList();
      case 2:
        return _booksList();
      case 3:
        return _pomodoroList();
      case 4:
        return _planList();
      case 5:
        return _reviewList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  /// 0 — Bugün: günlük çalışma akışı.
  List<Widget> _todayTimeline() {
    return const [
      TimelineRow(
        time: '09:00',
        title: 'Matematik · Lineer Cebir',
        detail: 'Bölüm 4 · Vektör uzayları',
        trailing: '▶ Başlat',
        trailingColor: LifeTokens.accent,
      ),
      TimelineRow(
        time: '10:30',
        title: 'İngilizce · Listening — bekliyor',
        detail: 'Podcast B2 · 25 dk',
        trailing: '25 dk',
        dim: true,
      ),
      TimelineRow(
        time: '14:00',
        title: 'Pomodoro · Algoritmalar — planlanmış',
        detail: 'Coursera · DSA hafta 3',
        trailing: '25 dk',
        dim: true,
      ),
      TimelineRow(
        time: '16:00',
        title: '"Atomic Habits" — bekliyor',
        detail: 'Bölüm 12 · 30 sayfa',
        trailing: '30 sf',
        dim: true,
      ),
      TimelineRow(
        time: '21:00',
        title: 'Tekrar · FSRS — 14 kart',
        detail: 'Anki destesi · İngilizce kelimeler',
        trailing: '14 kart',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }

  /// 1 — Kurslar: aktif kurslar + ilerleme.
  List<Widget> _coursesList() {
    return const [
      TimelineRow(
        time: '%65',
        title: 'Coursera — Lineer Cebir',
        detail: 'Hafta 4/6 · 5 ödev · ETA 14 gün',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%30',
        title: 'Udemy — Flutter Advanced',
        detail: 'Bölüm 4/12 · son giriş 2 gün önce',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%85',
        title: 'edX — Algoritmalar',
        detail: 'Hafta 8/10 · ETA 6 gün',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%12',
        title: 'Khan Academy — Olasılık',
        detail: 'Yeni başladım',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: 'TOPLAM',
        title: 'Bu çeyrek',
        detail: '4 kurs · 12 saat/hafta',
        trailing: '48 saat',
        showBottomBorder: true,
      ),
    ];
  }

  /// 2 — Kitaplar: aktif okuma listesi.
  List<Widget> _booksList() {
    return const [
      TimelineRow(
        time: '%72',
        title: '"Atomic Habits" — James Clear',
        detail: 'Bölüm 12/16 · son okuma dün',
        trailing: 'okuyor',
        done: true,
      ),
      TimelineRow(
        time: '%34',
        title: '"Deep Work" — Cal Newport',
        detail: 'Bölüm 3/8',
        trailing: 'okuyor',
        done: true,
      ),
      TimelineRow(
        time: '%0',
        title: '"Sapiens" — Yuval Harari',
        detail: 'Bekleme listesinde',
        trailing: 'sıradaki',
        dim: true,
      ),
      TimelineRow(
        time: 'Yıl',
        title: 'Bu yıl bitirilen',
        detail: '8 kitap',
        trailing: '8/15',
      ),
      TimelineRow(
        time: 'Hafta',
        title: 'Ortalama hız',
        detail: '8 sayfa/gün',
        trailing: '+12%',
        showBottomBorder: true,
      ),
    ];
  }

  /// 3 — Pomodoro: bugünkü ve haftalık seans özeti.
  List<Widget> _pomodoroList() {
    return const [
      TimelineRow(
        time: '09:00',
        title: 'Lineer Cebir',
        detail: '4 pomodoro · 100 dk odak',
        trailing: '✓',
        done: true,
      ),
      TimelineRow(
        time: '11:00',
        title: 'Flutter pratik',
        detail: '2 pomodoro',
        trailing: '✓',
        done: true,
      ),
      TimelineRow(
        time: '14:00',
        title: 'DSA — planlanmış',
        detail: '4 pomodoro',
        trailing: '100 dk',
        dim: true,
      ),
      TimelineRow(
        time: 'Bugün',
        title: 'Toplam',
        detail: '6 pomodoro · 150 dk',
        trailing: '%75',
      ),
      TimelineRow(
        time: 'Hafta',
        title: 'Toplam',
        detail: '24 pomodoro · 10 saat',
        trailing: '+12%',
        showBottomBorder: true,
      ),
    ];
  }

  /// 4 — Plan: haftalık ders planı.
  List<Widget> _planList() {
    return const [
      TimelineRow(
        time: 'Pzt',
        title: 'Matematik 3h · Flutter 1h',
        detail: '4 saat planlandı',
        trailing: '4h',
      ),
      TimelineRow(
        time: 'Sal',
        title: 'İngilizce 2h · DSA 2h',
        detail: '4 saat',
        trailing: '4h',
      ),
      TimelineRow(
        time: 'Çar',
        title: 'Matematik 2h · Kitap 1h',
        detail: '3 saat',
        trailing: '3h',
      ),
      TimelineRow(
        time: 'Per',
        title: 'Flutter 2h · DSA 1h',
        detail: '3 saat · bugün',
        trailing: '3h',
        done: true,
      ),
      TimelineRow(
        time: 'Cum',
        title: 'Tekrar günü',
        detail: '2 saat · FSRS + kitap',
        trailing: '2h',
        dim: true,
      ),
      TimelineRow(
        time: 'TOPLAM',
        title: 'Bu hafta',
        detail: '16 saat planlandı · 12s 20d tamamlandı',
        trailing: '%77',
        showBottomBorder: true,
      ),
    ];
  }

  /// 5 — Değerlendirme: bu hafta ROI ve flow durumu.
  List<Widget> _reviewList() {
    return const [
      TimelineRow(
        time: 'En verimli',
        title: 'Sabah 09–11',
        detail: 'Pomodoro tamamlanma %92',
        trailing: '⭐',
      ),
      TimelineRow(
        time: 'Düşük verim',
        title: 'Akşam 21+',
        detail: 'Tamamlanma %48 · uykulu',
        trailing: '⚠️',
      ),
      TimelineRow(
        time: 'Top 1',
        title: 'Matematik · Lineer Cebir',
        detail: '5 saat · %95 odak',
        trailing: 'A',
      ),
      TimelineRow(
        time: 'Top 2',
        title: 'Flutter Advanced',
        detail: '4 saat · %88 odak',
        trailing: 'A',
      ),
      TimelineRow(
        time: 'Önerilen',
        title: 'İngilizce listening saatini sabaha çek',
        detail: 'AI önerisi',
        trailing: '→',
        showBottomBorder: true,
      ),
    ];
  }

  // ════════════════════════════════════════════════════════════════════
  // Tek buton bottom sheet
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifeTokens.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.educationHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(AppLocalizations.of(context)!.educationHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text(AppLocalizations.of(context)!.educationSectionQuickAdd,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.task_alt_outlined, AppLocalizations.of(context)!.educationHubNewTaskTitle,
                    AppLocalizations.of(context)!.educationHubNewTaskSub, '/education/courses'),
                _sheetRow(ctx, Icons.menu_book_outlined, AppLocalizations.of(context)!.educationHubNewBookTitle,
                    AppLocalizations.of(context)!.educationHubNewBookSub, '/education/books'),

                const SizedBox(height: LifeTokens.space5),
                Text(AppLocalizations.of(context)!.educationSectionStudyTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.timer, AppLocalizations.of(context)!.educationHubPomodoroVariantsTitle,
                    AppLocalizations.of(context)!.educationHubPomodoroVariantsSub,
                    '/templates/library/pomodoro'),
                _sheetRow(ctx, Icons.psychology_alt, AppLocalizations.of(context)!.educationHubStudyTechniquesTitle,
                    AppLocalizations.of(context)!.educationHubStudyTechniquesSub,
                    '/templates/library/study'),

                const SizedBox(height: LifeTokens.space5),
                Text(AppLocalizations.of(context)!.educationSectionAdvancedTools,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.event_note, AppLocalizations.of(context)!.educationHubWeeklyPlanningTitle,
                    AppLocalizations.of(context)!.educationHubWeeklyPlanningSub, '/education/weekly-plan'),
                _sheetRow(ctx, Icons.fact_check_outlined,
                    AppLocalizations.of(context)!.educationHubWeeklyReviewTitle,
                    AppLocalizations.of(context)!.educationHubWeeklyReviewSub,
                    '/education/weekly-review'),
                _sheetRow(ctx, Icons.repeat, AppLocalizations.of(context)!.educationHubRoutineTemplatesTitle,
                    AppLocalizations.of(context)!.educationHubRoutineTemplatesSub, '/education/routines'),
                _sheetRow(ctx, Icons.history, AppLocalizations.of(context)!.educationHubHistoryTitle,
                    AppLocalizations.of(context)!.educationHubHistorySub,
                    '/education/history', isLast: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(BuildContext context, IconData icon, String title,
      String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifeTokens.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.educationHeroThisWeek, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('12s 20d',
                style: LifeType.hero(context).copyWith(fontSize: 32)),
            const SizedBox(width: 10),
            Text(
              AppLocalizations.of(context)!.educationHeroStudyLabel,
              style: LifeType.aiVoice(context).copyWith(
                  fontSize: 18, color: LifeTokens.inkTertiary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '15 saatlik haftalık hedefe 2s 40d kaldı · 4 kurs aktif',
          style: LifeType.caption(context).copyWith(fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < _weekDays.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == _weekDays.length - 1 ? 0 : 6,
                  ),
                  child: _DayPill(
                    day: _weekDays[i].$1,
                    value: _weekDays[i].$2,
                    active: _weekDays[i].$3,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  final String day;
  final String value;
  final bool active;
  const _DayPill(
      {required this.day, required this.value, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: active ? LifeTokens.inkPrimary : LifeTokens.bgPrimary,
        border: Border.all(
          color: active ? LifeTokens.inkPrimary : LifeTokens.line,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active ? LifeTokens.bgPrimary : LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active ? LifeTokens.bgPrimary : LifeTokens.inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
