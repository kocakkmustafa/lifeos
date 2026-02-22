import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class LifeOnboarding extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onFinish;
  final VoidCallback onBack;

  const LifeOnboarding({super.key, required this.data, required this.onFinish, required this.onBack});

  @override
  State<LifeOnboarding> createState() => _LifeOnboardingState();
}

class _LifeOnboardingState extends State<LifeOnboarding> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text('Life & Goals', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            _buildField('What kind of person do you want to become?', widget.data.idealPerson, (v) => widget.data.idealPerson = v, maxLines: 3),
            _buildField('1-Year Goals', widget.data.goals1Y, (v) => widget.data.goals1Y = v, maxLines: 2),
            _buildField('3-Year Goals', widget.data.goals3Y, (v) => widget.data.goals3Y = v, maxLines: 2),
            _buildField('5-Year Goals', widget.data.goals5Y, (v) => widget.data.goals5Y = v, maxLines: 2),
            _buildField('10-Year Goals', widget.data.goals10Y, (v) => widget.data.goals10Y = v, maxLines: 2),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: widget.onBack, child: const Text('Back')),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      widget.onFinish();
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                  child: const Text('Save & Finish', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String initial, Function(String) onSave, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        initialValue: initial,
        maxLines: maxLines,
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
}
