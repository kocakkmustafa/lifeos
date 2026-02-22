import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class HealthOnboarding extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;

  const HealthOnboarding({super.key, required this.data, required this.onNext});

  @override
  State<HealthOnboarding> createState() => _HealthOnboardingState();
}

class _HealthOnboardingState extends State<HealthOnboarding> {
  final _formKey = GlobalKey<FormState>();

  void _calculateMetrics() {
    double w = widget.data.weight;
    double h = widget.data.height;
    int a = widget.data.age;
    
    if (widget.data.gender == 'Male') {
      widget.data.bmr = 88.362 + (13.397 * w) + (4.799 * h) - (5.677 * a);
    } else {
      widget.data.bmr = 447.593 + (9.247 * w) + (3.098 * h) - (4.330 * a);
    }
    
    widget.data.targetWater = w * 0.033;
    
    String goal = widget.data.fitnessGoal.toLowerCase();
    if (goal.contains('lose')) {
      widget.data.targetCalories = (widget.data.bmr * 1.2 - 500).round();
      widget.data.targetMacros = '40% Protein, 30% Carbs, 30% Fat';
    } else if (goal.contains('gain')) {
      widget.data.targetCalories = (widget.data.bmr * 1.2 + 500).round();
      widget.data.targetMacros = '30% Protein, 50% Carbs, 20% Fat';
    } else {
      widget.data.targetCalories = (widget.data.bmr * 1.2).round();
      widget.data.targetMacros = '30% Protein, 40% Carbs, 30% Fat';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text('Health Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            _buildField('Age', widget.data.age.toString(), (v) => widget.data.age = int.tryParse(v) ?? widget.data.age),
            _buildDropdown('Gender', ['Male', 'Female', 'Other'], widget.data.gender, (v) => widget.data.gender = v!),
            _buildField('Height (cm)', widget.data.height.toString(), (v) => widget.data.height = double.tryParse(v) ?? widget.data.height),
            _buildField('Weight (kg)', widget.data.weight.toString(), (v) => widget.data.weight = double.tryParse(v) ?? widget.data.weight),
            _buildField('Current Medications', widget.data.meds, (v) => widget.data.meds = v),
            _buildField('Diseases', widget.data.diseases, (v) => widget.data.diseases = v),
            _buildField('Allergies', widget.data.allergies, (v) => widget.data.allergies = v),
            _buildField('Body Measurements (e.g. chest 100cm)', widget.data.measurements, (v) => widget.data.measurements = v),
            _buildDropdown('Fitness Goal', ['Maintain', 'Lose weight', 'Gain muscle', 'Lose weight but keep muscle'], widget.data.fitnessGoal, (v) { widget.data.fitnessGoal = v!; _calculateMetrics(); }),
            _buildDropdown('Workout Split', ['Push/Pull/Legs', 'Bro Split', 'Full Body', 'Upper/Lower'], widget.data.workoutSplit, (v) => widget.data.workoutSplit = v!),
            _buildField('Target Sleep Hours', widget.data.targetSleep.toString(), (v) => widget.data.targetSleep = double.tryParse(v) ?? widget.data.targetSleep),
            _buildField('Supplements', widget.data.supplements, (v) => widget.data.supplements = v),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _formKey.currentState?.save();
                _calculateMetrics();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Calculated! BMR: ${widget.data.bmr.toStringAsFixed(1)} kcal/day')));
              },
              child: const Text('Calculate AI Metrics'),
            ),
            if (widget.data.bmr > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BMR: ${widget.data.bmr.toStringAsFixed(1)} kcal/day', style: const TextStyle(color: Colors.white70)),
                    Text('Suggested Calories: ${widget.data.targetCalories} kcal', style: const TextStyle(color: Colors.white70)),
                    Text('Suggested Macros: ${widget.data.targetMacros}', style: const TextStyle(color: Colors.white70)),
                    Text('Suggested Water: ${widget.data.targetWater.toStringAsFixed(1)} Liters', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      _calculateMetrics();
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
