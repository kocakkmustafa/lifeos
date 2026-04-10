import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../today/presentation/screens/app_shell.dart';
import '../../domain/entities/onboarding_state.dart';
import '../providers/onboarding_providers.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (state.currentStep + 1) / OnboardingState.totalSteps,
                backgroundColor: AppColors.surfaceHigh,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Step content
              Expanded(
                child: switch (state.currentStep) {
                  0 => _WelcomeStep(),
                  1 => _NameStep(notifier: notifier, state: state),
                  2 => _FocusAreasStep(notifier: notifier, state: state),
                  3 => _PermissionsStep(),
                  4 => _ReadyStep(),
                  _ => const SizedBox.shrink(),
                },
              ),

              // Navigation buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (state.currentStep > 0)
                    TextButton(
                      onPressed: notifier.prevStep,
                      child: const Text('Geri'),
                    )
                  else
                    const SizedBox.shrink(),
                  FilledButton(
                    onPressed: () => _handleNext(context, ref, state, notifier),
                    child: Text(
                      state.currentStep == OnboardingState.totalSteps - 1
                          ? 'Başla!'
                          : 'Devam',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleNext(
    BuildContext context,
    WidgetRef ref,
    OnboardingState state,
    OnboardingNotifier notifier,
  ) async {
    if (state.currentStep < OnboardingState.totalSteps - 1) {
      notifier.nextStep();
    } else {
      // Complete onboarding
      final db = ref.read(databaseProvider);
      await completeOnboarding(db, state);
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const AppShell()),
        );
      }
    }
  }
}

class _WelcomeStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 64, color: AppColors.primary),
          const SizedBox(height: AppSpacing.lg),
          Text('Hoş geldin', style: AppTextStyles.displayLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'LifeOS hayatının her alanını\ntek bir yerden yönetir.',
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({required this.notifier, required this.state});
  final OnboardingNotifier notifier;
  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sana nasıl hitap edelim?',
                style: AppTextStyles.headlineMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: notifier.setName,
              decoration: const InputDecoration(
                hintText: 'İsim',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: (v) => notifier.setAge(int.tryParse(v)),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Yaş (opsiyonel)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusAreasStep extends StatelessWidget {
  const _FocusAreasStep({required this.notifier, required this.state});
  final OnboardingNotifier notifier;
  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Neye odaklanmak istiyorsun?',
            style: AppTextStyles.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text('En fazla 3 alan seç.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: ListView.builder(
            itemCount: OnboardingState.availableAreas.length,
            itemBuilder: (context, i) {
              final area = OnboardingState.availableAreas[i];
              final selected = state.focusAreas.contains(area);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GlassCard(
                  active: selected,
                  child: ListTile(
                    title: Text(area, style: AppTextStyles.bodyLarge),
                    trailing: selected
                        ? const Icon(Icons.check_circle,
                            color: AppColors.primary)
                        : const Icon(Icons.circle_outlined),
                    onTap: () => notifier.toggleArea(area),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PermissionsStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.security, size: 48, color: AppColors.secondary),
          const SizedBox(height: AppSpacing.lg),
          Text('İzinler', style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.md),
          _PermTile(
            icon: Icons.location_on,
            title: 'Konum',
            subtitle: 'Bağlamsal öneriler için',
          ),
          _PermTile(
            icon: Icons.notifications,
            title: 'Bildirimler',
            subtitle: 'Hatırlatıcılar ve özetler',
          ),
        ],
      ),
    );
  }
}

class _PermTile extends StatelessWidget {
  const _PermTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        child: ListTile(
          leading: Icon(icon, color: AppColors.secondary),
          title: Text(title, style: AppTextStyles.bodyLarge),
          subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _ReadyStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.rocket_launch, size: 64, color: AppColors.primary),
          const SizedBox(height: AppSpacing.lg),
          Text('Hazırsın!', style: AppTextStyles.displayLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Hayatını optimize etmeye başla.',
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
