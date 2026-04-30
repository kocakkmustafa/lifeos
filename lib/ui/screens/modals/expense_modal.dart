import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';
import 'package:lifeos/ui/widgets/modal/bottom_sheet_modal.dart';

/// Detail Flow #2 — Add expense / income / transfer with numeric keypad.
/// On save: appends to encrypted Hive `finance_transactions` list.
class ExpenseModal extends StatefulWidget {
  const ExpenseModal({super.key});

  static Future<void> show(BuildContext context) =>
      BottomSheetModal.show<void>(context, child: const ExpenseModal());

  @override
  State<ExpenseModal> createState() => _ExpenseModalState();
}

class _ExpenseModalState extends State<ExpenseModal> {
  String _amount = '0';
  String _kind = 'expense';
  String _category = 'food';

  static const _kinds = ['expense', 'income', 'transfer'];
  static const _kindLabels = ['Gider', 'Gelir', 'Transfer'];
  static const _categories = [
    ('food', 'Yemek', Icons.restaurant_outlined),
    ('transport', 'Ulaşım', Icons.directions_bus_outlined),
    ('entertainment', 'Eğlence', Icons.movie_outlined),
    ('shopping', 'Alışveriş', Icons.shopping_bag_outlined),
    ('bills', 'Faturalar', Icons.receipt_outlined),
    ('health', 'Sağlık', Icons.medical_services_outlined),
    ('education', 'Eğitim', Icons.school_outlined),
    ('other', 'Diğer', Icons.category_outlined),
  ];

  void _key(String k) {
    setState(() {
      if (k == '⌫') {
        _amount = _amount.length > 1 ? _amount.substring(0, _amount.length - 1) : '0';
      } else if (k == ',') {
        if (!_amount.contains(',')) _amount = '$_amount,';
      } else {
        _amount = _amount == '0' ? k : '$_amount$k';
      }
    });
  }

  void _save() {
    final value = double.tryParse(_amount.replaceAll(',', '.')) ?? 0;
    if (value <= 0) {
      Navigator.of(context).pop();
      return;
    }
    final raw = HiveService.readBox('finance_transactions');
    final existing = raw is List
        ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    existing.add({
      'id': 'tx_${DateTime.now().millisecondsSinceEpoch}',
      'amount': _kind == 'expense' ? -value : value,
      'kind': _kind,
      'category': _category,
      'currency': 'TRY',
      'createdAt': DateTime.now().toIso8601String(),
    });
    HiveService.writeBox('finance_transactions', existing);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return BottomSheetModal(
      title: 'İşlem ekle',
      onSave: _save,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type segment
          Container(
            decoration: BoxDecoration(
              color: t.bgInset,
              borderRadius: AppRadius.brMd,
            ),
            child: Row(
              children: List.generate(_kinds.length, (i) {
                final active = _kinds[i] == _kind;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _kind = _kinds[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: active ? t.bgPrimary : Colors.transparent,
                        borderRadius: AppRadius.brSm,
                        border: active
                            ? Border.all(color: t.line)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _kindLabels[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400,
                          color:
                              active ? t.inkPrimary : t.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpace.s5),
          // Big amount display
          Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '₺',
                    style: TextStyle(
                      fontSize: 28,
                      color: t.inkTertiary,
                    ),
                  ),
                  TextSpan(
                    text: _amount,
                    style: AppTypography.mono(
                      size: 48,
                      weight: FontWeight.w500,
                      color: t.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s5),
          const SectionHeader('Kategori'),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpace.s2,
            crossAxisSpacing: AppSpace.s2,
            childAspectRatio: 1,
            children: _categories.map((c) {
              final active = c.$1 == _category;
              return GestureDetector(
                onTap: () => setState(() => _category = c.$1),
                child: Container(
                  decoration: BoxDecoration(
                    color: active ? t.accentSoft : t.bgElevated,
                    borderRadius: AppRadius.brMd,
                    border: Border.all(
                      color: active ? t.accent : t.line,
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(c.$3, size: 22,
                          color: active ? t.accent : t.inkSecondary),
                      const SizedBox(height: 4),
                      Text(c.$2,
                          style: TextStyle(
                              fontSize: 11,
                              color:
                                  active ? t.accent : t.inkSecondary)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpace.s5),
          // Numeric keypad
          _NumericKeypad(onKey: _key),
        ],
      ),
    );
  }
}

class _NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onKey;
  const _NumericKeypad({required this.onKey});

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    [',', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Column(
      children: _keys.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: row
                .map((k) => Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => onKey(k),
                          borderRadius: AppRadius.brMd,
                          child: Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: t.bgElevated,
                              borderRadius: AppRadius.brMd,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              k,
                              style: AppTypography.mono(
                                  size: 22,
                                  weight: FontWeight.w400,
                                  color: t.inkPrimary),
                            ),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        );
      }).toList(),
    );
  }
}
