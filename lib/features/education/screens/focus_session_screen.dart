import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';

class FocusSessionScreen extends ConsumerStatefulWidget {
  final EducationCourse? course; // Optional: context for the session
  final EducationTask? task; // Optional: specific task

  const FocusSessionScreen({
    super.key,
    this.course,
    this.task,
  });

  @override
  ConsumerState<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen> {
  static const int _defaultDurationMinutes = 25;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;
  int _elapsedMinutes = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _defaultDurationMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    setState(() {
      _isRunning = !_isRunning;
    });

    if (_isRunning) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() {
            _remainingSeconds--;
          });
        } else {
          _timer?.cancel();
          _completeSession();
        }
      });
    } else {
      _timer?.cancel();
    }
  }

  void _completeSession() {
    setState(() => _isRunning = false);
    _elapsedMinutes = (_defaultDurationMinutes * 60 - _remainingSeconds) ~/ 60;

    // Log the session
    // If no specific course, we might log to a "General" bucket or require selection.
    // For now, if course is null, we'll use a placeholder or skip logging linked to course.
    if (widget.course != null || widget.task != null) {
      ref.read(educationProvider.notifier).logFocusSession(
          courseId: widget.course?.id,
          taskId: widget.task?.id,
          minutes: _elapsedMinutes,
          focusScore: 8 // Mock focus score
          );
    }

    // Show Summary
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Session Complete! 🎉"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("You focused for $_elapsedMinutes minutes."),
            const SizedBox(height: 16),
            const Text("Productivity Score: 8/10",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close screen
            },
            child: const Text("Awesome"),
          ),
        ],
      ),
    );
  }

  void _stopSession() {
    _timer?.cancel();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Give up?"),
        content: const Text(
            "You haven't finished the session yet. Progress will be lost."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Resume")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Exit screen
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Quit"),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1.0 - (_remainingSeconds / (_defaultDurationMinutes * 60));
    final title = widget.task?.title ?? widget.course?.title ?? "Deep Work";

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                "FOCUS MODE",
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5), letterSpacing: 4),
              ),
            ),

            const Spacer(),

            // Timer Circle
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 300,
                  height: 300,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.indigoAccent),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w200,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        title,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Spacer(),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Durdur',
                  onPressed: _stopSession,
                  icon: const Icon(Icons.stop_circle_outlined,
                      size: 48, color: Colors.redAccent),
                ),
                const SizedBox(width: 48),
                GestureDetector(
                  onTap: _toggleTimer,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.white.withValues(alpha: 0.2),
                            blurRadius: 16),
                      ],
                    ),
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow,
                      size: 40,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 48 + 48), // Balance spacing
              ],
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
