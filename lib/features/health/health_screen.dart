import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health` — Claude Design V2 (REFACTORED).
///
/// Pill nav artık sayfa değiştirmiyor — sadece alttaki LİSTE içeriği değişir.
/// Stres/Ölçüm pill'lerinde girdi formu gösterilir, diğerleri salt-okunur
/// timeline. Tüm hub'lar (Şablon Kütüphanesi + Yönetim Merkezi) tek bir
/// "Rutin Ekle / Düzenle" bottom sheet'in arkasına gizlendi.
class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  int _pill = 0;
  static const _pills = [
    'Bugün',
    'Antrenman',
    'Beslenme',
    'Uyku',
    'Stres',
    'İlaç',
    'Ölçüm',
    'Kan tahlili',
  ];

  // Stres + Ölçüm pill'lerinde basit girdi state'i.
  double _stressLevel = 4.0;
  final _measurementController = TextEditingController();
  String _measurementType = 'Kilo (kg)';

  @override
  void dispose() {
    _measurementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Sağlık',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'KOÇ',
            body: '"Bugün iyi durumdasın. HRV 58 ms, dünden +6."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) {
              // Pill nav sadece alt listeyi değiştirir — sayfa değişmez.
              setState(() => _pill = i);
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          // Ana CTA — tek buton tüm şablon/yönetim/log akışlarına erişim sağlar.
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: '+ Rutin / log ekle',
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
  // Pill-driven content — sayfa değişmeden alt timeline değişir.
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent(BuildContext context) {
    switch (_pill) {
      case 1:
        return _workoutList();
      case 2:
        return _nutritionList();
      case 3:
        return _sleepList();
      case 4:
        return _stressInput(context);
      case 5:
        return _medicationList();
      case 6:
        return _measurementInput(context);
      case 7:
        return _bloodworkList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  /// 0 — Bugün: tüm domain'lerin günlük özeti.
  List<Widget> _todayTimeline() {
    return const [
      TimelineRow(
        time: '06:30',
        title: 'Uyku bitti',
        detail: 'Verim %88 · derin 1s 42d · REM 1s 10d',
        trailing: '7s 12d',
      ),
      TimelineRow(
        time: '07:15',
        title: 'Sabah supplement\'ları',
        detail: 'D3, magnezyum, omega-3',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '08:00',
        title: 'Kahvaltı',
        detail: 'Yulaf, yumurta, meyve',
        trailing: '+680 kcal',
      ),
      TimelineRow(
        time: '12:30',
        title: 'Öğle yemeği',
        detail: 'Tavuk, bulgur, salata',
        trailing: '+540 kcal',
      ),
      TimelineRow(
        time: '14:00',
        title: 'Yürüyüş',
        detail: '2.1 km · 1.840 adım',
        trailing: '30 dk',
      ),
      TimelineRow(
        time: '17:00',
        title: 'Antrenman — planlanmış',
        detail: 'Upper body · 45 dk',
        trailing: '17:00',
        dim: true,
      ),
      TimelineRow(
        time: '22:00',
        title: 'Akşam ilaç — planlanmış',
        trailing: '—',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }

  /// 1 — Antrenman: bugünkü antrenman detayı + tamamlananlar.
  List<Widget> _workoutList() {
    return const [
      TimelineRow(
        time: '14:00',
        title: 'Yürüyüş',
        detail: '2.1 km · 1.840 adım · 6.2 km/h',
        trailing: '30 dk',
        done: true,
      ),
      TimelineRow(
        time: '17:00',
        title: 'Upper body — planlanmış',
        detail: 'Bench press 4×8 · Pull-up 4×6 · OHP 3×10',
        trailing: '45 dk',
        dim: true,
      ),
      TimelineRow(
        time: '17:50',
        title: 'Triceps + Biceps — superset',
        detail: 'Pushdown 3×12 · Curl 3×12',
        trailing: '15 dk',
        dim: true,
      ),
      TimelineRow(
        time: 'Hafta',
        title: 'Bu hafta toplam',
        detail: '3/4 antrenman · 12.5 km · 4.2 saat',
        trailing: '%75',
        showBottomBorder: true,
      ),
    ];
  }

  /// 2 — Beslenme: bugünkü öğünler ve makrolar.
  List<Widget> _nutritionList() {
    return const [
      TimelineRow(
        time: '08:00',
        title: 'Kahvaltı',
        detail: 'Yulaf, yumurta, meyve · 38g P / 65g C / 18g Y',
        trailing: '+680 kcal',
        done: true,
      ),
      TimelineRow(
        time: '10:30',
        title: 'Ara öğün',
        detail: 'Yoğurt + ceviz',
        trailing: '+180 kcal',
        done: true,
      ),
      TimelineRow(
        time: '12:30',
        title: 'Öğle yemeği',
        detail: 'Tavuk, bulgur, salata · 42g P / 55g C / 12g Y',
        trailing: '+540 kcal',
        done: true,
      ),
      TimelineRow(
        time: '19:00',
        title: 'Akşam yemeği — planlanmış',
        detail: 'Somon, kinoa, brokoli',
        trailing: '+580 kcal',
        dim: true,
      ),
      TimelineRow(
        time: 'Gün',
        title: 'Toplam',
        detail: 'Protein 120g/155g · Kalori 1.400/2.000',
        trailing: '%70',
        showBottomBorder: true,
      ),
    ];
  }

  /// 3 — Uyku: dünkü uyku detayı + uyku borcu.
  List<Widget> _sleepList() {
    return const [
      TimelineRow(
        time: '23:18',
        title: 'Yatak',
        detail: 'Hedef 23:00 — 18 dk geç',
        trailing: '',
      ),
      TimelineRow(
        time: '23:32',
        title: 'Uykuya dalış',
        detail: 'Sleep onset 14 dk',
        trailing: '',
      ),
      TimelineRow(
        time: '06:30',
        title: 'Uyanış',
        detail: 'Verim %88 · derin 1s 42d · REM 1s 10d',
        trailing: '7s 12d',
        done: true,
      ),
      TimelineRow(
        time: 'Hafta',
        title: 'Ortalama',
        detail: '7s 04d/gün · uyku borcu 2.5 saat',
        trailing: 'B',
        showBottomBorder: true,
      ),
    ];
  }

  /// 4 — Stres: hızlı stres skoru girişi + son kayıtlar.
  List<Widget> _stressInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ŞU AN STRES SEVİYESİ',
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(_stressLevel.toStringAsFixed(0),
                    style:
                        LifeType.numLarge(context).copyWith(fontSize: 36)),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('/ 10',
                      style: LifeType.caption(context)
                          .copyWith(color: LifeTokens.inkTertiary)),
                ),
              ],
            ),
            Slider(
              value: _stressLevel,
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: LifeTokens.accent,
              inactiveColor: LifeTokens.line,
              onChanged: (v) => setState(() => _stressLevel = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sakin', style: LifeType.caption(context)),
                Text('Çok yüksek', style: LifeType.caption(context)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Stres ${_stressLevel.toStringAsFixed(0)}/10 kaydedildi'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Şu an kaydet'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text('SON 24 SAAT', style: LifeType.sectionLabel(context)),
      const SizedBox(height: 8),
      const TimelineRow(
          time: '09:15', title: 'Stres seviyesi', trailing: '3/10'),
      const TimelineRow(
          time: '13:30', title: 'Stres seviyesi', trailing: '6/10'),
      const TimelineRow(
        time: '18:00',
        title: 'Stres seviyesi',
        trailing: '4/10',
        showBottomBorder: true,
      ),
    ];
  }

  /// 5 — İlaç & supplement: bugünkü alımlar.
  List<Widget> _medicationList() {
    return const [
      TimelineRow(
        time: '07:15',
        title: 'D3 (4000 IU)',
        detail: 'Sabah · yağ ile',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '07:15',
        title: 'Magnezyum glisinat (300 mg)',
        detail: 'Sabah',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '07:15',
        title: 'Omega-3 (2g)',
        detail: 'Sabah',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '12:30',
        title: 'B-Complex',
        detail: 'Öğle yemeği ile',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '22:00',
        title: 'Magnezyum (akşam) — planlanmış',
        detail: 'Uyku için',
        trailing: '—',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }

  /// 6 — Ölçüm: kilo/yağ/bel ölçüm girişi + geçmiş.
  List<Widget> _measurementInput(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YENİ ÖLÇÜM', style: LifeType.sectionLabel(context)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _measurementType,
              decoration: InputDecoration(
                labelText: 'Ölçüm tipi',
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              items: const [
                DropdownMenuItem(value: 'Kilo (kg)', child: Text('Kilo (kg)')),
                DropdownMenuItem(
                    value: 'Yağ yüzdesi (%)', child: Text('Yağ yüzdesi (%)')),
                DropdownMenuItem(value: 'Bel (cm)', child: Text('Bel (cm)')),
                DropdownMenuItem(
                    value: 'Kalça (cm)', child: Text('Kalça (cm)')),
                DropdownMenuItem(
                    value: 'Göğüs (cm)', child: Text('Göğüs (cm)')),
                DropdownMenuItem(value: 'Kol (cm)', child: Text('Kol (cm)')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _measurementType = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _measurementController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Değer',
                hintText: 'örn. 75.5',
                labelStyle: LifeType.caption(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final v = _measurementController.text.trim();
                  if (v.isEmpty) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$_measurementType: $v kaydedildi')),
                  );
                  _measurementController.clear();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text('SON ÖLÇÜMLER', style: LifeType.sectionLabel(context)),
      const SizedBox(height: 8),
      const TimelineRow(time: '12 Şub', title: 'Kilo', trailing: '75.5 kg'),
      const TimelineRow(time: '05 Şub', title: 'Yağ %', trailing: '%15.2'),
      const TimelineRow(time: '01 Şub', title: 'Bel', trailing: '82 cm'),
      const TimelineRow(
        time: '25 Oca',
        title: 'Kilo',
        trailing: '76.1 kg',
        showBottomBorder: true,
      ),
    ];
  }

  /// 7 — Kan tahlili: son panel sonuçları.
  List<Widget> _bloodworkList() {
    return const [
      TimelineRow(
        time: '15 Oca',
        title: 'D3 (25-OH)',
        detail: 'Hedef 40-80 ng/mL',
        trailing: '58 ng/mL',
        done: true,
      ),
      TimelineRow(
        time: '15 Oca',
        title: 'B12',
        detail: 'Hedef 400-900 pg/mL',
        trailing: '620 pg/mL',
        done: true,
      ),
      TimelineRow(
        time: '15 Oca',
        title: 'Ferritin',
        detail: 'Hedef erkek 100-300 ng/mL',
        trailing: '85 ng/mL ⚠️',
      ),
      TimelineRow(
        time: '15 Oca',
        title: 'Testosteron (toplam)',
        detail: 'Hedef 500-900 ng/dL',
        trailing: '640 ng/dL',
        done: true,
      ),
      TimelineRow(
        time: '15 Oca',
        title: 'HbA1c',
        detail: 'Hedef < %5.7',
        trailing: '%5.2',
        done: true,
      ),
      TimelineRow(
        time: '15 Oca',
        title: 'TSH (tiroid)',
        detail: 'Hedef 0.4-4.0 mIU/L',
        trailing: '2.1 mIU/L',
        done: true,
        showBottomBorder: true,
      ),
    ];
  }

  // ════════════════════════════════════════════════════════════════════
  // "Rutin / log ekle" tek buton bottom sheet — tüm hub'lar burada.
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
                Text('Sağlık · Rutin / log ekle',
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                    'Hızlı log, hazır şablon, veya yönetim merkezi seç.',
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                // 1. HIZLI LOG
                Text('HIZLI LOG',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.add_chart_outlined, 'Etkinlik ekle',
                    'Antrenman, yemek, ölçüm — tek formda', '/quick-add'),

                const SizedBox(height: LifeTokens.space5),

                // 2. HAZIR ŞABLONLAR
                Text('HAZIR ŞABLONLAR',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(
                    ctx,
                    Icons.fitness_center,
                    'Antrenman programları',
                    'StrongLifts, PPL, Couch to 5K · 8 program',
                    '/templates/library/workout'),
                _sheetRow(
                    ctx,
                    Icons.restaurant_menu,
                    'Beslenme planları',
                    'Akdeniz, Keto, IF, Cut/Bulk · 9 plan',
                    '/templates/library/nutrition'),
                _sheetRow(
                    ctx,
                    Icons.medication,
                    'Supplement stack\'leri',
                    'Sabah, akşam, pre-workout · 8 stack',
                    '/templates/library/supplement'),

                const SizedBox(height: LifeTokens.space5),

                // 3. YÖNETİM
                Text('YÖNETİM', style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.directions_run, 'Antrenman yönetimi',
                    'Plan, set, ilerleme', '/health/training/manage'),
                _sheetRow(ctx, Icons.local_dining, 'Beslenme yönetimi',
                    'Makro hedef, öğün şablon', '/health/nutrition/manage'),
                _sheetRow(ctx, Icons.healing, 'İlaç & supplement',
                    'Aktif rejim', '/health/meds/manage'),
                _sheetRow(ctx, Icons.repeat, 'Rutinler',
                    'Sabah/akşam protokol', '/health/routines/manage'),
                _sheetRow(ctx, Icons.timeline_outlined,
                    'Sağlık zaman çizelgesi',
                    'Olaylar, milestone', '/health/timeline'),
                _sheetRow(ctx, Icons.spa_outlined, 'Toparlanma analizi',
                    'HRV, uyku, stres yükü', '/health/recovery'),
                _sheetRow(ctx, Icons.psychology, 'Stres analitiği',
                    'NASA-TLX, frekans', '/health/stress-analytics'),
                _sheetRow(ctx, Icons.quiz_outlined, 'PSS-10 ölçeği',
                    '10 soru · algılanan stres', '/health/pss10'),
                _sheetRow(ctx, Icons.watch_outlined,
                    'Sağlık entegrasyonları',
                    'Apple Health / Watch / Fit', '/health/connect',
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
        SizedBox(
          width: 124,
          height: 124,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(124, 124),
                painter: _RingPainter(
                  progress: 0.78,
                  trackColor: LifeTokens.bgInset,
                  fillColor: LifeTokens.accent,
                  strokeWidth: 6,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('78',
                      style: LifeType.numLarge(context)
                          .copyWith(fontSize: 32)),
                  const SizedBox(height: 4),
                  Text('READINESS',
                      style: LifeType.sectionLabel(context)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        const Expanded(
          child: Column(
            children: [
              MetricRow(
                label: 'Uyku',
                value: '7s 12d',
                sub: 'verim 88%',
                showTopBorder: false,
              ),
              MetricRow(
                label: 'Hareket',
                value: '7.240',
                sub: '/ 10.000',
              ),
              MetricRow(
                label: 'Beslenme',
                value: '1.220',
                sub: '/ 2.100 kcal',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = fillColor;
    const startAngle = -1.5707963267948966; // -π/2
    final sweep = 6.283185307179586 * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep.toDouble(),
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.fillColor != fillColor ||
      old.strokeWidth != strokeWidth;
}
