import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/screens/quick_add/quick_add_sheet.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/today` — the daily notebook. Greeting, AI sentence, rituals, five domain
/// rows, quick chips, mood slider, journal, optional Z-Raporu CTA.
///
/// State (mood, rituals, journal) persists per-day to encrypted Hive under
/// `today_state_<YYYY-MM-DD>` so a relaunch on the same day restores the page.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  double _mood = 7;
  final TextEditingController _journal = TextEditingController();
  List<bool> _rituals = [false, false, false, false];
  int _streak = 0;
  String _aiSentence = _seedInsight();

  static String _seedInsight() {
    final hour = DateTime.now().hour;
    if (hour < 11) {
      return '"Sabaha temiz başla. İlk 25 dakika için bir niyet yaz."';
    }
    if (hour < 17) {
      return '"Öğleye doğru kısa bir yürüyüş + su, odağı sıfırlar."';
    }
    if (hour < 21) {
      return '"Günü kapatmadan bir şükran ve bir öğrenme not et."';
    }
    return '"Yatmadan önce ekrandan uzaklaş. Yarına 1 niyet bırak."';
  }

  static String _dayKey() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  static String _stateKey() => 'today_state_${_dayKey()}';
  static const String _streakKey = 'today_streak';

  @override
  void initState() {
    super.initState();
    _restore();
    _refreshInsight();
  }

  Future<void> _refreshInsight() async {
    // Build a tiny context from local Hive — we never send raw entries to
    // Gemini, only counts. Falls back silently to the seed insight when
    // Gemini is unconfigured or offline.
    final logs = <Map<String, dynamic>>[
      {'label': 'mood', 'value': _mood, 'unit': 'point'},
      {
        'label': 'rituals_done',
        'value': _rituals.where((r) => r).length,
        'unit': 'count',
      },
      {'label': 'streak', 'value': _streak, 'unit': 'day'},
    ];
    final workouts = HiveService.readBox('workout_sessions');
    final pomos = HiveService.readBox('pomodoro_sessions');
    if (workouts is List) {
      logs.add({'label': 'workouts_total', 'value': workouts.length, 'unit': 'session'});
    }
    if (pomos is List) {
      logs.add({'label': 'pomodoros_total', 'value': pomos.length, 'unit': 'session'});
    }

    try {
      final insight = await GeminiService.generateDailyInsight(logs, const {});
      if (!mounted) return;
      // Reject obvious English fallbacks from the service's own catch path.
      const fallbacks = {
        'Keep going! You\'re doing great.',
        'Stay consistent!',
        'Focus on your goals today!',
      };
      if (fallbacks.contains(insight.trim())) return;
      setState(() => _aiSentence = '"${insight.trim()}"');
    } catch (_) {
      // Stay with seed insight.
    }
  }

  void _restore() {
    final raw = HiveService.readBox(_stateKey());
    if (raw is Map) {
      setState(() {
        _mood = (raw['mood'] as num?)?.toDouble() ?? 7;
        _journal.text = (raw['journal'] as String?) ?? '';
        final rt = raw['rituals'];
        if (rt is List) {
          _rituals = rt.map((e) => e == true).toList();
          if (_rituals.length < 4) {
            _rituals = [..._rituals, ...List.filled(4 - _rituals.length, false)];
          }
        }
      });
    }
    final streakRaw = HiveService.readBox(_streakKey);
    if (streakRaw is int) {
      setState(() => _streak = streakRaw);
    }
  }

  void _persist() {
    HiveService.writeBox(_stateKey(), {
      'mood': _mood,
      'journal': _journal.text,
      'rituals': _rituals,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  void dispose() {
    _persist();
    _journal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final now = DateTime.now();
    final greeting = _greeting(now.hour);
    final isEvening = now.hour >= 20;

    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(
            title: 'Bugün',
            sync: SyncState.synced,
            actions: [
              _IconAction(
                  icon: Icons.search,
                  onTap: () => context.go('/search')),
              _IconAction(
                  icon: Icons.add,
                  onTap: () => QuickAddSheet.show(context)),
              _IconAction(
                  icon: Icons.psychology_outlined,
                  onTap: () => context.go('/ai-companion')),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s5),
                // Greeting
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$greeting, Kaan.',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium!
                                .copyWith(fontSize: 28, height: 1.1),
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            _formatDate(now),
                            style: AppTypography.label(color: t.inkTertiary),
                          ),
                        ],
                      ),
                    ),
                    _StreakBadge(days: _streak > 0 ? _streak : 12),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                // AI sentence of the day
                AiLineCard(message: _aiSentence),
                const SizedBox(height: AppSpace.s5),
                // Rituals
                const SectionHeader('Bugünün ritüelleri'),
                ...List.generate(_ritualLabels.length, (i) {
                  return RitualCheckbox(
                    title: _ritualLabels[i],
                    subtitle: _ritualSubtitles[i],
                    done: _rituals[i],
                    onTap: () {
                      setState(() => _rituals[i] = !_rituals[i]);
                      _persist();
                    },
                  );
                }),
                const SizedBox(height: AppSpace.s5),
                // Five domain rows (one-line each)
                const SectionHeader('Alanlar'),
                ..._domainRows.map(
                  (r) => _DomainOneLine(
                    label: r.label,
                    summary: r.summary,
                    domain: r.domain,
                    pending: r.pending,
                    onTap: () => context.go(r.route),
                  ),
                ),
                const SizedBox(height: AppSpace.s5),
                // Quick entry chips
                const SectionHeader('Hızlı ekle'),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: const [
                    AppChip(label: '+ kilo', icon: Icons.monitor_weight_outlined),
                    AppChip(label: '+ öğün', icon: Icons.restaurant_outlined),
                    AppChip(label: '+ işlem', icon: Icons.receipt_outlined),
                    AppChip(label: '+ pomodoro', icon: Icons.timer_outlined),
                    AppChip(label: '+ ruh hali', icon: Icons.mood_outlined),
                    AppChip(label: '+ km', icon: Icons.directions_car_outlined),
                  ],
                ),
                const SizedBox(height: AppSpace.s5),
                // Mood slider
                const SectionHeader('Bugün nasıl hissediyorsun?'),
                Row(
                  children: [
                    Text('1', style: AppTypography.mono(size: 12, color: t.inkTertiary)),
                    Expanded(
                      child: Slider(
                        value: _mood,
                        min: 1,
                        max: 10,
                        divisions: 9,
                        label: _mood.round().toString(),
                        onChanged: (v) => setState(() => _mood = v),
                        onChangeEnd: (_) => _persist(),
                      ),
                    ),
                    Text('10', style: AppTypography.mono(size: 12, color: t.inkTertiary)),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                // Journal
                const SectionHeader('Günlük'),
                Container(
                  decoration: BoxDecoration(
                    color: t.bgElevated,
                    borderRadius: AppRadius.brMd,
                  ),
                  padding: const EdgeInsets.all(AppSpace.s3),
                  child: TextField(
                    controller: _journal,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Bugün aklından neler geçiyor?',
                      border: InputBorder.none,
                    ),
                    onChanged: (_) => _persist(),
                  ),
                ),
                const SizedBox(height: AppSpace.s2),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: () {}, child: const Text('Kaydet')),
                ),
                if (isEvening) ...[
                  const SizedBox(height: AppSpace.s5),
                  const AiLineCard(
                    role: 'Z-Raporu',
                    message: 'Bugünü 5 dakika anlat. Verileri kendi başıma çıkarayım.',
                  ),
                  const SizedBox(height: AppSpace.s2),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.mic_outlined),
                      onPressed: () => context.go('/z-raporu'),
                      label: const Text('Z-Raporunu başlat'),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 6) return 'İyi geceler';
    if (hour < 12) return 'Günaydın';
    if (hour < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  String _formatDate(DateTime d) {
    const months = [
      '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return '${days[d.weekday - 1]} · ${d.day} ${months[d.month]}';
  }
}

class _StreakBadge extends StatelessWidget {
  final int days;
  const _StreakBadge({required this.days});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s3, vertical: 6),
      decoration: BoxDecoration(
        color: t.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: t.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$days gün',
            style: AppTypography.mono(
                size: 12, weight: FontWeight.w500, color: t.accent),
          ),
        ],
      ),
    );
  }
}

class _DomainOneLine extends StatelessWidget {
  final String label;
  final String summary;
  final String domain;
  final bool pending;
  final VoidCallback? onTap;
  const _DomainOneLine({
    required this.label,
    required this.summary,
    required this.domain,
    required this.pending,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                label.toUpperCase(),
                style: AppTypography.label(color: t.inkTertiary),
              ),
            ),
            Expanded(
              child: Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.mono(size: 13, color: t.inkPrimary),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            if (pending)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: t.domainColor(domain),
                  shape: BoxShape.circle,
                ),
              )
            else
              const SizedBox(width: 6),
            const SizedBox(width: AppSpace.s2),
            Icon(Icons.arrow_forward_ios, size: 12, color: t.inkTertiary),
          ],
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.full),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

const _ritualLabels = [
  'Sabah supplement',
  '20 dk yürüyüş',
  '7 sayfa kitap',
  'Akşam meditasyon',
];
const _ritualSubtitles = [
  '3 hap · 5 dk',
  'Hafif kardiyo · 20 dk',
  'Atomic Habits',
  'Headspace · 10 dk',
];

class _DomainRow {
  final String label;
  final String summary;
  final String domain;
  final String route;
  final bool pending;
  const _DomainRow({
    required this.label,
    required this.summary,
    required this.domain,
    required this.route,
    this.pending = false,
  });
}

const _domainRows = [
  _DomainRow(
    label: 'Sağlık',
    summary: '7.240 adım  ·  1.890 kcal  ·  uyku 7s 12d',
    domain: 'health',
    route: '/health',
    pending: true,
  ),
  _DomainRow(
    label: 'Finans',
    summary: '+₺420 bugün  ·  bütçe %68',
    domain: 'finance',
    route: '/finance',
  ),
  _DomainRow(
    label: 'Eğitim',
    summary: '1 pomodoro  ·  2 görev bekliyor',
    domain: 'education',
    route: '/education',
    pending: true,
  ),
  _DomainRow(
    label: 'Yaşam',
    summary: 'hizalama 8/10',
    domain: 'life',
    route: '/life-dashboard',
  ),
  _DomainRow(
    label: 'Araç',
    summary: '92.400 km  ·  servis 3 hafta sonra',
    domain: 'vehicle',
    route: '/vehicle',
  ),
];
