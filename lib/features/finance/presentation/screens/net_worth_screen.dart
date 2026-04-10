import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class _WorthItem {
  _WorthItem({required this.name, required this.amount});
  String name;
  double amount;
}

class NetWorthScreen extends StatefulWidget {
  const NetWorthScreen({super.key});

  @override
  State<NetWorthScreen> createState() => _NetWorthScreenState();
}

class _NetWorthScreenState extends State<NetWorthScreen> {
  final List<_WorthItem> _assets = [
    _WorthItem(name: 'Banka Hesabi', amount: 0),
    _WorthItem(name: 'Yatirim', amount: 0),
    _WorthItem(name: 'Gayrimenkul', amount: 0),
    _WorthItem(name: 'Arac', amount: 0),
  ];

  final List<_WorthItem> _liabilities = [
    _WorthItem(name: 'Kredi Karti', amount: 0),
    _WorthItem(name: 'Mortgage', amount: 0),
  ];

  double get _totalAssets =>
      _assets.fold<double>(0, (sum, item) => sum + item.amount);

  double get _totalLiabilities =>
      _liabilities.fold<double>(0, (sum, item) => sum + item.amount);

  double get _netWorth => _totalAssets - _totalLiabilities;

  Future<void> _showEditDialog(_WorthItem item) async {
    final controller =
        TextEditingController(text: item.amount > 0 ? item.amount.toStringAsFixed(2) : '');
    final nameController = TextEditingController(text: item.name);

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Duzenleme', style: AppTextStyles.titleSmall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Isim',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Tutar',
                prefixText: '\$ ',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Iptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Kaydet', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() {
        item.name = nameController.text.trim().isNotEmpty
            ? nameController.text.trim()
            : item.name;
        item.amount = double.tryParse(controller.text) ?? item.amount;
      });
    }
  }

  Future<void> _addItem({required bool isAsset}) async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          isAsset ? 'Varlik Ekle' : 'Borc Ekle',
          style: AppTextStyles.titleSmall,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Isim',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Tutar',
                prefixText: '\$ ',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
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

    if (result == true && nameController.text.trim().isNotEmpty) {
      setState(() {
        final item = _WorthItem(
          name: nameController.text.trim(),
          amount: double.tryParse(amountController.text) ?? 0,
        );
        if (isAsset) {
          _assets.add(item);
        } else {
          _liabilities.add(item);
        }
      });
    }
  }

  Widget _buildSection({
    required String title,
    required List<_WorthItem> items,
    required bool isAsset,
    required Color accentColor,
  }) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.titleSmall),
              IconButton(
                icon: Icon(Icons.add_circle_outline, color: accentColor),
                onPressed: () => _addItem(isAsset: isAsset),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ...items.map(
            (item) => InkWell(
              onTap: () => _showEditDialog(item),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: AppTextStyles.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '\$${item.amount.toStringAsFixed(2)}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(color: Color(0x29FFFFFF)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Toplam', style: AppTextStyles.bodySmall),
              Text(
                '\$${items.fold<double>(0, (s, i) => s + i.amount).toStringAsFixed(2)}',
                style: AppTextStyles.titleSmall.copyWith(color: accentColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Net Varlik')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _buildSection(
              title: 'Varliklar',
              items: _assets,
              isAsset: true,
              accentColor: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildSection(
              title: 'Borclar',
              items: _liabilities,
              isAsset: false,
              accentColor: AppColors.warning,
            ),
            const SizedBox(height: AppSpacing.lg),
            GlassCard(
              child: Column(
                children: [
                  Text('Net Varlik', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '\$${_netWorth.toStringAsFixed(2)}',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: _netWorth >= 0
                          ? AppColors.primary
                          : AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
