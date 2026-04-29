import 'package:flutter/material.dart';

import 'package:lifeos/ui/screens/modals/expense_modal.dart';
import 'package:lifeos/ui/screens/modals/mood_modal.dart';
import 'package:lifeos/ui/screens/modals/pomodoro_modal.dart';
import 'package:lifeos/ui/screens/modals/workout_modal.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// `/quick-add` — global FAB target. 4×2 tile grid.
class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor:
          Theme.of(context).extension<LifeOsTheme>()!.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppRadius.radXl),
      ),
      builder: (_) => const QuickAddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpace.s4),
              decoration: BoxDecoration(
                color: t.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Hızlı ekle',
                style: Theme.of(context).textTheme.titleLarge),
            Text('Bir alan seç, açılan formu doldur.',
                style: TextStyle(fontSize: 13, color: t.inkSecondary)),
            const SizedBox(height: AppSpace.s4),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpace.s2,
              crossAxisSpacing: AppSpace.s2,
              childAspectRatio: 0.95,
              children: [
                _Tile(
                  icon: Icons.fitness_center_outlined,
                  label: 'Antrenman',
                  domain: 'health',
                  onTap: () {
                    Navigator.of(context).pop();
                    WorkoutModal.show(context);
                  },
                ),
                _Tile(
                  icon: Icons.restaurant_outlined,
                  label: 'Öğün',
                  domain: 'health',
                  onTap: () => Navigator.of(context).pop(),
                ),
                _Tile(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Kilo',
                  domain: 'health',
                  onTap: () => Navigator.of(context).pop(),
                ),
                _Tile(
                  icon: Icons.local_drink_outlined,
                  label: 'Su',
                  domain: 'health',
                  onTap: () => Navigator.of(context).pop(),
                ),
                _Tile(
                  icon: Icons.receipt_outlined,
                  label: 'İşlem',
                  domain: 'finance',
                  onTap: () {
                    Navigator.of(context).pop();
                    ExpenseModal.show(context);
                  },
                ),
                _Tile(
                  icon: Icons.timer_outlined,
                  label: 'Pomodoro',
                  domain: 'education',
                  onTap: () {
                    Navigator.of(context).pop();
                    PomodoroModal.show(context);
                  },
                ),
                _Tile(
                  icon: Icons.mood_outlined,
                  label: 'Mood',
                  domain: 'life',
                  onTap: () {
                    Navigator.of(context).pop();
                    MoodModal.show(context);
                  },
                ),
                _Tile(
                  icon: Icons.local_gas_station_outlined,
                  label: 'Yakıt',
                  domain: 'vehicle',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            Center(
              child: TextButton.icon(
                icon: const Icon(Icons.mic_outlined, size: 18),
                onPressed: () {},
                label: const Text('Sesle ekle (Z-Raporu)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String domain;
  final VoidCallback onTap;
  const _Tile({
    required this.icon,
    required this.label,
    required this.domain,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final color = t.domainColor(domain);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Container(
        decoration: BoxDecoration(
          color: t.bgElevated,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: t.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 6),
            Text(label,
                style: AppTypography.label(color: t.inkSecondary)
                    .copyWith(letterSpacing: 0.4)),
          ],
        ),
      ),
    );
  }
}
