import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';

class MedicationDetailScreen extends ConsumerStatefulWidget {
  const MedicationDetailScreen({super.key});

  @override
  ConsumerState<MedicationDetailScreen> createState() => _MedicationDetailScreenState();
}

class _MedicationDetailScreenState extends ConsumerState<MedicationDetailScreen> {
  // Local toggle state keyed by medication id
  final Map<String, bool> _toggleOverrides = {};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(selectedDateProvider);
    final medsAsync = ref.watch(medicationProvider(date));

    return Scaffold(
      appBar: AppBar(title: const Text('Medications & Supplements')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Today\'s Schedule',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            medsAsync.when(
              data: (meds) {
                if (meds.isEmpty) {
                  return const Text('No medications scheduled for today.');
                }
                return Column(
                  children: meds.map((med) => _buildMedCard(med)).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            const SizedBox(height: 24),
            // NEW SECTION: Interaction Warning
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Color(0xFFA84A3A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFA84A3A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFFA84A3A)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Interaction Warning',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFA84A3A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Potential interaction detected between Magnesium and Antibiotics if taken within 2 hours.',
                          style: TextStyle(
                              color: Color(0xFFA84A3A), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Text('Supplement Stack',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Card(
              child: ListTile(
                title: Text('Morning Stack'),
                subtitle: Text('Vitamin D3 - Omega 3 - Magnesium'),
                trailing: Icon(Icons.edit),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedCard(MedicationScheduleModel med) {
    final isTaken = _toggleOverrides[med.id] ?? med.isTaken;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          med.type == 'supplement' ? Icons.spa : Icons.medication,
          color: isTaken ? Color(0xFF6B8E5A) : Color(0xFF8A887F),
        ),
        title: Text(
          med.name,
          style: TextStyle(
            decoration: isTaken ? TextDecoration.lineThrough : null,
            color: isTaken ? Color(0xFF8A887F) : Colors.black,
          ),
        ),
        subtitle: Text(med.dosage),
        trailing: Checkbox(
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
                    // Revert optimistic toggle on failure
                    if (mounted) {
                      setState(() {
                        _toggleOverrides.remove(med.id);
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Failed to save medication status: $e')),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() {
                        _saving = false;
                      });
                    }
                  }
                },
          activeColor: Color(0xFF6B8E5A),
        ),
      ),
    );
  }
}
