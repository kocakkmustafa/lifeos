import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';
import 'package:lifeos/ui/widgets/modal/bottom_sheet_modal.dart';

/// Detail Flow #3 — Pomodoro session in progress.
class PomodoroModal extends StatefulWidget {
  const PomodoroModal({super.key});

  static Future<void> show(BuildContext context) =>
      BottomSheetModal.show<void>(context, child: const PomodoroModal());

  @override
  State<PomodoroModal> createState() => _PomodoroModalState();
}

class _PomodoroModalState extends State<PomodoroModal> {
  Duration _remaining = const Duration(minutes: 25);
  bool _running = true;
  int _completedRounds = 0;
  Timer? _timer;
  final String _task = 'Algoritmalar';

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_remaining.inSeconds > 0) {
          _remaining = _remaining - const Duration(seconds: 1);
        } else {
          _running = false;
          _completedRounds++;
          _timer?.cancel();
        }
      });
    });
    setState(() => _running = true);
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final m = _remaining.inMinutes.toString().padLeft(2, '0');
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return BottomSheetModal(
      title: 'Pomodoro',
      subtitle: _task,
      onSave: () => Navigator.of(context).pop(),
      saveLabel: 'Bitir',
      child: Column(
        children: [
          const SizedBox(height: AppSpace.s5),
          // Big circular timer
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: t.bgElevated,
              shape: BoxShape.circle,
              border: Border.all(color: t.accent, width: 4),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$m:$s',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 56),
                  ),
                  Text('kaldı',
                      style: AppTypography.label(color: t.inkTertiary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s5),
          // Round dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              final filled = i < _completedRounds;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: filled ? t.accent : t.bgInset,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpace.s5),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _toggle,
                icon: Icon(_running
                    ? Icons.pause_outlined
                    : Icons.play_arrow_outlined),
                label: Text(_running ? 'Duraklat' : 'Devam'),
              ),
              const SizedBox(width: AppSpace.s3),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    _remaining = const Duration(minutes: 25);
                    _running = false;
                  });
                  _timer?.cancel();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Sıfırla'),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('Bugünkü seanslar'),
          MetricRow(label: '09:00 · Lineer Cebir', value: '25 dk'),
          MetricRow(label: '10:30 · İngilizce', value: '25 dk'),
          MetricRow(label: '14:00 · Algoritmalar (aktif)', value: 'devam'),
        ],
      ),
    );
  }
}
