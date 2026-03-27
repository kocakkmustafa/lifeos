import 'dart:async';
import 'package:flutter/material.dart';

import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// A step-through routine flow widget inspired by Fabulous.
/// Shows one step at a time with optional timer countdown.
class RoutineFlowCard extends StatefulWidget {
  final String routineTitle;
  final List<RoutineStep> steps;
  final VoidCallback? onComplete;

  const RoutineFlowCard({
    super.key,
    required this.routineTitle,
    required this.steps,
    this.onComplete,
  });

  @override
  State<RoutineFlowCard> createState() => _RoutineFlowCardState();
}

class _RoutineFlowCardState extends State<RoutineFlowCard> {
  int _currentStep = 0;
  bool _isTimerRunning = false;
  int _remainingSeconds = 0;
  Timer? _timer;
  final _completedSteps = <int>{};

  RoutineStep get _step => widget.steps[_currentStep];
  bool get _isLastStep => _currentStep >= widget.steps.length - 1;
  double get _progress =>
      widget.steps.isEmpty ? 0 : _completedSteps.length / widget.steps.length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = _step.durationSeconds;
    _isTimerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        setState(() => _isTimerRunning = false);
        _completeStep();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
    setState(() {});
  }

  void _completeStep() {
    _timer?.cancel();
    _isTimerRunning = false;
    _completedSteps.add(_currentStep);

    if (_isLastStep) {
      widget.onComplete?.call();
    } else {
      setState(() => _currentStep++);
    }
  }

  void _skipStep() {
    _timer?.cancel();
    _isTimerRunning = false;
    if (!_isLastStep) {
      setState(() => _currentStep++);
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final allDone = _completedSteps.length == widget.steps.length;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.routineTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
              Text(
                '${_currentStep + 1}/${widget.steps.length}',
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation(GlassTheme.accentGreen),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 20),

          if (allDone) ...[
            const Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle,
                      color: GlassTheme.accentGreen, size: 48),
                  SizedBox(height: 8),
                  Text('Routine Complete!',
                      style: TextStyle(
                        color: GlassTheme.accentGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      )),
                ],
              ),
            ),
          ] else ...[
            // Current step
            Center(
              child: Column(
                children: [
                  Text(_step.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center),
                  if (_step.description != null) ...[
                    const SizedBox(height: 8),
                    Text(_step.description!,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14),
                        textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Timer (if step has duration)
            if (_step.durationSeconds > 0 && _isTimerRunning)
              Center(
                child: Text(
                  _formatTime(_remainingSeconds),
                  style: const TextStyle(
                    color: GlassTheme.accentGreen,
                    fontSize: 48,
                    fontWeight: FontWeight.w300,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                if (_step.isOptional)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _skipStep,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white54,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Skip'),
                    ),
                  ),
                if (_step.isOptional) const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _step.durationSeconds > 0 && !_isTimerRunning
                        ? _startTimer
                        : _completeStep,
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          GlassTheme.accentGreen.withValues(alpha: 0.3),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _step.durationSeconds > 0 && !_isTimerRunning
                          ? 'Start Timer'
                          : 'Done',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class RoutineStep {
  final String title;
  final String? description;
  final int durationSeconds;
  final bool isOptional;

  const RoutineStep({
    required this.title,
    this.description,
    this.durationSeconds = 0,
    this.isOptional = false,
  });
}
