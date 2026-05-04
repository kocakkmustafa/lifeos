import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/models/health/lab_panel.dart';
import 'package:lifeos/domain/models/health/lab_result.dart';
import 'package:lifeos/features/health/providers/lab_results_provider.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_results_screen.dart'
    show kPanelOptions, markersByPanel;
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// Bottom-sheet modal for adding a new panel + one or more marker readings.
class AddLabResultModal extends ConsumerStatefulWidget {
  const AddLabResultModal({super.key});

  @override
  ConsumerState<AddLabResultModal> createState() => _AddLabResultModalState();
}

class _AddLabResultModalState extends ConsumerState<AddLabResultModal> {
  String _panelType = 'lipid';
  DateTime _sampleDate = DateTime.now();
  final TextEditingController _labNameCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  /// markerId → entered value text. Empty/blank → skip on save.
  final Map<String, TextEditingController> _valueCtrls = {};

  @override
  void dispose() {
    _labNameCtrl.dispose();
    _notesCtrl.dispose();
    for (final c in _valueCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrlFor(String markerId) {
    return _valueCtrls.putIfAbsent(markerId, () => TextEditingController());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sampleDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _sampleDate = picked);
  }

  Future<void> _save() async {
    final repo = ref.read(labResultsRepositoryProvider);
    final identity = HiveService.readUserIdentity();
    final userSex = identity?['sex'] as String?;
    final userAge = (identity?['age'] as num?)?.toInt();
    final deviceId = await HiveService.getOrCreateDeviceId();
    final now = DateTime.now();

    final panelId = '${now.millisecondsSinceEpoch}-p';
    final entered = <LabResult>[];

    for (final entry in _valueCtrls.entries) {
      final raw = entry.value.text.trim().replaceAll(',', '.');
      if (raw.isEmpty) continue;
      final value = double.tryParse(raw);
      if (value == null) continue;
      final markerId = entry.key;
      final ref0 = repo.referenceFor(markerId);
      final unit = ref0?.unit ?? '-';
      final id = '${now.millisecondsSinceEpoch}-${markerId.hashCode}';
      entered.add(LabResult(
        id: id,
        sampleDate: _sampleDate,
        markerId: markerId,
        value: value,
        unit: unit,
        panelId: panelId,
        labName: _labNameCtrl.text.trim().isEmpty
            ? null
            : _labNameCtrl.text.trim(),
        deviceId: deviceId,
        createdAt: now,
        updatedAt: now,
      ));
    }

    if (entered.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('En az bir ölçüm girmelisin.'),
        ));
      }
      return;
    }

    final panel = LabPanel(
      id: panelId,
      sampleDate: _sampleDate,
      panelType: _panelType,
      labName: _labNameCtrl.text.trim().isEmpty
          ? null
          : _labNameCtrl.text.trim(),
      resultIds: entered.map((r) => r.id).toList(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      deviceId: deviceId,
      createdAt: now,
      updatedAt: now,
    );

    await repo.addPanel(panel);
    for (final r in entered) {
      await repo.addResult(r, userSex: userSex, userAge: userAge);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final markers = markersByPanel()[_panelType] ?? const [];
    final dateStr =
        '${_sampleDate.year}-${_two(_sampleDate.month)}-${_two(_sampleDate.day)}';

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4, AppSpace.s4, AppSpace.s2, AppSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Lab sonucu ekle',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Vazgeç'),
                  ),
                  FilledButton(
                    onPressed: _save,
                    child: const Text('Kaydet'),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: t.line),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpace.s4),
                children: [
                  Text('Panel türü',
                      style: AppTypography.label(color: t.inkTertiary)),
                  const SizedBox(height: AppSpace.s2),
                  Wrap(
                    spacing: AppSpace.s2,
                    runSpacing: AppSpace.s2,
                    children: [
                      for (final opt in kPanelOptions)
                        ChoiceChip(
                          label: Text(opt.label),
                          selected: _panelType == opt.key,
                          onSelected: (_) =>
                              setState(() => _panelType = opt.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tahlil tarihi',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(dateStr,
                                style:
                                    AppTypography.mono(size: 13)),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: TextField(
                          controller: _labNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Lab adı (opsiyonel)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text('Ölçümler',
                      style: AppTypography.label(color: t.inkTertiary)),
                  const SizedBox(height: AppSpace.s2),
                  if (markers.isEmpty)
                    Text(
                      'Bu panel için tanımlı marker yok — özel panel modu eklenmedi.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: t.inkTertiary),
                    )
                  else
                    ...markers.map((m) => _MarkerInputRow(
                          marker: m,
                          controller: _ctrlFor(m.id),
                        )),
                  const SizedBox(height: AppSpace.s4),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notlar (opsiyonel)',
                      hintText: 'Açlık süresi, ilaç, semptom...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}

class _MarkerInputRow extends StatelessWidget {
  final LabReferenceRange marker;
  final TextEditingController controller;
  const _MarkerInputRow({required this.marker, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker.nameTr,
                    style: Theme.of(context).textTheme.bodyMedium),
                Text(marker.unit,
                    style: AppTypography.mono(
                        size: 11, color: t.inkTertiary)),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: '—',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              style: AppTypography.mono(size: 14),
            ),
          ),
        ],
      ),
    );
  }
}
