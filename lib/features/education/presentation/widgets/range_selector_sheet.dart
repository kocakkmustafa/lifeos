import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class RangeSelectorSheet extends ConsumerWidget {
  const RangeSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rangeState = ref.watch(educationRangeProvider);
    final notifier = ref.read(educationRangeProvider.notifier);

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
          Text(AppLocalizations.of(context)!.educationRangeLabel, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.educationRangeSelectTitle,
              style: LifeType.h1(context).copyWith(fontSize: 20)),
          const SizedBox(height: 16),
          Center(
            child: SegmentedButton<TimeRangeType>(
              segments: [
                ButtonSegment(
                  value: TimeRangeType.week,
                  label: Text(AppLocalizations.of(context)!.educationRangeWeek),
                  icon: const Icon(Icons.calendar_view_week),
                ),
                ButtonSegment(
                  value: TimeRangeType.month,
                  label: Text(AppLocalizations.of(context)!.educationRangeMonth),
                  icon: const Icon(Icons.calendar_view_month),
                ),
                ButtonSegment(
                  value: TimeRangeType.year,
                  label: Text(AppLocalizations.of(context)!.educationRangeYear),
                  icon: const Icon(Icons.calendar_today),
                ),
              ],
              selected: {rangeState.type},
              onSelectionChanged: (Set<TimeRangeType> newSelection) {
                notifier.setRangeType(newSelection.first);
              },
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return LifeTokens.accent;
                  }
                  return LifeTokens.bgInset;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return LifeTokens.bgPrimary;
                  }
                  return LifeTokens.inkSecondary;
                }),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildDatePicker(context, rangeState, notifier),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDatePicker(
    BuildContext context,
    PlatformDateRange state,
    EducationRangeNotifier notifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => notifier.previous(),
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.chevron_left,
                color: LifeTokens.inkSecondary),
          ),
        ),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: state.anchor,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              notifier.setAnchor(picked);
            }
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              border: Border.all(color: LifeTokens.line),
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month,
                    size: 16, color: LifeTokens.inkSecondary),
                const SizedBox(width: 8),
                Text(_rangeLabel(state),
                    style: LifeType.body(context)
                        .copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        InkWell(
          onTap: () => notifier.next(),
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.chevron_right,
                color: LifeTokens.inkSecondary),
          ),
        ),
      ],
    );
  }

  String _rangeLabel(PlatformDateRange state) {
    final start = state.start;
    final end = state.end;
    if (state.type == TimeRangeType.week) {
      return '${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}';
    } else if (state.type == TimeRangeType.month) {
      return DateFormat('MMMM yyyy').format(start);
    } else {
      return DateFormat('yyyy').format(start);
    }
  }
}
