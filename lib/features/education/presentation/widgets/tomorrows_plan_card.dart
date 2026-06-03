import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/widgets/plan_generator_sheet.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class TomorrowsPlanCard extends ConsumerWidget {
  const TomorrowsPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(tomorrowPlanProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.next_plan_outlined,
                      color: LifeTokens.inkSecondary, size: 18),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.educationTomorrowPlanCardTitle,
                      style: LifeType.sectionLabel(context)),
                ],
              ),
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    useRootNavigator: true,
                    builder: (_) => const PlanGeneratorSheet(),
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(
                                LifeTokens.radiusSheet))),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.bolt,
                      size: 18, color: LifeTokens.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          planAsync.when(
            loading: () => const Center(
                child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                        color: LifeTokens.accent))),
            error: (e, s) => Text(AppLocalizations.of(context)!.educationTomorrowPlanLoadError(e),
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
            data: (plan) {
              if (plan == null || plan.items.isEmpty) {
                return _buildEmptyState(context, ref);
              }
              return _buildPlanList(context, plan);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context)!.educationTomorrowPlanEmpty,
            textAlign: TextAlign.center,
            style: LifeType.body(context).copyWith(
                color: LifeTokens.inkSecondary,
                fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
          LifeButton.accent(
            label: AppLocalizations.of(context)!.educationTomorrowPlanGenerateSmart,
            onPressed: () {
              showModalBottomSheet(
                context: context,
                useRootNavigator: true,
                builder: (_) => const PlanGeneratorSheet(),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(
                            LifeTokens.radiusSheet))),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.educationTomorrowPlanBudgetHint,
            textAlign: TextAlign.center,
            style: LifeType.caption(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanList(BuildContext context, EducationPlan plan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (plan.focusMode != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: LifeTokens.accent.withValues(alpha: 0.12),
                borderRadius:
                    BorderRadius.circular(LifeTokens.radiusPill),
              ),
              child: Text(
                AppLocalizations.of(context)!.educationTomorrowPlanFocus(plan.focusMode.toString().split('.').last),
                style: LifeType.caption(context).copyWith(
                    fontSize: 11,
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ...plan.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LifeTokens.bgPrimary,
                      border: Border.all(color: LifeTokens.line),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.school,
                        size: 14, color: LifeTokens.inkSecondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: LifeType.body(context).copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        Text('${item.plannedMinutes} dk',
                            style: LifeType.numCaption(context)),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle_outline,
                      color: LifeTokens.inkTertiary, size: 18),
                ],
              ),
            )),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: LifeTokens.accentSoft.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: LifeTokens.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.lightbulb_outline,
                  size: 16, color: LifeTokens.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.educationTomorrowPlanWhyDeadlineFirst,
                  style: LifeType.caption(context).copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
