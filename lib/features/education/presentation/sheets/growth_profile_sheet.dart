import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/growth_profile.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';

class GrowthProfileSheet extends ConsumerStatefulWidget {
  const GrowthProfileSheet({super.key});

  @override
  ConsumerState<GrowthProfileSheet> createState() => _GrowthProfileSheetState();
}

class _GrowthProfileSheetState extends ConsumerState<GrowthProfileSheet> {
  final _goalController = TextEditingController();
  final _interestsController = TextEditingController();

  String _skillLevel = 'beginner';
  String _learningPreference = 'mixed';
  String _focusIntensity = 'medium';
  int _timeHorizon = 12;

  @override
  void dispose() {
    _goalController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Load existing profile if any
    ref.read(growthProfileProvider.future).then((profile) {
      if (!mounted) return;
      if (profile != null) {
        setState(() {
          _goalController.text = profile.careerGoal;
          _interestsController.text = profile.interests.join(', ');
          _skillLevel = profile.skillLevel;
          _learningPreference = profile.learningPreference;
          _focusIntensity = profile.focusIntensity;
          _timeHorizon = profile.timeHorizonMonths;
        });
      }
    });
  }

  Future<void> _save() async {
    final interests = _interestsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final profile = GrowthProfile(
      careerGoal: _goalController.text.trim(),
      interests: interests,
      skillLevel: _skillLevel,
      learningPreference: _learningPreference,
      focusIntensity: _focusIntensity,
      timeHorizonMonths: _timeHorizon,
      lastUpdated: DateTime.now(),
    );

    await ref.read(growthProfileRepoProvider).save(profile);
    ref.invalidate(growthProfileProvider);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Growth Profile",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Personalize your learning engine.",
              style: TextStyle(color: Color(0xFF8A887F), fontSize: 13),
            ),
            const SizedBox(height: 24),

            _buildTextField(
                "Career Goal", "e.g., Senior ML Engineer", _goalController),
            const SizedBox(height: 16),
            _buildTextField(
                "Interests",
                "Comma separated (e.g., Python, System Design)",
                _interestsController),

            const SizedBox(height: 20),
            _buildDropdown(
                "Current Skill Level",
                _skillLevel,
                ['beginner', 'intermediate', 'advanced'],
                (v) => setState(() => _skillLevel = v!)),

            const SizedBox(height: 16),
            _buildDropdown(
                "Learning Preference",
                _learningPreference,
                ['reading', 'video', 'podcast', 'mixed'],
                (v) => setState(() => _learningPreference = v!)),

            const SizedBox(height: 16),
            _buildDropdown(
                "Focus Intensity",
                _focusIntensity,
                ['low', 'medium', 'high'],
                (v) => setState(() => _focusIntensity = v!)),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF5A6B8E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Profile"),
              ),
            ),
            const SizedBox(height: 24), // Add bottom padding for better scroll
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF5C5A53),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF5C5A53),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF2A2A35),
              style: const TextStyle(color: Colors.white),
              items: items
                  .map((e) =>
                      DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
