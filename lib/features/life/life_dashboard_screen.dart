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
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: '+ Yaşam ekle',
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
        return _goalsList();
      case 2:
        return _alignmentSlider(context);
      case 3:
        return _characterList();
      case 4:
        return _visionList();
      case 0:
      default:
        return _todayContent(context);
    }
  }

  /// 0 — Bugün: hizalama slider + alışkanlık + journal.
  List<Widget> _todayContent(BuildContext context) {
    return [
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
      Text('BUGÜNKÜ ALIŞKANLIKLAR',
          style: LifeType.sectionLabel(context)),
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
    ];
  }

  /// 1 — Hedefler: aktif yaşam hedefleri.
  List<Widget> _goalsList() {
    return const [
      TimelineRow(
        time: '%80',
        title: 'Sağlıklı yaşam tarzı',
        detail: '4 alışkanlık aktif · streak 18 gün',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%55',
        title: 'Kariyer — Tech lead\'e geçiş',
        detail: 'Flutter mastery + mentor verme',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%40',
        title: 'İlişki — eşle haftalık 1 plan',
        detail: '3/4 hafta',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: '%12',
        title: 'Yeni dil — İspanyolca',
        detail: 'Daha yeni başladım',
        trailing: 'aktif',
        done: true,
      ),
      TimelineRow(
        time: 'TOPLAM',
        title: 'Bu çeyrek',
        detail: '4 hedef · ortalama %47',
        trailing: 'B-',
        showBottomBorder: true,
      ),
    ];
  }

  /// 2 — Hizalama: detaylı değer skalası.
  List<Widget> _alignmentSlider(BuildContext context) {
    return [
      Text('AYLIK HİZALAMA TRENDİ', style: LifeType.sectionLabel(context)),
      const SizedBox(height: LifeTokens.space3),
      const TimelineRow(time: 'Bu hafta', title: 'Ortalama', trailing: '8.2'),
      const TimelineRow(time: 'Geçen hafta', title: 'Ortalama', trailing: '7.6'),
      const TimelineRow(time: '2 hafta önce', title: 'Ortalama', trailing: '7.9'),
      const TimelineRow(
          time: '3 hafta önce', title: 'Ortalama', trailing: '6.8'),
      const TimelineRow(
        time: 'Aylık',
        title: 'Ortalama 7.6 · trend yükseliş',
        trailing: '↗',
        showBottomBorder: true,
      ),
    ];
  }

  /// 3 — Karakter: özellik panosu.
  List<Widget> _characterList() {
    return const [
      TimelineRow(time: '9.0', title: 'Sabır', detail: 'DCA disiplini · meditasyon serisi'),
      TimelineRow(
          time: '8.8', title: 'Disiplin', detail: 'Sabah 7 kalkış · habit %82'),
      TimelineRow(
          time: '6.5', title: 'Cesaret', detail: '4 ay statik · yeni adım yok ⚠️'),
      TimelineRow(
          time: '8.4', title: 'Şefkat', detail: 'Şükran journal "eş" %62'),
      TimelineRow(
          time: '7.8', title: 'Merak', detail: '14 kitap · 3 aktif kurs'),
      TimelineRow(
          time: '8.7',
          title: 'Bütünlük',
          detail: 'Söz tutma %91',
          showBottomBorder: true),
    ];
  }

  /// 4 — Vizyon: yıl bazlı vizyonlar.
  List<Widget> _visionList() {
    return const [
      TimelineRow(
        time: '1 yıl',
        title: '"Tech lead promosyonu + ilk yatırım turu"',
        detail: 'Son edit: 12 Şub',
      ),
      TimelineRow(
        time: '3 yıl',
        title: '"Kendi ürünümü pazara çıkardım"',
        detail: 'Son edit: 28 Oca',
      ),
      TimelineRow(
        time: '5 yıl',
        title: '"Pasif gelir aile bütçesini karşılıyor"',
        detail: 'Son edit: Ocak',
      ),
      TimelineRow(
        time: '10 yıl',
        title: '"Coğrafi özgürlük + 1 sosyal etki projesi"',
        detail: 'Son edit: Aralık',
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
                Text('Yaşam · Ekle',
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text('Hedef, şablon, araç — tümü tek menüde.',
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text('HEDEF & YÖNETİM',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.flag, 'Yeni hedef',
                    'SMART hedef oluştur', '/life/goals/new'),
                _sheetRow(ctx, Icons.calendar_month, 'Çeyreklik plan',
                    '12 hafta · vizyon → görev', '/life/quarterly-plan'),
                _sheetRow(ctx, Icons.task_alt, 'Alışkanlıklar',
                    'Takip + ilerleme', '/life/habits'),

                const SizedBox(height: LifeTokens.space5),
                Text('YAŞAM ŞABLONLARI',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.check_circle_outline,
                    'Alışkanlık çerçeveleri',
                    'Atomic Habits, 75 Hard, Tiny Habits',
                    '/templates/library/habit'),
                _sheetRow(ctx, Icons.self_improvement,
                    'Meditasyon programları',
                    'Mindfulness, Vipassana, Loving-Kindness',
                    '/templates/library/meditation'),
                _sheetRow(ctx, Icons.air, 'Nefes egzersizleri',
                    'Box, 4-7-8, Wim Hof, Coherent',
                    '/templates/library/breathing'),
                _sheetRow(ctx, Icons.menu_book, 'Şükran & journal',
                    'Şükran, Stoik, Morning Pages',
                    '/templates/library/gratitude'),
                _sheetRow(ctx, Icons.flag_outlined,
                    'Hedef çerçeveleri',
                    'SMART, OKR, BHAG, Whole Life',
                    '/templates/library/goal'),

                const SizedBox(height: LifeTokens.space5),
                Text('YAŞAM ARAÇLARI',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.layers, 'Projeler',
                    'Aktif çeyrek projeler', '/life/project'),
                _sheetRow(ctx, Icons.person_outline, 'Karakter çiftliği',
                    '6 özellik · uzun-vade alışkanlık', '/life/character'),
                _sheetRow(ctx, Icons.visibility, 'Vizyon defteri',
                    '1/3/5/10 yıl hayalleri', '/life/vision'),
                _sheetRow(ctx, Icons.calculate_outlined,
                    'Özgürlük simülatörü',
                    'Pasif gelir vs gider runway', '/life/freedom'),
                _sheetRow(ctx, Icons.edit_note, 'Yaşam günlüğü',
                    'Anlık his + günlük yansıma',
                    '/life/lifestyle-journal'),
                _sheetRow(ctx, Icons.spa, 'Nefes egzersizleri',
                    'Pratik ekranı', '/life/breathing'),
                _sheetRow(ctx, Icons.favorite_outline, 'Şükran günlüğü',
                    '3 madde · akşam ritüeli', '/life/gratitude'),
                _sheetRow(ctx, Icons.bedtime, 'Meditasyon programları',
                    '6 program · 7-30 gün', '/life/meditation',
                    isLast: true),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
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
