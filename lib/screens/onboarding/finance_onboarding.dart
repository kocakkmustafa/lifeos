import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class FinanceOnboarding extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const FinanceOnboarding({super.key, required this.data, required this.onNext, required this.onBack});

  @override
  State<FinanceOnboarding> createState() => _FinanceOnboardingState();
}

class _FinanceOnboardingState extends State<FinanceOnboarding> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text('Finance Identity', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            _buildField('Financial Identity (e.g. Investor, Saver)', widget.data.financialIdentity, (v) => widget.data.financialIdentity = v),
            _buildField('Current Portfolio Balance (\$)', widget.data.portfolioBalance.toString(), (v) => widget.data.portfolioBalance = double.tryParse(v) ?? widget.data.portfolioBalance),
            _buildField('Monthly Income Baseline (\$)', widget.data.monthlyIncome.toString(), (v) => widget.data.monthlyIncome = double.tryParse(v) ?? widget.data.monthlyIncome),
            _buildField('Monthly Expense Baseline (\$)', widget.data.monthlyExpense.toString(), (v) => widget.data.monthlyExpense = double.tryParse(v) ?? widget.data.monthlyExpense),
            _buildDropdown('Risk Profile', ['Conservative', 'Moderate', 'Aggressive'], widget.data.riskProfile, (v) => widget.data.riskProfile = v!),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: widget.onBack, child: const Text('Back')),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      widget.onNext();
                    }
                  },
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String initial, Function(String) onSave) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        initialValue: initial,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        ),
        onSaved: (v) => onSave(v ?? ''),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: items.contains(value) ? value : items.first,
        dropdownColor: Colors.grey[850],
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
        onSaved: onChanged,
      ),
    );
  }
}
