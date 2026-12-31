import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/nutrition_targets_store.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';

/// The person's own food target on the nutrition screen: shows it, a tap sets,
/// changes or clears it. The app proposes no number and judges none.
class NutritionTargetRow extends ConsumerWidget {
  const NutritionTargetRow({super.key});

  static Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final now = ref.read(nutritionTargetsProvider);
    final next = await showDialog<NutritionTargets>(
      context: context,
      builder: (_) => NutritionTargetDialog(current: now),
    );
    if (next == null || next == now || !context.mounted) return;
    try {
      await setNutritionTargets(ref, next);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.commonNotSavedSnack)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final t = ref.watch(nutritionTargetsProvider);
    final grams = [
      if (t.proteinG case final g?) '${s.protein} $g g',
      if (t.carbsG case final g?) '${s.carbs} $g g',
      if (t.fatG case final g?) '${s.fat} $g g',
    ].join(' · ');
    return HealthRows(
      rows: [
        LifeRow(
          key: const Key('nutrition_target_row'),
          title: l10n.healthNutritionTargetCalories,
          subtitle: grams.isEmpty ? null : grams,
          value: t.kcal == null
              ? l10n.lifeTextTrkNoTarget
              : '${lifeGrouped(t.kcal!)} kcal',
          divider: false,
          onTap: () => _open(context, ref),
        ),
      ],
    );
  }
}

/// Four numbers, each optional; an empty field means "no target". Answers the
/// new target, or null when the person cancelled.
class NutritionTargetDialog extends StatefulWidget {
  const NutritionTargetDialog({super.key, required this.current});
  final NutritionTargets current;

  @override
  State<NutritionTargetDialog> createState() => _NutritionTargetDialogState();
}

class _NutritionTargetDialogState extends State<NutritionTargetDialog> {
  late final _kcal = _field(widget.current.kcal);
  late final _protein = _field(widget.current.proteinG);
  late final _carbs = _field(widget.current.carbsG);
  late final _fat = _field(widget.current.fatG);
  bool _asked = false;

  static TextEditingController _field(int? v) =>
      TextEditingController(text: v?.toString() ?? '');

  @override
  void dispose() {
    for (final c in [_kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The number in [c]: (true, null) for an empty field, (false, null) for one
  /// that is no whole number from 1 to [max].
  static (bool, int?) _read(TextEditingController c, int max) {
    final text = c.text.trim();
    if (text.isEmpty) return (true, null);
    final n = int.tryParse(text);
    return n == null || n < 1 || n > max ? (false, null) : (true, n);
  }

  void _save() {
    final (okKcal, kcal) = _read(_kcal, kMaxTargetKcal);
    final (okProtein, protein) = _read(_protein, kMaxTargetGrams);
    final (okCarbs, carbs) = _read(_carbs, kMaxTargetGrams);
    final (okFat, fat) = _read(_fat, kMaxTargetGrams);
    if (!okKcal || !okProtein || !okCarbs || !okFat) {
      setState(() => _asked = true);
      return;
    }
    Navigator.of(context).pop(
      NutritionTargets(kcal: kcal, proteinG: protein, carbsG: carbs, fatG: fat),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    Widget field(
      String key,
      TextEditingController c,
      String label,
      String unit,
      int max,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: Key('nutrition_target_$key'),
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          errorText: _asked && !_read(c, max).$1
              ? l10n.trackersInvalidTarget
              : null,
          errorMaxLines: 3,
        ),
        onChanged: (_) {
          if (_asked) setState(() {});
        },
      ),
    );
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.healthNutritionTargetCalories),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          field('kcal', _kcal, s.calories, 'kcal', kMaxTargetKcal),
          field('protein', _protein, s.protein, 'g', kMaxTargetGrams),
          field('carbs', _carbs, s.carbs, 'g', kMaxTargetGrams),
          field('fat', _fat, s.fat, 'g', kMaxTargetGrams),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('nutrition_target_save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
