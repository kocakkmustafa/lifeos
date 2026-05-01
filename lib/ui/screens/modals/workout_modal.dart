import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';
import 'package:lifeos/ui/widgets/modal/bottom_sheet_modal.dart';

/// Detail Flow #1 — Workout session start + set log.
/// On save: appends to encrypted Hive `workout_sessions` list.
class WorkoutModal extends StatefulWidget {
  const WorkoutModal({super.key});

  static Future<void> show(BuildContext context) =>
      BottomSheetModal.show<void>(context, child: const WorkoutModal());

  @override
  State<WorkoutModal> createState() => _WorkoutModalState();
}

class _WorkoutModalState extends State<WorkoutModal> {
  final List<_SetEntry> _sets = [
    _SetEntry(exercise: 'Bench Press', reps: 10, weight: 60),
    _SetEntry(exercise: 'Bench Press', reps: 8, weight: 65),
  ];

  void _saveSession() {
    final raw = HiveService.readBox('workout_sessions');
    final existing = raw is List
        ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    existing.add({
      'id': 'wk_${DateTime.now().millisecondsSinceEpoch}',
      'name': 'Push Day · A',
      'sets': _sets
          .map((s) => {
                'exercise': s.exercise,
                'reps': s.reps,
                'weight': s.weight,
              })
          .toList(),
      'startedAt': DateTime.now()
          .subtract(const Duration(minutes: 24))
          .toIso8601String(),
      'finishedAt': DateTime.now().toIso8601String(),
      'rpe': 8,
    });
    HiveService.writeBox('workout_sessions', existing);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return BottomSheetModal(
      title: 'Antrenman başlat',
      subtitle: 'Push Day · A · 5 egzersiz',
      onSave: _saveSession,
      saveLabel: 'Bitir & Kaydet',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active session timer
          Container(
            padding: const EdgeInsets.all(AppSpace.s4),
            decoration: BoxDecoration(
              color: t.bgElevated,
              borderRadius: AppRadius.brLg,
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: t.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Text('Aktif',
                    style: AppTypography.label(color: t.accent)),
                const Spacer(),
                Text('00:24:18',
                    style: AppTypography.mono(
                        size: 22,
                        weight: FontWeight.w500,
                        color: t.inkPrimary)),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s5),
          // Set log
          const SectionHeader('Set Kayıtları'),
          for (var i = 0; i < _sets.length; i++)
            _SetRow(
              entry: _sets[i],
              setNumber: i + 1,
              onDelete: () => setState(() => _sets.removeAt(i)),
            ),
          const SizedBox(height: AppSpace.s3),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Set ekle'),
            onPressed: () {
              setState(() => _sets.add(_SetEntry(
                  exercise: 'Bench Press',
                  reps: 8,
                  weight: 65)));
            },
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('RPE & Notlar'),
          Wrap(
            spacing: AppSpace.s2,
            children: [
              for (var i = 6; i <= 10; i++)
                AppChip(label: 'RPE $i', active: i == 8),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          TextField(
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Notlar (opsiyonel)…',
              border: OutlineInputBorder(borderRadius: AppRadius.brMd),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetEntry {
  final String exercise;
  int reps;
  double weight;
  _SetEntry(
      {required this.exercise, required this.reps, required this.weight});
}

class _SetRow extends StatelessWidget {
  final _SetEntry entry;
  final int setNumber;
  final VoidCallback onDelete;
  const _SetRow({
    required this.entry,
    required this.setNumber,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$setNumber',
                style: AppTypography.mono(
                    size: 13,
                    weight: FontWeight.w500,
                    color: t.inkTertiary)),
          ),
          Expanded(
            child: Text(entry.exercise,
                style: TextStyle(fontSize: 14, color: t.inkPrimary)),
          ),
          Text('${entry.reps} × ${entry.weight.toStringAsFixed(0)} kg',
              style: AppTypography.mono(size: 13, color: t.inkPrimary)),
          IconButton(
            icon: Icon(Icons.close, size: 16, color: t.inkTertiary),
            tooltip: 'Sil',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
