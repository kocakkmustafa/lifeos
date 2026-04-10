import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/routines_providers.dart';

class CreateRoutineScreen extends ConsumerStatefulWidget {
  const CreateRoutineScreen({super.key, this.editRoutine});

  final Routine? editRoutine;

  @override
  ConsumerState<CreateRoutineScreen> createState() =>
      _CreateRoutineScreenState();
}

class _CreateRoutineScreenState extends ConsumerState<CreateRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _notesCtrl;

  String _frequency = 'daily';
  Set<int> _selectedDays = {};
  TimeOfDay? _scheduledTime;
  int _durationMinutes = 15;
  String _unit = 'min';
  int? _dashboardId;

  bool _saving = false;

  static const _dayLabels = ['Pzt', 'Sal', 'Car', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  void initState() {
    super.initState();
    final r = widget.editRoutine;
    _titleCtrl = TextEditingController(text: r?.title ?? '');
    _descCtrl = TextEditingController(text: r?.description ?? '');
    _notesCtrl = TextEditingController(text: r?.notes ?? '');

    if (r != null) {
      _frequency = r.frequency;
      _durationMinutes = r.durationMinutes;
      _unit = r.unit;
      _dashboardId = r.dashboardId;

      try {
        final days = (jsonDecode(r.daysOfWeek) as List).cast<int>();
        _selectedDays = days.toSet();
      } catch (_) {}

      if (r.scheduledTime != null) {
        final parts = r.scheduledTime!.split(':');
        if (parts.length == 2) {
          _scheduledTime = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 8,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editRoutine != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Rutini Duzenle' : 'Yeni Rutin'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // Title
              _buildTextField(
                controller: _titleCtrl,
                label: 'Baslik',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Baslik gerekli' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              // Description
              _buildTextField(
                controller: _descCtrl,
                label: 'Aciklama',
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Frequency
              Text('Siklik', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    _freqChip('Gunluk', 'daily'),
                    const SizedBox(width: AppSpacing.sm),
                    _freqChip('Haftalik', 'weekly'),
                    const SizedBox(width: AppSpacing.sm),
                    _freqChip('Aylik', 'monthly'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Days of week (only for weekly)
              if (_frequency == 'weekly') ...[
                Text('Gunler', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: List.generate(7, (i) {
                    final dayNum = i + 1;
                    final selected = _selectedDays.contains(dayNum);
                    return ChoiceChip(
                      label: Text(_dayLabels[i]),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: AppTextStyles.bodySmall.copyWith(
                        color: selected
                            ? AppColors.background
                            : AppColors.textPrimary,
                      ),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _selectedDays.add(dayNum);
                          } else {
                            _selectedDays.remove(dayNum);
                          }
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Time picker
              Text('Zamanlama (opsiyonel)', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: _pickTime,
                child: GlassCard(
                  child: Row(
                    children: [
                      Icon(Icons.access_time, color: AppColors.secondary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _scheduledTime != null
                            ? '${_scheduledTime!.hour.toString().padLeft(2, '0')}:${_scheduledTime!.minute.toString().padLeft(2, '0')}'
                            : 'Saat sec',
                        style: AppTextStyles.bodyLarge,
                      ),
                      const Spacer(),
                      if (_scheduledTime != null)
                        GestureDetector(
                          onTap: () =>
                              setState(() => _scheduledTime = null),
                          child: Icon(Icons.close,
                              size: 18, color: AppColors.textTertiary),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Duration + Unit
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sure', style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: DropdownButton<int>(
                            value: _durationMinutes,
                            isExpanded: true,
                            dropdownColor: AppColors.surface,
                            underline: const SizedBox.shrink(),
                            style: AppTextStyles.bodyLarge,
                            items: [5, 10, 15, 20, 30, 45, 60, 90, 120]
                                .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text('$d'),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _durationMinutes = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Birim', style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: DropdownButton<String>(
                            value: _unit,
                            isExpanded: true,
                            dropdownColor: AppColors.surface,
                            underline: const SizedBox.shrink(),
                            style: AppTextStyles.bodyLarge,
                            items: const [
                              DropdownMenuItem(
                                  value: 'min', child: Text('Dakika')),
                              DropdownMenuItem(
                                  value: 'saat', child: Text('Saat')),
                              DropdownMenuItem(
                                  value: 'adet', child: Text('Adet')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _unit = v);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Dashboard ID (simple text input for now)
              Text('Dashboard ID (opsiyonel)',
                  style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: TextFormField(
                  initialValue: _dashboardId?.toString() ?? '',
                  style: AppTextStyles.bodyLarge,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Dashboard numarasi',
                    hintStyle: AppTextStyles.bodySmall,
                    border: InputBorder.none,
                  ),
                  onChanged: (v) {
                    _dashboardId = int.tryParse(v.trim());
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Notes
              _buildTextField(
                controller: _notesCtrl,
                label: 'Notlar',
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Save
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : Text(isEditing ? 'Guncelle' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _freqChip(String label, String value) {
    final selected = _frequency == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _frequency = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: selected ? AppColors.background : AppColors.textPrimary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: TextFormField(
            controller: controller,
            style: AppTextStyles.bodyLarge,
            maxLines: maxLines,
            validator: validator,
            decoration: InputDecoration(
              hintText: '$label girin',
              hintStyle: AppTextStyles.bodySmall,
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() => _scheduledTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final userId = await ref.read(currentUserIdProvider.future);
      final dao = ref.read(routinesDaoProvider);

      final timeStr = _scheduledTime != null
          ? '${_scheduledTime!.hour.toString().padLeft(2, '0')}:${_scheduledTime!.minute.toString().padLeft(2, '0')}'
          : null;

      final companion = RoutinesCompanion(
        userId: Value(userId),
        title: Value(_titleCtrl.text.trim()),
        description: Value(_descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim()),
        frequency: Value(_frequency),
        daysOfWeek: Value(jsonEncode(_selectedDays.toList()..sort())),
        scheduledTime: Value(timeStr),
        durationMinutes: Value(_durationMinutes),
        unit: Value(_unit),
        notes: Value(
            _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim()),
        dashboardId: Value(_dashboardId),
        isActive: const Value(true),
        createdAt: Value(DateTime.now().toUtc()),
      );

      if (widget.editRoutine != null) {
        await dao.updateRoutine(companion, widget.editRoutine!.id);
      } else {
        await dao.insertRoutine(companion);
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kaydedilemedi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
