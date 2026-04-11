import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});
  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  static const _workMinutes = 25;
  static const _breakMinutes = 5;
  int _seconds = _workMinutes * 60;
  bool _isRunning = false;
  bool _isBreak = false;
  int _completedCount = 0;
  Timer? _timer;

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  void _toggle() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_seconds > 0) {
          setState(() => _seconds--);
        } else {
          _timer?.cancel();
          setState(() {
            if (!_isBreak) _completedCount++;
            _isBreak = !_isBreak;
            _seconds = (_isBreak ? _breakMinutes : _workMinutes) * 60;
            _isRunning = false;
          });
        }
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  void _reset() {
    _timer?.cancel();
    setState(() { _seconds = _workMinutes * 60; _isRunning = false; _isBreak = false; });
  }

  String _formatTime() => '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final total = (_isBreak ? _breakMinutes : _workMinutes) * 60;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Pomodoro'),
      body: Center(child: Padding(padding: AppSpacing.screenPadding, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AppCircularProgress(value: 1 - (_seconds / total), size: 200, strokeWidth: 12,
          color: _isBreak ? AppColors.success : AppColors.error,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_formatTime(), style: AppTypography.monoLarge.copyWith(fontSize: 48)),
            Text(_isBreak ? 'Mola' : 'Odak', style: AppTypography.bodySmall),
          ]),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          AppButton(label: _isRunning ? 'Duraklat' : 'Basla', onPressed: _toggle, isExpanded: false, icon: _isRunning ? Icons.pause : Icons.play_arrow),
          const SizedBox(width: AppSpacing.md),
          AppButton(label: 'Sifirla', onPressed: _reset, variant: AppButtonVariant.ghost, isExpanded: false, icon: Icons.refresh),
        ]),
        const SizedBox(height: AppSpacing.xxl),
        AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Bugun: ', style: AppTypography.bodyMedium),
          Text('$_completedCount', style: AppTypography.monoLarge.copyWith(fontSize: 24, color: AppColors.primary)),
          Text(' pomodoro', style: AppTypography.bodyMedium),
        ])),
      ]))),
    );
  }
}
