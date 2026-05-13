import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life-dashboard` — Claude Design V2.
///
/// Hero: vertical alignment scale (dot positioned on a 110px axis) +
/// big "8.2 / 10" score. Pill nav · alignment slider · today rituals ·
/// inline journal.
class LifeDashboardScreen extends ConsumerStatefulWidget {
  const LifeDashboardScreen({super.key});

  @override
  ConsumerState<LifeDashboardScreen> createState() =>
      _LifeDashboardScreenState();
}

class _LifeDashboardScreenState extends ConsumerState<LifeDashboardScreen> {
  int _pill = 0;
  double _alignmentToday = 0.8;
  final List<({String label, bool done})> _rituals = [
    (label: 'Sabah ritüeli (15 dk)', done: true),
    (label: 'Eşle 30 dk konuşma', done: true),
    (label: 'Telefonsuz akşam yemeği', done: false),
    (label: 'Şükran notu (3 madde)', done: false),
  ];
  final _journalCtrl = TextEditingController(
    text:
        'Sonbaharın gelmesi tuhaf bir sakinlik veriyor. Vizyon dokümanını hafta sonu tekrar açacağım.',
  );

  static const _pills = [
    'Bugün',
    'Hedefler',
    'Hizalama',
    'Karakter',
    'Vizyon',
  ];

  @override
  void dispose() {
    _journalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Yaşam',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'PSİKOLOG',
            body:
                '"Hedeflerinin %70\'i önümüzdeki 3 ayda. Rota netleşmiş gözüküyor."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              // Wire pill nav to deep routes (Life sub-screens).
              switch (i) {
                case 1:
                  context.push('/life/goals/new');
                case 2:
                  context.push('/life/quarterly-plan');
                case 3:
                  // Character — placeholder, no global route yet.
                  break;
                case 4:
                  // Vision — placeholder, no global route yet.
                  break;
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            'BUGÜN DEĞERLERİNLE NE KADAR HİZALIYDIN?',
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: LifeTokens.inkPrimary,
              inactiveTrackColor: LifeTokens.bgInset,
              thumbColor: LifeTokens.inkPrimary,
              overlayColor:
                  LifeTokens.inkPrimary.withValues(alpha: 0.1),
              trackHeight: 4,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 18),
            ),
            child: Slider(
              value: _alignmentToday,
              onChanged: (v) => setState(() => _alignmentToday = v),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '1 — uzaktım · 10 — tam hizada',
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifeTokens.inkTertiary,
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text('BUGÜNKÜ ALIŞKANLIKLAR', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (var i = 0; i < _rituals.length; i++)
            RitualCheckbox(
              label: _rituals[i].label,
              done: _rituals[i].done,
              showBottomBorder: i == _rituals.length - 1,
              onChanged: (v) => setState(() => _rituals[i] = (
                label: _rituals[i].label,
                done: v,
              )),
            ),
          const SizedBox(height: LifeTokens.space5),
          Text('BUGÜNKÜ JOURNAL', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _journal(context),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 36,
          child: _AlignmentAxis(value: 0.82, height: 110),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BU AY HİZALAMA',
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('8.2',
                      style:
                          LifeType.numLarge(context).copyWith(fontSize: 32)),
                  const SizedBox(width: 6),
                  Text(
                    '/ 10',
                    style: LifeType.numInline(context).copyWith(
                      color: LifeTokens.inkTertiary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '3 hedef aktif · 18 günlük seri',
                style:
                    LifeType.caption(context).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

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
              hintText: 'Bugün aklından neler geçiyor?',
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.6),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Kaydet →',
              style: LifeType.body(context).copyWith(
                fontSize: 13,
                color: LifeTokens.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AlignmentAxis extends StatelessWidget {
  final double value; // 0..1
  final double height;
  const _AlignmentAxis({required this.value, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: height,
      child: CustomPaint(
        painter: _AxisPainter(
          value: value.clamp(0.0, 1.0).toDouble(),
        ),
      ),
    );
  }
}

class _AxisPainter extends CustomPainter {
  final double value;
  _AxisPainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final track = Paint()
      ..color = LifeTokens.line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      track,
    );

    for (var i = 0; i < 5; i++) {
      final y = i * (size.height / 4);
      canvas.drawLine(
        Offset(centerX - 6, y),
        Offset(centerX + 6, y),
        track,
      );
    }

    // Dot — value=0 at top, value=1 at bottom (matches "0 = aligned"
    // semantics from the design where the dot sits high at 8.2).
    final dotY = (1 - value) * size.height;
    final dot = Paint()..color = LifeTokens.accent;
    canvas.drawCircle(Offset(centerX, dotY), 6, dot);
  }

  @override
  bool shouldRepaint(_AxisPainter old) => old.value != value;
}
