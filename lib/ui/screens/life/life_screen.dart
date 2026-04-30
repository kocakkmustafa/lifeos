import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/life-dashboard` — alignment vertical scale + tabs + günlük plan.
///
/// Alignment seed comes from latest `mood_entries` mood score (1-10).
/// User can still adjust the slider in the Hizalama tab — it's stored
/// in transient state and persisted via the journal modal.
class LifeScreen extends StatefulWidget {
  const LifeScreen({super.key});

  @override
  State<LifeScreen> createState() => _LifeScreenState();
}

class _LifeScreenState extends State<LifeScreen> {
  int _activeTab = 0;
  double _alignment = 8.2;
  String _aiLine =
      '"Hedeflerin %70 oranında önümüzdeki 3 ayda. Rota netleşmiş gözüküyor."';

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  void _hydrate() {
    final mood = _readList('mood_entries');
    if (mood.isEmpty) {
      _aiLine = '"Henüz mood kaydın yok. Hızlı ekle ile bugünü puanla."';
      return;
    }
    final last = mood.last;
    final score = (last['mood'] as num?)?.toDouble();
    if (score != null) {
      _alignment = score.clamp(1.0, 10.0);
    }
    if (_alignment >= 7) {
      _aiLine =
          '"Hizalama ${_alignment.toStringAsFixed(1)}/10 — günün dengeli."';
    } else {
      _aiLine =
          '"Hizalama ${_alignment.toStringAsFixed(1)}/10. Bugün ne çatıştı?"';
    }
  }

  static List<Map<String, dynamic>> _readList(String key) {
    final raw = HiveService.readBox(key);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static const _tabs = [
    'Bugün',
    'Hedefler',
    'Hizalama',
    'Karakter',
    'Vizyon'
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Yaşam', breadcrumb: 'Alanlar'),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s4),
                  child: Row(
                    children: [
                      // Vertical alignment scale
                      _AlignmentScale(value: _alignment),
                      const SizedBox(width: AppSpace.s5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hizalama',
                                style: AppTypography.label(
                                    color: t.inkTertiary)),
                            Text(_alignment.toStringAsFixed(1),
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(fontSize: 56)),
                            Text('/10 · bu ay',
                                style: AppTypography.mono(
                                    size: 13, color: t.inkTertiary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: AiLineCard(message: _aiLine),
                ),
                const SizedBox(height: AppSpace.s4),
                PillNav(
                  tabs: _tabs,
                  activeIndex: _activeTab,
                  onTap: (i) => setState(() => _activeTab = i),
                ),
                const SizedBox(height: AppSpace.s4),
                _buildTabContent(),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_activeTab) {
      case 0:
        return const _LifeTodayTimeline();
      case 1:
        return const _GoalsTab();
      case 2:
        return _AlignmentTab(
          alignment: _alignment,
          onChanged: (v) => setState(() => _alignment = v),
        );
      case 3:
        return const _CharacterTab();
      case 4:
        return const _VisionTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _AlignmentScale extends StatelessWidget {
  final double value;
  const _AlignmentScale({required this.value});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return SizedBox(
      width: 24,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 2, height: 140, color: t.line),
          Positioned(
            top: 140 - (value / 10 * 140) - 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: t.life,
                shape: BoxShape.circle,
                border: Border.all(color: t.bgPrimary, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LifeTodayTimeline extends StatelessWidget {
  const _LifeTodayTimeline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          TimelineRow(
            time: '07:00',
            title: 'Sabah meditasyon',
            meta: 'Headspace · 10 dk',
            domain: 'life',
            done: true,
          ),
          TimelineRow(
            time: '13:00',
            title: 'Şükran notu',
            meta: 'Bugün için 3 madde',
            domain: 'life',
            done: true,
          ),
          TimelineRow(
            time: '19:30',
            title: 'Hizalama check-in',
            meta: 'Değerler · gündelik puan',
            domain: 'life',
            planned: true,
          ),
          TimelineRow(
            time: '22:00',
            title: 'Akşam journal',
            meta: '10 dk yazma',
            domain: 'life',
            planned: true,
          ),
        ],
      ),
    );
  }
}

class _GoalsTab extends StatelessWidget {
  const _GoalsTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Aktif uzun vadeli hedefler'),
          _GoalLifeRow(
            title: 'Sağlık · 12 ay düzenli antrenman',
            progress: 0.62,
            deadline: 'Aralık 2026',
          ),
          _GoalLifeRow(
            title: 'Kariyer · senior teknik liderlik',
            progress: 0.34,
            deadline: 'Mart 2027',
          ),
          _GoalLifeRow(
            title: 'Finansal · 12 ay acil fon',
            progress: 0.67,
            deadline: 'Aralık 2026',
          ),
        ],
      ),
    );
  }
}

class _GoalLifeRow extends StatelessWidget {
  final String title;
  final double progress;
  final String deadline;
  const _GoalLifeRow({
    required this.title,
    required this.progress,
    required this.deadline,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text('Hedef: $deadline',
              style: AppTypography.mono(size: 11, color: t.inkTertiary)),
          const SizedBox(height: AppSpace.s2),
          ProgressLine(value: progress, color: t.life),
        ],
      ),
    );
  }
}

class _AlignmentTab extends StatelessWidget {
  final double alignment;
  final ValueChanged<double> onChanged;
  const _AlignmentTab(
      {required this.alignment, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bugün değerlerinle ne kadar hizalıydın?',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Text('1',
                  style: AppTypography.mono(size: 12, color: t.inkTertiary)),
              Expanded(
                child: Slider(
                  value: alignment,
                  min: 1,
                  max: 10,
                  divisions: 90,
                  label: alignment.toStringAsFixed(1),
                  onChanged: onChanged,
                ),
              ),
              Text('10',
                  style: AppTypography.mono(size: 12, color: t.inkTertiary)),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          TextField(
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Bugün hangi değerinle çatıştın? Bir cümle yeter.',
              border: OutlineInputBorder(borderRadius: AppRadius.brMd),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterTab extends StatelessWidget {
  const _CharacterTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Karakter haritası'),
          MetricRow(label: 'Disiplin', value: '8.2'),
          MetricRow(label: 'Cesaret', value: '7.5'),
          MetricRow(label: 'Empati', value: '8.8'),
          MetricRow(label: 'Sabır', value: '6.4'),
          MetricRow(label: 'Yaratıcılık', value: '7.9'),
        ],
      ),
    );
  }
}

class _VisionTab extends StatelessWidget {
  const _VisionTab();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: AiLineCard(
        message:
            '"30 yaşıma kadar; sağlam vücut, finansal özgürlük, derin ilişkiler ve yarattığım anlamlı şey."',
      ),
    );
  }
}
