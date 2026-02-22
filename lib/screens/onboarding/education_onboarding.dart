import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class EducationOnboarding extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const EducationOnboarding({super.key, required this.data, required this.onNext, required this.onBack});

  @override
  State<EducationOnboarding> createState() => _EducationOnboardingState();
}

class _EducationOnboardingState extends State<EducationOnboarding> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text('Education & Knowledge', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            _buildField('Professional Field', widget.data.professionalField, (v) => widget.data.professionalField = v),
            _buildField('Interests (comma separated)', widget.data.interests, (v) => widget.data.interests = v),
            _buildField('Focus Areas', widget.data.focusAreas, (v) => widget.data.focusAreas = v),
            const SizedBox(height: 16),
            const Text('Routines (Courses/Books)', style: TextStyle(fontSize: 18, color: Colors.white70)),
            ...widget.data.educationItems.map((e) => ListTile(
              title: Text(e['name'] ?? '', style: const TextStyle(color: Colors.white)),
              subtitle: Text('${e['start']} - ${e['end']}', style: const TextStyle(color: Colors.grey)),
            )),
            ElevatedButton.icon(
              onPressed: _addRoutineDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Routine/Course/Book'),
            ),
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

  void _addRoutineDialog() {
    String name = '';
    String start = '';
    String end = '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Add Routine', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Name (e.g. Kotlin Course)'), onChanged: (v) => name = v),
            TextField(style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)'), onChanged: (v) => start = v),
            TextField(style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Target End Date'), onChanged: (v) => end = v),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () {
            setState(() {
              if (name.isNotEmpty) {
                widget.data.educationItems.add({'name': name, 'start': start, 'end': end});
              }
            });
            Navigator.pop(ctx);
          }, child: const Text('Add'))
        ],
      )
    );
  }
}
