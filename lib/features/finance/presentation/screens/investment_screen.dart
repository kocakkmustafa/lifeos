import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class _Holding {
  _Holding({
    required this.name,
    required this.quantity,
    required this.costPerUnit,
    this.currentPrice = 0,
  });

  String name;
  double quantity;
  double costPerUnit;
  double currentPrice;

  double get totalCost => quantity * costPerUnit;
  double get totalValue => quantity * currentPrice;
  double get profitLoss => totalValue - totalCost;
  double get profitLossPercent => totalCost > 0 ? (profitLoss / totalCost) * 100 : 0;
}

class InvestmentScreen extends StatefulWidget {
  const InvestmentScreen({super.key});

  @override
  State<InvestmentScreen> createState() => _InvestmentScreenState();
}

class _InvestmentScreenState extends State<InvestmentScreen> {
  final List<_Holding> _holdings = [];

  double get _totalCost =>
      _holdings.fold<double>(0, (s, h) => s + h.totalCost);

  double get _totalValue =>
      _holdings.fold<double>(0, (s, h) => s + h.totalValue);

  double get _overallPL => _totalValue - _totalCost;

  double get _overallPLPercent =>
      _totalCost > 0 ? (_overallPL / _totalCost) * 100 : 0;

  Future<void> _addHolding() async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Yatirim Ekle', style: AppTextStyles.titleSmall),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Varlik Adi',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: qtyCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Adet',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: costCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Birim Maliyet',
                  prefixText: '\$ ',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Guncel Fiyat',
                  prefixText: '\$ ',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Iptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Ekle', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        _holdings.add(_Holding(
          name: nameCtrl.text.trim(),
          quantity: double.tryParse(qtyCtrl.text) ?? 0,
          costPerUnit: double.tryParse(costCtrl.text) ?? 0,
          currentPrice: double.tryParse(priceCtrl.text) ?? 0,
        ));
      });
    }
  }

  Color _plColor(double value) =>
      value >= 0 ? AppColors.primary : AppColors.warning;

  String _plSign(double value) => value >= 0 ? '+' : '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Yatirimlar')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _addHolding,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: _holdings.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up,
                        size: 48, color: AppColors.textTertiary),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Henuz yatirim eklenmedi',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  // Portfolio summary
                  GlassCard(
                    child: Column(
                      children: [
                        Text('Portfoy Ozeti', style: AppTextStyles.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStat(
                              'Toplam Deger',
                              '\$${_totalValue.toStringAsFixed(2)}',
                              AppColors.secondary,
                            ),
                            _buildStat(
                              'Toplam Maliyet',
                              '\$${_totalCost.toStringAsFixed(2)}',
                              AppColors.textSecondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${_plSign(_overallPL)}\$${_overallPL.abs().toStringAsFixed(2)}',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: _plColor(_overallPL),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '(${_plSign(_overallPLPercent)}${_overallPLPercent.toStringAsFixed(1)}%)',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: _plColor(_overallPLPercent),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Holdings list
                  ...List.generate(_holdings.length, (i) {
                    final h = _holdings[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(h.name,
                                      style: AppTextStyles.bodyMedium,
                                      overflow: TextOverflow.ellipsis),
                                ),
                                Text(
                                  '\$${h.totalValue.toStringAsFixed(2)}',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Text(
                                  '${h.quantity} adet @ \$${h.costPerUnit.toStringAsFixed(2)}',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${_plSign(h.profitLoss)}\$${h.profitLoss.abs().toStringAsFixed(2)} (${_plSign(h.profitLossPercent)}${h.profitLossPercent.toStringAsFixed(1)}%)',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: _plColor(h.profitLoss),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textTertiary,
        )),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.bodyMedium.copyWith(color: color)),
      ],
    );
  }
}
