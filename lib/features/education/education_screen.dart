import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/education` — Claude Design V2.
///
/// Hero: large "12s 20d" hours-this-week serif + 7-day pill grid.
/// Pill nav · saatlik timeline · "+ Görev ekle" CTA.
class EducationScreen extends ConsumerStatefulWidget {
  const EducationScreen({super.key});

  @override
  ConsumerState<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends ConsumerState<EducationScreen> {
  int _pill = 0;
  static const _pills = [
    'Bugün',
    'Kurslar',
    'Kitaplar',
    'Pomodoro',
    'Plan',
    'Değerlendirme',
  ];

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
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Eğitim',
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
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              // Wire pill nav to deep routes (Education sub-screens).
              switch (i) {
                case 1:
                  context.push('/education/courses');
                case 2:
                  context.push('/education/books');
                case 3:
                  context.push('/education/pomodoro');
                case 4:
                  context.push('/education/quarterly-plan');
                case 5:
                  context.push('/education/analytics');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._timeline(),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: '+ Görev ekle',
              accent: true,
              leading: Icons.add,
              onTap: () => context.push('/education'),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text('ÇALIŞMA ŞABLONLARI', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Pomodoro varyantları',
              'Klasik 25/5, 52/17, 90 dk · 5 farklı',
              '/templates/library/pomodoro'),
          _hubRow(context, 'Çalışma teknikleri',
              'Spaced rep, Active recall, Feynman',
              '/templates/library/study'),
          _hubRow(context, 'Tüm şablonlar', 'Detaylı kütüphane',
              '/templates/library'),
          const SizedBox(height: LifeTokens.space5),
          Text('GELİŞMİŞ ARAÇLAR', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Haftalık planlama',
              '12 saat dağılımı, hedef → görev', '/education/weekly-plan'),
          _hubRow(context, 'Haftalık değerlendirme',
              'Saat, oturum, ROI özetleri', '/education/weekly-review'),
          _hubRow(context, 'Rutin şablonları',
              'Sabah çalışma blokları, repeat', '/education/routines'),
          _hubRow(context, 'Geçmiş',
              'Tüm tamamlanmış görevler, kurslar', '/education/history',
              isLast: true),
        ],
      ),
    );
  }

  Widget _hubRow(BuildContext context, String title, String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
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
        Text('BU HAFTA', style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('12s 20d', style: LifeType.hero(context).copyWith(fontSize: 32)),
            const SizedBox(width: 10),
            Text(
              'çalışma',
              style: LifeType.aiVoice(context)
                  .copyWith(fontSize: 18, color: LifeTokens.inkTertiary),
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

  List<Widget> _timeline() {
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
}

class _DayPill extends StatelessWidget {
  final String day;
  final String value;
  final bool active;
  const _DayPill({required this.day, required this.value, required this.active});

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
