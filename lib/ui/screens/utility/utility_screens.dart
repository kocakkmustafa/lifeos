import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

// ─── /trackers — Custom user-defined trackers ────────────────────────────────
class TrackersScreen extends StatelessWidget {
  const TrackersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Tracker\'lar', breadcrumb: 'Bugün'),
          Expanded(
            child: ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s3),
                  child: AiLineCard(
                    message:
                        '"Kafein bugün 320 mg — sabah verimliliğin gibi yüksek tarafta."',
                  ),
                ),
                _TrackerRow(
                    label: 'Kafein', value: '320 mg', trend: const [180, 220, 240, 280, 300, 310, 320]),
                _TrackerRow(
                    label: 'Su', value: '6 / 8 bardak', trend: const [4, 5, 6, 7, 6, 7, 6]),
                _TrackerRow(
                    label: 'Meditasyon', value: '10 dk', trend: const [5, 8, 10, 0, 12, 10, 10]),
                _TrackerRow(
                    label: 'Ekran süresi', value: '6s 24d', trend: const [7, 6.5, 6, 7.2, 6.8, 6.4, 6.4]),
                _TrackerRow(
                    label: 'Sosyal saat', value: '1s 12d', trend: const [0.5, 1, 1.5, 0.8, 1.2, 1, 1.2]),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.s5),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Yeni tracker'),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackerRow extends StatelessWidget {
  final String label;
  final String value;
  final List<double> trend;
  const _TrackerRow(
      {required this.label, required this.value, required this.trend});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s5, vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 14, color: t.inkPrimary)),
                Text(value,
                    style:
                        AppTypography.mono(size: 12, color: t.inkTertiary)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 32,
              child: Sparkline(values: trend),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /archive — Calendar archive view ────────────────────────────────────────
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Arşiv', breadcrumb: 'İçgörü'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text('${_monthName(now.month)} ${now.year}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpace.s4),
                // Day-of-week header
                Row(
                  children: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
                      .map((d) => Expanded(
                            child: Center(
                              child: Text(d, style: TextStyle(fontSize: 11)),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpace.s2),
                // Calendar grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                  ),
                  itemCount:
                      daysInMonth + (monthStart.weekday - 1),
                  itemBuilder: (_, i) {
                    final offset = monthStart.weekday - 1;
                    if (i < offset) return const SizedBox.shrink();
                    final day = i - offset + 1;
                    final isToday = day == now.day;
                    return Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isToday ? t.accentSoft : t.bgElevated,
                        borderRadius: AppRadius.brSm,
                        border: isToday
                            ? Border.all(color: t.accent)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(day.toString(),
                              style: AppTypography.mono(
                                  size: 12, color: t.inkPrimary)),
                          const SizedBox(height: 2),
                          // Domain dots — random for demo
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: _dotsFor(day, t),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static List<Widget> _dotsFor(int day, LifeOsTheme t) {
    final colors = [t.health, t.finance, t.education, t.life, t.vehicle];
    final n = day % 4;
    return List.generate(
        n,
        (i) => Container(
              width: 3,
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: colors[i % colors.length],
                shape: BoxShape.circle,
              ),
            ));
  }

  static String _monthName(int m) {
    const names = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return names[m];
  }
}

// ─── /weekly — Weekly digest ─────────────────────────────────────────────────
class WeeklyDigestScreen extends StatelessWidget {
  const WeeklyDigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Haftalık özet', breadcrumb: 'İçgörü'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text('15 — 21 Nisan 2026',
                    style: AppTypography.label(color: t.inkTertiary)),
                Text('Bu hafta öne çıkanlar',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpace.s4),
                const AiLineCard(
                  message:
                      '"4 antrenman, 2 PR, 12 saat çalışma — disiplinin geçen haftadan +%18."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Sayılar'),
                const MetricRow(label: 'Antrenman', value: '4', sub: '+1 önceki haftaya'),
                const MetricRow(label: 'Pomodoro', value: '24', sub: '%85 verim'),
                const MetricRow(label: 'Sayfa', value: '142', sub: '20 sf/gün ort'),
                const MetricRow(label: 'Tasarruf', value: '₺3.420', sub: '+%12'),
                const MetricRow(label: 'Hizalama', value: '8.2 / 10'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Claude\'un notu'),
                const AiLineCard(
                  role: 'Mentor',
                  message:
                      '"Pazartesi sabahı odakların en yüksek. Pazartesi akşamları ise en stresli. Bu örüntüyü takvimine işle: zor görevler sabaha, sosyal ve toparlama akşama."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Gelecek hafta için'),
                const MetricRow(label: 'Hedef', value: '5 antrenman'),
                const MetricRow(label: 'Hedef', value: '15 saat çalışma'),
                const MetricRow(label: 'Hedef', value: 'Bütçeyi %5 daha iyileştir'),
                const SizedBox(height: AppSpace.s5),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('PNG olarak paylaş'),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /monthly — Monthly digest ───────────────────────────────────────────────
class MonthlyDigestScreen extends StatelessWidget {
  const MonthlyDigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Aylık özet', breadcrumb: 'İçgörü'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text('Nisan 2026',
                    style: AppTypography.label(color: t.inkTertiary)),
                Text('Ay biterken',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpace.s4),
                const AiLineCard(
                  message:
                      '"Sağlık ve eğitimde istikrar. Finansta tasarruf hedefin %92\'sinde. Yaşamda hizalama ortalaması 8.0."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Aylık sayılar'),
                const MetricRow(label: 'Antrenman', value: '17', sub: '4.25 / hafta'),
                const MetricRow(label: 'Pomodoro', value: '94'),
                const MetricRow(label: 'Sayfa', value: '614'),
                const MetricRow(label: 'Net değer', value: '+₺3.840', sub: '%1.55'),
                const MetricRow(label: 'Mood ort', value: '7.4 / 10'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Trendler'),
                const MetricRow(label: 'Uyku verimliliği', value: '%88', sub: '+3 önceki aya'),
                const MetricRow(label: 'Stres ortalaması', value: '14 / 40', sub: 'düşüş'),
                const MetricRow(label: 'Sosyal etkileşim', value: '23 saat'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /search — Cmd-K command palette ─────────────────────────────────────────
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _q = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final results = _query.isEmpty
        ? const <_SearchHit>[]
        : _SearchHit.demo
            .where((h) =>
                h.title.toLowerCase().contains(_query.toLowerCase()) ||
                h.subtitle.toLowerCase().contains(_query.toLowerCase()))
            .toList();
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: TextField(
                controller: _q,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(fontSize: 16, color: t.inkPrimary),
                decoration: InputDecoration(
                  hintText: 'Ekran, giriş, not, varlık ara…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Aramayı kapat',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            if (results.isEmpty && _query.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader('Hızlı aksiyonlar'),
                    _Action(
                        icon: Icons.add, label: 'Yeni işlem', shortcut: '⌘ E'),
                    _Action(
                        icon: Icons.fitness_center_outlined,
                        label: 'Antrenman başlat',
                        shortcut: '⌘ W'),
                    _Action(
                        icon: Icons.timer_outlined,
                        label: 'Pomodoro başlat',
                        shortcut: '⌘ P'),
                    _Action(
                        icon: Icons.mood_outlined,
                        label: 'Mood gir',
                        shortcut: '⌘ M'),
                  ],
                ),
              )
            else if (results.isEmpty)
              const EmptyState(
                  icon: Icons.search_off_outlined,
                  message: 'Sonuç bulunamadı.')
            else
              Expanded(
                child: ListView(
                  children: results
                      .map((r) => MetricRow(
                            label: r.title,
                            value: r.kind,
                            sub: r.subtitle,
                          ))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final String shortcut;
  const _Action({
    required this.icon,
    required this.label,
    required this.shortcut,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: t.inkSecondary),
          const SizedBox(width: AppSpace.s3),
          Expanded(child: Text(label, style: TextStyle(fontSize: 14))),
          Text(shortcut,
              style: AppTypography.mono(size: 11, color: t.inkTertiary)),
        ],
      ),
    );
  }
}

class _SearchHit {
  final String title;
  final String subtitle;
  final String kind;
  const _SearchHit({
    required this.title,
    required this.subtitle,
    required this.kind,
  });

  static const demo = [
    _SearchHit(title: 'Antrenman', subtitle: 'Push Day · A', kind: 'Ekran'),
    _SearchHit(title: 'Bütçe', subtitle: 'Bu ay · 8 kategori', kind: 'Ekran'),
    _SearchHit(title: 'Pomodoro', subtitle: 'Algoritmalar · 25 dk', kind: 'Aksiyon'),
    _SearchHit(title: 'AAPL', subtitle: '12 hisse · K/Z +%8.4', kind: 'Varlık'),
    _SearchHit(title: 'Atomic Habits', subtitle: 'Bölüm 11', kind: 'Kitap'),
  ];
}
