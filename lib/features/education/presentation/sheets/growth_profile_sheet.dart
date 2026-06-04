import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/growth_profile.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.educationGrowthProfileLabel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationGrowthProfileTitle,
                style: LifeType.h1(context).copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context)!.educationGrowthProfileSubtitle,
                style: LifeType.caption(context)),
            const SizedBox(height: 16),
            _buildTextField(context, AppLocalizations.of(context)!.educationGrowthProfileCareerGoal,
                AppLocalizations.of(context)!.educationGrowthProfileCareerGoalHint, _goalController),
            const SizedBox(height: 12),
            _buildTextField(
                context,
                AppLocalizations.of(context)!.educationGrowthProfileInterests,
                AppLocalizations.of(context)!.educationGrowthProfileInterestsHint,
                _interestsController),
            const SizedBox(height: 12),
            _buildDropdown(
                context,
                AppLocalizations.of(context)!.educationGrowthProfileLevel,
                _skillLevel,
                const ['beginner', 'intermediate', 'advanced'],
                (v) => setState(() => _skillLevel = v!)),
            const SizedBox(height: 12),
            _buildDropdown(
                context,
                AppLocalizations.of(context)!.educationGrowthProfileLearningPreference,
                _learningPreference,
                const ['reading', 'video', 'podcast', 'mixed'],
                (v) => setState(() => _learningPreference = v!)),
            const SizedBox(height: 12),
            _buildDropdown(
                context,
                AppLocalizations.of(context)!.educationGrowthProfileFocusIntensity,
                _focusIntensity,
                const ['low', 'medium', 'high'],
                (v) => setState(() => _focusIntensity = v!)),
            const SizedBox(height: 24),
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationGrowthProfileSave,
              onPressed: _save,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(BuildContext context, String label, String hint,
      TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: LifeType.caption(context).copyWith(
                fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: LifeType.body(context),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                LifeType.body(context).copyWith(color: LifeTokens.inkTertiary),
            filled: true,
            fillColor: LifeTokens.bgInset,
            border: OutlineInputBorder(
              borderSide: const BorderSide(color: LifeTokens.line),
              borderRadius:
                  BorderRadius.circular(LifeTokens.radiusInput),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: LifeTokens.line),
              borderRadius:
                  BorderRadius.circular(LifeTokens.radiusInput),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(BuildContext context, String label, String value,
      List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: LifeType.caption(context).copyWith(
                fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: LifeTokens.bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
            border: Border.all(color: LifeTokens.line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: LifeTokens.bgPrimary,
              style: LifeType.body(context),
              items: items
                  .map((e) => DropdownMenuItem(
                      value: e, child: Text(e.toUpperCase())))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
