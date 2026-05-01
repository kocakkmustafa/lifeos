import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/baselines` — 30-day rolling personal baselines (Oura-style).
/// Renders metric vs personal-normal range.
class PersonalBaselinesScreen extends StatelessWidget {
  const PersonalBaselinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Kişisel temel', breadcrumb: 'İçgörü'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Senin normalin ortalama insanın değil. Son 30 günün üzerinden hesaplanan kişisel referansların."',
                ),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Sağlık'),
                _BaselineRow(
                    label: 'HRV (RMSSD)',
                    today: 58,
                    baselineMin: 48,
                    baselineMax: 64,
                    unit: 'ms',
                    deviation: '+6 dünden'),
                _BaselineRow(
                    label: 'İstirahat nabzı',
                    today: 58,
                    baselineMin: 56,
                    baselineMax: 62,
                    unit: 'bpm',
                    deviation: '-2 dünden'),
                _BaselineRow(
                    label: 'Uyku verimi',
                    today: 88,
                    baselineMin: 82,
                    baselineMax: 92,
                    unit: '%',
                    deviation: '+1 dünden'),
                _BaselineRow(
                    label: 'Adım',
                    today: 7240,
                    baselineMin: 6500,
                    baselineMax: 9200,
                    unit: 'adım',
                    deviation: 'normal'),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Yaşam tarzı'),
                _BaselineRow(
                    label: 'Kafein',
                    today: 320,
                    baselineMin: 200,
                    baselineMax: 350,
                    unit: 'mg',
                    deviation: 'normal üst'),
                _BaselineRow(
                    label: 'Su',
                    today: 1500,
                    baselineMin: 1800,
                    baselineMax: 2400,
                    unit: 'ml',
                    deviation: '-300 normalden'),
                _BaselineRow(
                    label: 'Ekran süresi',
                    today: 6.4,
                    baselineMin: 5.5,
                    baselineMax: 7.5,
                    unit: 's',
                    deviation: 'normal'),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Verimlilik'),
                _BaselineRow(
                    label: 'Pomodoro',
                    today: 6,
                    baselineMin: 4,
                    baselineMax: 8,
                    unit: 'seans',
                    deviation: 'normal'),
                _BaselineRow(
                    label: 'Çalışma',
                    today: 4.5,
                    baselineMin: 3.5,
                    baselineMax: 5.5,
                    unit: 's',
                    deviation: 'normal'),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s5),
                  child: InkWell(
                    onTap: () => context.go('/health/programs'),
                    borderRadius: AppRadius.brMd,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.s4),
                      decoration: BoxDecoration(
                        color: t.bgElevated,
                        borderRadius: AppRadius.brMd,
                        border: Border.all(color: t.line),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.menu_book_outlined,
                              color: t.accent, size: 22),
                          const SizedBox(width: AppSpace.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kanıt-tabanlı program kütüphaneleri',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall),
                                Text(
                                    'Antrenman / Beslenme / Meditasyon / Finans — referansları kaynaklı',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: t.inkTertiary,
                                        height: 1.4)),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios,
                              size: 12, color: t.inkTertiary),
                        ],
                      ),
                    ),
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

class _BaselineRow extends StatelessWidget {
  final String label;
  final num today;
  final num baselineMin;
  final num baselineMax;
  final String unit;
  final String deviation;
  const _BaselineRow({
    required this.label,
    required this.today,
    required this.baselineMin,
    required this.baselineMax,
    required this.unit,
    required this.deviation,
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
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 14, color: t.inkPrimary)),
              ),
              Text('$today $unit',
                  style: AppTypography.mono(
                      size: 15,
                      weight: FontWeight.w500,
                      color: t.inkPrimary)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('Normal: $baselineMin–$baselineMax $unit',
                  style: AppTypography.mono(
                      size: 11, color: t.inkTertiary)),
              const Spacer(),
              Text(deviation,
                  style: AppTypography.mono(
                      size: 11,
                      color: deviation.contains('-')
                          ? t.warning
                          : t.inkTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}
