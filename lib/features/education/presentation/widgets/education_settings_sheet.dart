import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

class EducationSettingsSheet extends ConsumerStatefulWidget {
  const EducationSettingsSheet({super.key});

  @override
  ConsumerState<EducationSettingsSheet> createState() =>
      _EducationSettingsSheetState();
}

class _EducationSettingsSheetState
    extends ConsumerState<EducationSettingsSheet> {
  // Local state for optimistic updates or just watch provider
  // Since provider is FutureProvider, we might need a controller/notifier to update it.
  // We haven't implemented a SettingsNotifier yet, just a Repository.
  // Let's implement a simple save logic here.

  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(educationSettingsProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Text("Error: $e"),
        data: (settings) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Education Settings",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                    tooltip: 'Kapat',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 24),

            // Cloud Sync Section (Premium)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.cloud_sync, color: Colors.blue),
              ),
              title: const Text("Cloud Sync & Backup"),
              subtitle: Text(settings.cloudSyncEnabled
                  ? "Active (Last sync: Today)"
                  : "Disabled"),
              trailing: Switch(
                value: settings.cloudSyncEnabled,
                onChanged: (val) async {
                  await _updateSettings(
                      ref, settings.copyWith(cloudSyncEnabled: val));
                },
              ),
            ),

            const Divider(),

            // Daily Goal Section
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.timer, color: Colors.orange),
              ),
              title: const Text("Daily Study Goal"),
              subtitle: Text(
                  "${settings.minimumDailyMinutesForStreak} minutes for streak"),
              trailing: IconButton(
                tooltip: 'Düzenle',
                onPressed: () {
                  // Show number picker dialog (omitted for brevity)
                },
                icon: const Icon(Icons.edit, size: 20),
              ),
            ),

            const Divider(),

            // Debug / Tier Simulation
            const Text("Developer / Debug",
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            SwitchListTile(
              title: const Text("Simulate Premium (Pro)"),
              value: settings.paywallTier == EducationPaywallTier.pro ||
                  settings.paywallTier == EducationPaywallTier.elite,
              onChanged: (val) async {
                final newTier =
                    val ? EducationPaywallTier.pro : EducationPaywallTier.free;
                await _updateSettings(
                    ref, settings.copyWith(paywallTier: newTier));
              },
            ),

            const SizedBox(height: 24),
            if (_isSaving) const LinearProgressIndicator(),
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
    ref.invalidate(educationSettingsProvider); // Refresh UI
    setState(() => _isSaving = false);
  }
}
