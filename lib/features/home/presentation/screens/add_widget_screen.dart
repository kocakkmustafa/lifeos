import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/dashboard_providers.dart';

class AddWidgetScreen extends ConsumerStatefulWidget {
  const AddWidgetScreen({super.key, required this.dashboardId});

  final int dashboardId;

  @override
  ConsumerState<AddWidgetScreen> createState() => _AddWidgetScreenState();
}

class _AddWidgetScreenState extends ConsumerState<AddWidgetScreen> {
  String? _selectedType;

  // Config controllers
  final _labelController = TextEditingController();
  final _valueController = TextEditingController();
  final _textController = TextEditingController();
  final _dateController = TextEditingController();

  static const _widgetTypes = [
    _WidgetTypeInfo(
      type: 'metric',
      icon: Icons.show_chart,
      label: 'Metrik',
      description: 'Tek sayı + trend oku',
    ),
    _WidgetTypeInfo(
      type: 'streak',
      icon: Icons.local_fire_department,
      label: 'Seri',
      description: 'Gün sayacı',
    ),
    _WidgetTypeInfo(
      type: 'progress',
      icon: Icons.donut_small,
      label: 'İlerleme',
      description: 'Yüzde çubuğu',
    ),
    _WidgetTypeInfo(
      type: 'checklist',
      icon: Icons.checklist,
      label: 'Kontrol Listesi',
      description: 'Mini görev listesi',
    ),
    _WidgetTypeInfo(
      type: 'chart',
      icon: Icons.insert_chart_outlined,
      label: 'Grafik',
      description: 'Basit sparkline',
    ),
    _WidgetTypeInfo(
      type: 'countdown',
      icon: Icons.timer,
      label: 'Geri Sayım',
      description: 'Tarihe kalan gün',
    ),
    _WidgetTypeInfo(
      type: 'habit_grid',
      icon: Icons.grid_on,
      label: 'Alışkanlık Grid',
      description: '30 günlük ızgara',
    ),
    _WidgetTypeInfo(
      type: 'timer',
      icon: Icons.hourglass_empty,
      label: 'Zamanlayıcı',
      description: 'Başlat/Durdur sayacı',
    ),
    _WidgetTypeInfo(
      type: 'custom_text',
      icon: Icons.text_fields,
      label: 'Metin',
      description: 'Özel metin gösterimi',
    ),
  ];

  @override
  void dispose() {
    _labelController.dispose();
    _valueController.dispose();
    _textController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _selectedType == null ? 'Widget Ekle' : 'Yapılandır',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selectedType != null) {
              setState(() => _selectedType = null);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: _selectedType == null
            ? _buildTypeGrid()
            : _buildConfigForm(),
      ),
    );
  }

  Widget _buildTypeGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.2,
      ),
      itemCount: _widgetTypes.length,
      itemBuilder: (context, i) {
        final info = _widgetTypes[i];
        return GestureDetector(
          onTap: () => setState(() => _selectedType = info.type),
          child: GlassCard(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(info.icon, color: AppColors.primary, size: 32),
                const SizedBox(height: AppSpacing.sm),
                Text(info.label, style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  info.description,
                  style: AppTextStyles.labelSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConfigForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Common: label
          if (_selectedType != 'custom_text') ...[
            Text('Etiket', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            _buildTextField(_labelController, 'Etiket gir...'),
            const SizedBox(height: AppSpacing.md),
          ],

          // Type-specific fields
          ..._buildTypeFields(),

          const SizedBox(height: AppSpacing.xxl),

          // Save
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Ekle',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.background,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTypeFields() {
    return switch (_selectedType) {
      'metric' => [
          Text('Başlangıç Değeri', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(_valueController, '0',
              keyboardType: TextInputType.number),
        ],
      'streak' => [
          Text('Başlangıç Gün', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(_valueController, '0',
              keyboardType: TextInputType.number),
        ],
      'progress' => [
          Text('Yüzde (%)', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(_valueController, '0',
              keyboardType: TextInputType.number),
        ],
      'countdown' => [
          Text('Hedef Tarih (YYYY-MM-DD)', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(_dateController, '2026-12-31'),
        ],
      'custom_text' => [
          Text('Metin', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(_textController, 'Metninizi yazın...'),
        ],
      _ => [],
    };
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMedium,
        filled: true,
        fillColor: AppColors.surfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderActive),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final type = _selectedType!;
    final label = _labelController.text.trim();

    final config = <String, dynamic>{};

    switch (type) {
      case 'metric':
        config['label'] = label.isEmpty ? 'Metrik' : label;
        config['value'] =
            double.tryParse(_valueController.text) ?? 0;
        config['trend'] = 0.0;
      case 'streak':
        config['days'] =
            int.tryParse(_valueController.text) ?? 0;
      case 'progress':
        config['label'] = label.isEmpty ? 'İlerleme' : label;
        config['percentage'] =
            double.tryParse(_valueController.text) ?? 0;
      case 'checklist':
        config['items'] = <Map<String, dynamic>>[];
      case 'chart':
        config['label'] = label.isEmpty ? 'Grafik' : label;
        config['values'] = <double>[];
      case 'countdown':
        config['label'] = label.isEmpty ? 'Geri Sayım' : label;
        config['targetDate'] = _dateController.text.isNotEmpty
            ? _dateController.text
            : DateTime.now()
                .toUtc()
                .add(const Duration(days: 30))
                .toIso8601String();
      case 'habit_grid':
        config['label'] = label.isEmpty ? 'Alışkanlık' : label;
        config['completedDays'] = <int>[];
      case 'timer':
        config['label'] = label.isEmpty ? 'Zamanlayıcı' : label;
      case 'custom_text':
        config['text'] = _textController.text;
    }

    await ref.read(dashboardDaoProvider).insertWidget(
          DashboardWidgetsCompanion.insert(
            dashboardId: widget.dashboardId,
            widgetType: type,
            configJson: Value(jsonEncode(config)),
            createdAt: DateTime.now().toUtc(),
          ),
        );

    ref.invalidate(dashboardWidgetsProvider(widget.dashboardId));

    if (mounted) Navigator.of(context).pop();
  }
}

class _WidgetTypeInfo {
  const _WidgetTypeInfo({
    required this.type,
    required this.icon,
    required this.label,
    required this.description,
  });

  final String type;
  final IconData icon;
  final String label;
  final String description;
}
