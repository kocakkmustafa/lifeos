import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class EducationSettingsSheet extends ConsumerStatefulWidget {
  const EducationSettingsSheet({super.key});

  @override
  ConsumerState<EducationSettingsSheet> createState() =>
      _EducationSettingsSheetState();
}

class _EducationSettingsSheetState
    extends ConsumerState<EducationSettingsSheet> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(educationSettingsProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: settingsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent)),
        error: (e, s) => Text('Hata: $e',
            style: LifeType.body(context)
                .copyWith(color: LifeTokens.danger)),
        data: (settings) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.educationSettingsLabel,
                        style: LifeType.sectionLabel(context)),
                    const SizedBox(height: 6),
                    Text(AppLocalizations.of(context)!.educationSettingsTitle,
                        style:
                            LifeType.h1(context).copyWith(fontSize: 20)),
                  ],
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.close,
                        color: LifeTokens.inkSecondary, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Cloud Sync
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_sync_outlined,
                      color: LifeTokens.inkSecondary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.educationSettingsCloudBackupSync,
                            style: LifeType.body(context).copyWith(
                                fontWeight: FontWeight.w600)),
                        Text(
                            settings.cloudSyncEnabled
                                ? AppLocalizations.of(context)!.educationSettingsSyncActive
                                : AppLocalizations.of(context)!.educationSettingsDisabled,
                            style: LifeType.caption(context)),
                      ],
                    ),
                  ),
                  Switch(
                    value: settings.cloudSyncEnabled,
                    onChanged: (val) async {
                      await _updateSettings(
                          ref, settings.copyWith(cloudSyncEnabled: val));
                    },
                    activeThumbColor: LifeTokens.accent,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Daily Goal
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined,
                      color: LifeTokens.inkSecondary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.educationSettingsDailyStudyGoal,
                            style: LifeType.body(context).copyWith(
                                fontWeight: FontWeight.w600)),
                        Text(
                            AppLocalizations.of(context)!.educationSettingsMinutesForStreak(settings.minimumDailyMinutesForStreak),
                            style: LifeType.caption(context)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.edit,
                          color: LifeTokens.inkSecondary, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LifeTokens.space5),
            Text(AppLocalizations.of(context)!.educationSettingsDeveloperDebug,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.educationSettingsSimulatePremium,
                  style: LifeType.body(context)),
              value: settings.paywallTier == EducationPaywallTier.pro ||
                  settings.paywallTier == EducationPaywallTier.elite,
              onChanged: (val) async {
                final newTier = val
                    ? EducationPaywallTier.pro
                    : EducationPaywallTier.free;
                await _updateSettings(
                    ref, settings.copyWith(paywallTier: newTier));
              },
              activeThumbColor: LifeTokens.accent,
            ),
            const SizedBox(height: 12),
            if (_isSaving)
              const LinearProgressIndicator(
                  color: LifeTokens.accent,
                  backgroundColor: LifeTokens.line),
          ],
        ),
      ),
    );
  }

  Future<void> _updateSettings(
      WidgetRef ref, EducationSettings newSettings) async {
    setState(() => _isSaving = true);
    final repo = ref.read(educationSettingsRepositoryProvider);
    await repo.save(newSettings);
    ref.invalidate(educationSettingsProvider);
    if (mounted) setState(() => _isSaving = false);
  }
}
