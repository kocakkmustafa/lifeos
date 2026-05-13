import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class PlanGeneratorSheet extends ConsumerStatefulWidget {
  const PlanGeneratorSheet({super.key});

  @override
  ConsumerState<PlanGeneratorSheet> createState() => _PlanGeneratorSheetState();
}

class _PlanGeneratorSheetState extends ConsumerState<PlanGeneratorSheet> {
  int _timeBudget = 60;
  PlanFocusMode _focusMode = PlanFocusMode.balanced;
  bool _includeRoutines = true;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AKILLI PLAN',
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text('Yarın için plan oluştur',
              style: LifeType.h1(context).copyWith(fontSize: 20)),
          const SizedBox(height: 16),
          Text('Zaman bütçesi: ${_timeBudget} dk',
              style: LifeType.body(context)
                  .copyWith(fontWeight: FontWeight.w600)),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LifeTokens.accent,
              inactiveTrackColor: LifeTokens.line,
              thumbColor: LifeTokens.accent,
              overlayColor:
                  LifeTokens.accent.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: _timeBudget.toDouble(),
              min: 15,
              max: 300,
              divisions: 19,
              label: '$_timeBudget dk',
              onChanged: (v) => setState(() => _timeBudget = v.toInt()),
            ),
          ),
          const Divider(color: LifeTokens.line, height: 16),
          Text('Odak modu',
              style: LifeType.body(context)
                  .copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: PlanFocusMode.values.map((mode) {
              final isSelected = mode == _focusMode;
              return ChoiceChip(
                label: Text(
                    mode.toString().split('.').last.toUpperCase()),
                selected: isSelected,
                onSelected: (v) => setState(() => _focusMode = mode),
                backgroundColor: LifeTokens.bgInset,
                selectedColor:
                    LifeTokens.accent.withValues(alpha: 0.18),
                side: BorderSide(
                    color: isSelected
                        ? LifeTokens.accent
                        : LifeTokens.line),
                labelStyle: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: isSelected
                        ? LifeTokens.accent
                        : LifeTokens.inkSecondary),
              );
            }).toList(),
          ),
          const Divider(color: LifeTokens.line, height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Rutin bloklarını dahil et',
                style: LifeType.body(context)),
            value: _includeRoutines,
            onChanged: (v) => setState(() => _includeRoutines = v),
            activeThumbColor: LifeTokens.accent,
          ),
          const SizedBox(height: 16),
          LifeButton.accent(
            label: _isGenerating ? 'Oluşturuluyor…' : 'Plan Oluştur',
            icon: Icons.auto_awesome,
            onPressed: _isGenerating ? null : _generate,
          ),
        ],
      ),
    );
  }

  Future<void> _generate() async {
    setState(() => _isGenerating = true);

    final service = ref.read(educationPlanningServiceProvider);
    final plan = await service.generatePlanForDate(
      date: DateTime.now().add(const Duration(days: 1)),
      timeBudgetMinutes: _timeBudget,
      focusMode: _focusMode,
      includeRoutines: _includeRoutines,
    );

    final repo = ref.read(educationPlanRepositoryProvider);
    await repo.save(plan);
    ref.invalidate(educationPlanProvider);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plan oluşturuldu!')));
    }
  }
}
