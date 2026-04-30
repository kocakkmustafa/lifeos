import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';
import 'package:lifeos/ui/widgets/modal/bottom_sheet_modal.dart';

/// Detail Flow #4 — Mood entry with energy + tags + journal note.
/// On save: appends to encrypted Hive `mood_entries` list.
class MoodModal extends StatefulWidget {
  const MoodModal({super.key});

  static Future<void> show(BuildContext context) =>
      BottomSheetModal.show<void>(context, child: const MoodModal());

  @override
  State<MoodModal> createState() => _MoodModalState();
}

class _MoodModalState extends State<MoodModal> {
  double _mood = 7;
  double _energy = 6;
  final Set<String> _tags = {};
  final TextEditingController _note = TextEditingController();

  static const _tagOptions = [
    'odaklanmış',
    'huzurlu',
    'yorgun',
    'stresli',
    'mutlu',
    'meraklı',
    'üretken',
    'belirsiz',
    'umutlu',
    'kararsız',
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final raw = HiveService.readBox('mood_entries');
    final existing = raw is List
        ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    existing.add({
      'id': 'mood_${DateTime.now().millisecondsSinceEpoch}',
      'mood': _mood,
      'energy': _energy,
      'tags': _tags.toList(),
      'note': _note.text,
      'createdAt': DateTime.now().toIso8601String(),
    });
    HiveService.writeBox('mood_entries', existing);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return BottomSheetModal(
      title: 'Bugün nasıl hissediyorsun?',
      onSave: _save,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mood scale
          Center(
            child: Text(_mood.round().toString(),
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 96)),
          ),
          Center(
            child: Text(_moodLabel(_mood),
                style: AppTypography.aiLine(
                    size: 17, color: t.inkSecondary)),
          ),
          const SizedBox(height: AppSpace.s4),
          Row(
            children: [
              Text('1',
                  style: AppTypography.mono(size: 12, color: t.inkTertiary)),
              Expanded(
                child: Slider(
                  value: _mood,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setState(() => _mood = v),
                ),
              ),
              Text('10',
                  style: AppTypography.mono(size: 12, color: t.inkTertiary)),
            ],
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('Enerji'),
          Row(
            children: [
              Text('Düşük',
                  style:
                      AppTypography.mono(size: 12, color: t.inkTertiary)),
              Expanded(
                child: Slider(
                  value: _energy,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setState(() => _energy = v),
                ),
              ),
              Text('Yüksek',
                  style:
                      AppTypography.mono(size: 12, color: t.inkTertiary)),
            ],
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('Etiketler'),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: _tagOptions.map((tag) {
              return AppChip(
                label: tag,
                active: _tags.contains(tag),
                onTap: () => setState(() {
                  _tags.contains(tag) ? _tags.remove(tag) : _tags.add(tag);
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('Not (opsiyonel)'),
          TextField(
            controller: _note,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Bir cümleyle…',
              border: OutlineInputBorder(borderRadius: AppRadius.brMd),
            ),
          ),
        ],
      ),
    );
  }

  String _moodLabel(double v) {
    if (v >= 9) return 'mükemmel';
    if (v >= 7) return 'iyi';
    if (v >= 5) return 'orta';
    if (v >= 3) return 'kötü';
    return 'çok kötü';
  }
}
