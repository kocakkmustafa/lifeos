import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Breathing protocol definition.
class _BreathingProtocol {
  const _BreathingProtocol({
    required this.name,
    required this.phases,
    required this.description,
    this.repeatCount = 0,
  });

  final String name;
  final String description;

  /// Each phase: (label, durationSeconds).
  /// For Wim Hof, repeatCount controls the fast breath cycles.
  final List<_Phase> phases;
  final int repeatCount;
}

class _Phase {
  const _Phase(this.label, this.durationSeconds);

  final String label;
  final int durationSeconds;
}

const _protocols = [
  _BreathingProtocol(
    name: 'Box Breathing',
    description: '4-4-4-4 — Sakin ve dengeli nefes',
    phases: [
      _Phase('Nefes Al', 4),
      _Phase('Tut', 4),
      _Phase('Nefes Ver', 4),
      _Phase('Tut', 4),
    ],
  ),
  _BreathingProtocol(
    name: '4-7-8',
    description: 'Rahatlatici uyku nefesi',
    phases: [
      _Phase('Nefes Al', 4),
      _Phase('Tut', 7),
      _Phase('Nefes Ver', 8),
    ],
  ),
  _BreathingProtocol(
    name: 'Wim Hof',
    description: '30 hizli nefes + nefes tutma',
    repeatCount: 30,
    phases: [
      _Phase('Hizli Nefes', 2),
      _Phase('Nefes Ver & Tut', 30),
      _Phase('Kurtarma Nefesi', 15),
    ],
  ),
];

class BreathingExerciseScreen extends StatefulWidget {
  const BreathingExerciseScreen({super.key});

  @override
  State<BreathingExerciseScreen> createState() =>
      _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen>
    with SingleTickerProviderStateMixin {
  int _selectedProtocol = 0;
  bool _isRunning = false;
  int _currentPhaseIndex = 0;
  int _secondsRemaining = 0;
  int _sessionCount = 0;
  int _wimHofBreathCount = 0;
  String _currentPhaseLabel = '';

  late AnimationController _circleController;
  late Animation<double> _scaleAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _circleController.dispose();
    super.dispose();
  }

  _BreathingProtocol get _protocol => _protocols[_selectedProtocol];

  void _startExercise() {
    setState(() {
      _isRunning = true;
      _currentPhaseIndex = 0;
      _wimHofBreathCount = 0;
    });
    _startPhase();
  }

  void _stopExercise() {
    _timer?.cancel();
    _circleController.stop();
    setState(() {
      _isRunning = false;
      _currentPhaseLabel = '';
    });
  }

  void _startPhase() {
    if (!_isRunning) return;

    final protocol = _protocol;

    // Wim Hof: fast breathing phase
    if (protocol.repeatCount > 0 && _currentPhaseIndex == 0) {
      _runWimHofFastBreaths();
      return;
    }

    final phase = protocol.phases[_currentPhaseIndex];
    setState(() {
      _currentPhaseLabel = phase.label;
      _secondsRemaining = phase.durationSeconds;
    });

    _updateCircleAnimation(phase);

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _advancePhase();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _runWimHofFastBreaths() {
    setState(() {
      _currentPhaseLabel = 'Hizli Nefes';
      _wimHofBreathCount = 0;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_wimHofBreathCount >= _protocol.repeatCount) {
        timer.cancel();
        setState(() => _currentPhaseIndex = 1);
        _startPhase();
        return;
      }

      // Alternate scale for each breath
      if (_wimHofBreathCount.isEven) {
        _circleController.duration = const Duration(seconds: 1);
        _circleController.forward();
      } else {
        _circleController.reverse();
      }

      setState(() {
        _wimHofBreathCount++;
        _secondsRemaining = _protocol.repeatCount - _wimHofBreathCount;
      });
    });
  }

  void _updateCircleAnimation(_Phase phase) {
    final label = phase.label.toLowerCase();
    _circleController.duration = Duration(seconds: phase.durationSeconds);

    if (label.contains('al') || label == 'kurtarma nefesi') {
      _circleController.forward(from: 0);
    } else if (label.contains('ver')) {
      _circleController.reverse(from: 1);
    } else {
      // Hold: keep current position
      _circleController.stop();
    }
  }

  void _advancePhase() {
    final nextIndex = _currentPhaseIndex + 1;
    if (nextIndex >= _protocol.phases.length) {
      // Cycle complete
      HapticFeedback.mediumImpact();
      setState(() {
        _sessionCount++;
        _currentPhaseIndex = 0;
      });
      _startPhase();
    } else {
      setState(() => _currentPhaseIndex = nextIndex);
      _startPhase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Nefes Egzersizi')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              _buildProtocolSelector(),
              const SizedBox(height: AppSpacing.md),
              Text(
                _protocol.description,
                style: AppTextStyles.bodySmall,
              ),
              const Spacer(),
              _buildBreathingCircle(),
              const SizedBox(height: AppSpacing.lg),
              if (_currentPhaseLabel.isNotEmpty)
                Text(
                  _currentPhaseLabel,
                  style: AppTextStyles.titleLarge,
                ),
              if (_isRunning) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$_secondsRemaining s',
                  style: AppTextStyles.displayLarge.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
              const Spacer(),
              _buildSessionCounter(),
              const SizedBox(height: AppSpacing.lg),
              _buildStartStopButton(),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProtocolSelector() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _protocols.length,
        itemBuilder: (context, index) {
          final isSelected = index == _selectedProtocol;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: GestureDetector(
              onTap: _isRunning
                  ? null
                  : () => setState(() => _selectedProtocol = index),
              child: GlassCard(
                active: isSelected,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Center(
                  child: Text(
                    _protocols[index].name,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBreathingCircle() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.4),
                  AppColors.primary.withValues(alpha: 0.1),
                ],
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSessionCounter() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.loop, color: AppColors.secondary, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Tur: $_sessionCount',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildStartStopButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _isRunning ? AppColors.danger : AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _isRunning ? _stopExercise : _startExercise,
        child: Text(
          _isRunning ? 'Durdur' : 'Basla',
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.background,
          ),
        ),
      ),
    );
  }
}
