import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/vehicle/providers/vehicle_provider.dart';

class AddExpenseDialog extends ConsumerStatefulWidget {
  final String vehicleId;

  const AddExpenseDialog({
    super.key,
    required this.vehicleId,
  });

  @override
  ConsumerState<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends ConsumerState<AddExpenseDialog> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _expenseType = 'fuel';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.miscExpenseAmountRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(vehicleProvider.notifier).addExpense(
        widget.vehicleId,
        type: _expenseType,
        amount: double.parse(_amountController.text),
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.miscErrorWithDetail(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: GlassTheme.cardDecoration(radius: 20),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.miscExpenseDialogTitle,
                style: GlassTheme.headingSmall,
              ),
              const SizedBox(height: 20),
              Text(l10n.miscExpenseTypeLabel, style: GlassTheme.bodySmall),
              const SizedBox(height: 8),
              Container(
                decoration: GlassTheme.cardDecoration(),
                child: DropdownButton<String>(
                  value: _expenseType,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: [
                    ('fuel', l10n.miscExpenseTypeFuel),
                    ('service', l10n.miscExpenseTypeService),
                    ('insurance', l10n.miscExpenseTypeInsurance),
                    ('tax', l10n.miscExpenseTypeTax),
                    ('other', l10n.miscExpenseTypeOther),
                  ]
                      .map((e) => DropdownMenuItem(
                            value: e.$1,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(e.$2),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _expenseType = value);
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildTextField(l10n.miscExpenseAmountLabel, _amountController,
                  hint: '0.00', keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              Text(l10n.miscDateLabel, style: GlassTheme.bodySmall),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  decoration: GlassTheme.cardDecoration(),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 16, color: GlassTheme.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        _selectedDate.toString().split(' ')[0],
                        style: GlassTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildTextField(l10n.miscNoteLabel, _noteController,
                  hint: l10n.miscNoteOptionalHint, maxLines: 3),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: GlassTheme.primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            l10n.miscExpenseDialogTitle,
                            style: GlassTheme.headingSmall.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GlassTheme.bodySmall),
        const SizedBox(height: 6),
        Container(
          decoration: GlassTheme.cardDecoration(),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GlassTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GlassTheme.bodyMedium.copyWith(
                color: GlassTheme.textTertiary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }
}
