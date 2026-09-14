import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class HydrationFrontScreen extends ConsumerStatefulWidget {
  const HydrationFrontScreen({super.key});

  @override
  ConsumerState<HydrationFrontScreen> createState() =>
      _HydrationFrontScreenState();
}

class _HydrationFrontScreenState extends ConsumerState<HydrationFrontScreen> {
  final _customMlCtrl = TextEditingController();

  @override
  void dispose() {
    _customMlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(hydrationFrontVMProvider(date));

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayHydrationTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Progress overview
          GlassSection(
            child: Column(
              children: [
                // Big number
                Text(
                  '${vm.totalMl}',
                  style: LifeType.numLarge(context).copyWith(fontSize: 48),
                ),
                // Hedef DÜZENLENEBİLİR (DEFTER L-019): eskiden sabit 3000
                // gösteriliyordu ve hiçbir ekrandan değiştirilemiyordu —
                // üstelik onboarding "hedef 2.5 L" diyordu. Artık kullanıcı
                // seçer, seçim Hive'da kalıcıdır.
                GestureDetector(
                  onTap: () => _editGoal(context, vm.targetMl),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        Text(
                          '/ ${vm.targetMl} ml',
                          style: LifeType.caption(
                            context,
                          ).copyWith(fontSize: 14),
                        ),
                        Icon(
                          Icons.edit_outlined,
                          size: 13,
                          color: LifePalette.of(context).inkTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Progress bar
                Stack(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: LifePalette.of(context).line,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: vm.progress.clamp(0.0, 1.0),
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: LifePalette.of(context).accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${(vm.progress * 100).toInt()}%',
                  style: LifeType.numCaption(context).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick add buttons
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todaySectionQuickAddShort,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _quickButton(context, 250, Icons.local_drink),
                      _quickButton(context, 500, Icons.water_drop),
                      _quickButton(context, 750, Icons.local_cafe),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Custom
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customMlCtrl,
                        keyboardType: TextInputType.number,
                        style: LifeType.numInline(context),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(
                            context,
                          )!.todayHydrationCustomMlHint,
                          hintStyle: LifeType.body(context).copyWith(
                            color: LifePalette.of(context).inkTertiary,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LifePalette.of(context).accent,
                        foregroundColor: LifePalette.of(context).bgPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final ml = int.tryParse(_customMlCtrl.text) ?? 0;
                        if (ml > 0) {
                          _addWater(ml);
                          _customMlCtrl.clear();
                        }
                      },
                      child: Text(
                        AppLocalizations.of(context)!.todayHydrationAddButton,
                        style: LifeType.body(context).copyWith(
                          color: LifePalette.of(context).bgPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // History log
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.todayHydrationTodaysLogHeader,
                        style: LifeType.sectionLabel(context),
                      ),
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.todayHydrationRecordCount(vm.entries.length),
                        style: LifeType.numCaption(
                          context,
                        ).copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (vm.entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)!.todayHydrationEmpty,
                        style: LifeType.caption(
                          context,
                        ).copyWith(color: LifePalette.of(context).inkTertiary),
                      ),
                    ),
                  )
                else
                  ...vm.entries.map(
                    (entry) => _EntryRow(
                      entry: entry,
                      onDelete: () => _deleteEntry(entry.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickButton(BuildContext context, int ml, IconData icon) {
    return GestureDetector(
      onTap: () => _addWater(ml),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Column(
          children: [
            Icon(icon, color: LifePalette.of(context).accent, size: 24),
            const SizedBox(height: 6),
            Text(
              '+$ml ml',
              style: LifeType.numCaption(context).copyWith(
                color: LifePalette.of(context).accent,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Hedef seçici — hazır kademeler (yaygın öneri aralığı 2-3.5 L).
  /// Uydurma "kişiye özel hesap" iddiası YOK: kullanıcı kendi seçer.
  Future<void> _editGoal(BuildContext context, int current) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                l10n.todayHydrationGoalTitle,
                style: LifeType.sectionLabel(sheetCtx),
              ),
            ),
            for (final ml in const [2000, 2500, 3000, 3500])
              ListTile(
                title: Text('$ml ml', style: LifeType.body(sheetCtx)),
                trailing: ml == current
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: LifePalette.of(context).accent,
                      )
                    : null,
                onTap: () => Navigator.of(sheetCtx).pop(ml),
              ),
          ],
        ),
      ),
    );
    if (picked != null && picked != current) {
      await setHydrationGoalMl(ref, picked);
    }
  }

  Future<void> _addWater(int ml) async {
    final date = ref.read(todayDateProvider);
    await ref
        .read(healthEntriesProvider(date).notifier)
        .addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.hydrationMl,
            value: ml.toDouble(),
            unit: 'ml',
            source: EntrySources.manual,
          ),
        );
  }

  Future<void> _deleteEntry(String id) async {
    final date = ref.read(todayDateProvider);
    await ref.read(healthEntriesProvider(date).notifier).deleteEntry(id);
  }
}

class _EntryRow extends StatelessWidget {
  final DailyEntry entry;
  final VoidCallback onDelete;

  const _EntryRow({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            Icons.water_drop,
            color: LifePalette.of(context).accent,
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '+${entry.value.toInt()} ml',
                  style: LifeType.numInline(
                    context,
                  ).copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                Text(
                  time,
                  style: LifeType.numCaption(context).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Icon(
              Icons.close,
              color: LifePalette.of(context).inkTertiary,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
