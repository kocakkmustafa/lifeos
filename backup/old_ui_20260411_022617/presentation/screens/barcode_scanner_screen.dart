import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/nutrition/open_food_facts_service.dart';

/// Stub barcode scanner screen — uses manual text entry instead of camera.
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final _barcodeController = TextEditingController();
  final _service = OpenFoodFactsService();

  NutritionInfo? _result;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    final info = await _service.searchByBarcode(barcode);

    if (!mounted) return;

    setState(() {
      _loading = false;
      if (info != null) {
        _result = info;
      } else {
        _error = 'Ürün bulunamadı';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Barkod Tarama')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Barkod Numarası', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _barcodeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Barkod girin (ör. 3017620422003)',
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _loading ? null : _search,
                        icon: const Icon(Icons.search),
                        label: Text(_loading ? 'Aranıyor...' : 'Ara'),
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.warning),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(_error!, style: AppTextStyles.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ],
              if (_result != null) ...[
                const SizedBox(height: AppSpacing.md),
                _buildResultCard(_result!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(NutritionInfo info) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(info.productName, style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text('Besin Değerleri (100g)', style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.md),
          _MacroRow(label: 'Kalori', value: info.energyKcal, unit: 'kcal'),
          _MacroRow(label: 'Yağ', value: info.fat, unit: 'g'),
          _MacroRow(label: 'Karbonhidrat', value: info.carbohydrates, unit: 'g'),
          _MacroRow(label: 'Protein', value: info.proteins, unit: 'g'),
          _MacroRow(label: 'Lif', value: info.fiber, unit: 'g'),
          _MacroRow(label: 'Tuz', value: info.salt, unit: 'g'),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final double? value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value != null ? '${value!.toStringAsFixed(1)} $unit' : '—',
            style: AppTextStyles.bodyLarge,
          ),
        ],
      ),
    );
  }
}
