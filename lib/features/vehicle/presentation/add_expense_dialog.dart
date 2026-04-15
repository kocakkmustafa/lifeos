import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lutfen tutari girin')),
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
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const Text(
                'Harcama Ekle',
                style: GlassTheme.headingSmall,
              ),
              const SizedBox(height: 20),
              const Text('Harcama Tipi', style: GlassTheme.bodySmall),
              const SizedBox(height: 8),
              Container(
                decoration: GlassTheme.cardDecoration(),
                child: DropdownButton<String>(
                  value: _expenseType,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: [
                    ('fuel', 'Yakit'),
                    ('service', 'Bakim'),
                    ('insurance', 'Sigorta'),
                    ('tax', 'Vergi'),
                    ('other', 'Diger'),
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
              _buildTextField('Tutar (TL)', _amountController,
                  hint: '0.00', keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              const Text('Tarih', style: GlassTheme.bodySmall),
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
              _buildTextField('Not', _noteController,
                  hint: 'Isteğe bağlı not...', maxLines: 3),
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
                            'Harcama Ekle',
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
