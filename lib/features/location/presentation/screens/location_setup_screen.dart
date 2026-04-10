import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/location_providers.dart';

class LocationSetupScreen extends ConsumerWidget {
  const LocationSetupScreen({super.key});

  static const _locationTypes = [
    ('home', 'Ev', Icons.home),
    ('work', 'İş', Icons.work),
    ('gym', 'Spor Salonu', Icons.fitness_center),
    ('shopping', 'AVM', Icons.shopping_bag),
    ('custom', 'Diğer', Icons.place),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(activeLocationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Konumlar')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _addCurrentLocation(context, ref),
        child: const Icon(Icons.add_location_alt, color: AppColors.background),
      ),
      body: SafeArea(
        child: locationsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (locations) {
            if (locations.isEmpty) {
              return Center(
                child: Text(
                  'Henüz konum eklenmedi.\n+ butonuyla mevcut konumunu kaydet.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: locations.length,
              itemBuilder: (context, i) {
                final loc = locations[i] as UserLocation;
                final typeInfo = _locationTypes.firstWhere(
                  (t) => t.$1 == loc.locationType,
                  orElse: () => _locationTypes.last,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: GlassCard(
                    child: ListTile(
                      leading: Icon(typeInfo.$3, color: AppColors.primary),
                      title: Text(loc.name, style: AppTextStyles.titleMedium),
                      subtitle: Text(
                        '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
                        style: AppTextStyles.bodySmall,
                      ),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.delete, color: AppColors.tertiary),
                        onPressed: () async {
                          await ref
                              .read(locationDaoProvider)
                              .deleteLocation(loc.id);
                          ref.invalidate(activeLocationsProvider);
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _addCurrentLocation(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    String selectedType = 'home';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Yeni Konum Ekle', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Konum adı'),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: _locationTypes.map((t) {
                  return ChoiceChip(
                    label: Text(t.$2),
                    selected: selectedType == t.$1,
                    onSelected: (_) => setState(() => selectedType = t.$1),
                    selectedColor: AppColors.primary,
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: const Text('Mevcut Konumu Kaydet'),
                  onPressed: () async {
                    if (nameController.text.isEmpty) return;
                    try {
                      final permission =
                          await Geolocator.requestPermission();
                      if (permission == LocationPermission.denied ||
                          permission == LocationPermission.deniedForever) {
                        return;
                      }
                      final pos = await Geolocator.getCurrentPosition();
                      final userId =
                          await ref.read(currentUserIdProvider.future);
                      await ref.read(locationDaoProvider).insertLocation(
                            UserLocationsCompanion.insert(
                              userId: userId,
                              name: nameController.text,
                              locationType: selectedType,
                              latitude: pos.latitude,
                              longitude: pos.longitude,
                              createdAt: DateTime.now().toUtc(),
                            ),
                          );
                      ref.invalidate(activeLocationsProvider);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    } catch (e) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('Konum alınamadı: $e')),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
