import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/medications` — Claude Design V2.
///
/// Hero: serif başlık + italic AI line. Bugünün ilaç programı,
/// etkileşim uyarısı, supplement stack.
class MedicationDetailScreen extends ConsumerStatefulWidget {
  const MedicationDetailScreen({super.key});

  @override
  ConsumerState<MedicationDetailScreen> createState() =>
      _MedicationDetailScreenState();
}

class _MedicationDetailScreenState
    extends ConsumerState<MedicationDetailScreen> {
  final Map<String, bool> _toggleOverrides = {};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(selectedDateProvider);
    final medsAsync = ref.watch(medicationProvider(date));

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthMedTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthMedSupplementHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthTodaysScheduleTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 16),
          const AiCard(
            roleTag: 'AI KOÇ',
            body:
                '"Bugün 4 doz planlandı — Magnezyumu antibiyotikten 2 saat ayır."',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthTodaysScheduleHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          medsAsync.when(
            data: (meds) {
              if (meds.isEmpty) {
                return Text(AppLocalizations.of(context)!.healthNoMedsToday,
                    style: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkTertiary));
              }
              return Column(
                children: meds.map((m) => _medRow(context, m)).toList(),
              );
            },
            loading: () => const Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
            error: (e, _) => Text('Hata: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
          const SizedBox(height: LifeTokens.space5),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifeTokens.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: LifeTokens.accent.withValues(alpha: 0.30)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: LifeTokens.accent, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.healthInteractionWarning,
                          style: LifeType.body(context).copyWith(
                              color: LifeTokens.accent,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.of(context)!.healthInteractionWarningBody,
                        style: LifeType.caption(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthSupplementStackHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sabah stack',
                          style: LifeType.body(context)
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('D3 · Omega 3 · Magnezyum',
                          style: LifeType.caption(context)),
                    ],
                  ),
                ),
                const Icon(Icons.edit,
                    color: LifeTokens.inkTertiary, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _medRow(BuildContext context, MedicationScheduleModel med) {
    final isTaken = _toggleOverrides[med.id] ?? med.isTaken;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              med.type == 'supplement' ? Icons.spa : Icons.medication,
              size: 18,
              color: isTaken ? LifeTokens.success : LifeTokens.inkTertiary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.name,
                    style: LifeType.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                      decoration:
                          isTaken ? TextDecoration.lineThrough : null,
                      color: isTaken ? LifeTokens.inkTertiary : LifeTokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(med.dosage,
                      style: LifeType.caption(context)),
                ],
              ),
            ),
            Checkbox(
              value: isTaken,
              onChanged: _saving
                  ? null
                  : (val) async {
                      if (val == null) return;
                      setState(() {
                        _saving = true;
                        _toggleOverrides[med.id] = val;
                      });
                      try {
                        final date = ref.read(selectedDateProvider);
                        final key =
                            'meds_${date.year}_${date.month}_${date.day}';
                        final repo = ref.read(healthRepositoryProvider);
                        final meds = await repo.getMedications(date);
                        final updated = meds.map((m) {
                          if (m.id == med.id) {
                            return MedicationScheduleModel(
                              id: m.id,
                              name: m.name,
                              dosage: m.dosage,
                              scheduledTime: m.scheduledTime,
                              isTaken: val,
                              type: m.type,
                            );
                          }
                          return m;
                        }).toList();
                        await HiveService.healthV2CacheBox.put(
                          key,
                          {'list': updated.map((e) => e.toMap()).toList()},
                        );
                      } catch (e) {
                        if (!mounted) return;
                        setState(() {
                          _toggleOverrides.remove(med.id);
                        });
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(AppLocalizations.of(context)!
                                  .healthMedSaveFailedSnack(e.toString()))),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _saving = false;
                          });
                        }
                      }
                    },
              activeColor: LifeTokens.success,
            ),
          ],
        ),
      ),
    );
  }
}
