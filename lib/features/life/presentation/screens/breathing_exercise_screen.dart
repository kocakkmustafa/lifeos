import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_chip.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class BreathingExerciseScreen extends ConsumerStatefulWidget {
  const BreathingExerciseScreen({super.key});
  @override
  ConsumerState<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends ConsumerState<BreathingExerciseScreen> with SingleTickerProviderStateMixin {
  String _protocol = 'box';
  bool _isRunning = false;
  String _phase = 'Hazir';
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _animController.reverse();
      } else if (s == AnimationStatus.dismissed && _isRunning) {
        _animController.forward();
      }
    });
  }

  @override
  void dispose() { _animController.dispose(); super.dispose(); }

  void _toggle() {
    setState(() => _isRunning = !_isRunning);
    if (_isRunning) { _animController.forward(); setState(() => _phase = 'Nefes Al'); }
    else { _animController.stop(); setState(() => _phase = 'Durakladi'); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Nefes Egzersizi'),
      body: Padding(padding: AppSpacing.screenPadding, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AppChip(label: 'Box', isSelected: _protocol == 'box', onTap: () => setState(() => _protocol = 'box')),
          const SizedBox(width: AppSpacing.xs),
          AppChip(label: '4-7-8', isSelected: _protocol == '478', onTap: () => setState(() => _protocol = '478')),
          const SizedBox(width: AppSpacing.xs),
          AppChip(label: 'Wim Hof', isSelected: _protocol == 'wim', onTap: () => setState(() => _protocol = 'wim')),
        ]),
        const SizedBox(height: AppSpacing.xxl),
        AnimatedBuilder(animation: _animController, builder: (_, _) {
          final size = 120.0 + _animController.value * 80;
          return Container(
            width: size, height: size,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.2 + _animController.value * 0.3),
              border: Border.all(color: AppColors.primary, width: 3)),
            child: Center(child: Text(_phase, style: AppTypography.titleMedium)),
          );
        }),
        const SizedBox(height: AppSpacing.xxl),
        AppButton(label: _isRunning ? 'Durdur' : 'Basla', onPressed: _toggle, isExpanded: false, icon: _isRunning ? Icons.stop : Icons.play_arrow),
      ])),
    );
  }
}
