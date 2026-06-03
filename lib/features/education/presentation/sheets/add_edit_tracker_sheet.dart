import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/data/models/education_tracker_model.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Full Add/Edit Tracker bottom sheet: type, title, weekly/monthly/yearly targets,
/// optional deadline, priority, link, notes.
class AddEditTrackerSheet extends ConsumerStatefulWidget {
  final EducationTracker? existing;

  const AddEditTrackerSheet({super.key, this.existing});

  @override
  ConsumerState<AddEditTrackerSheet> createState() =>
      _AddEditTrackerSheetState();
}

class _AddEditTrackerSheetState extends ConsumerState<AddEditTrackerSheet> {
  late final TextEditingController _title;
  late final TextEditingController _link;
  late final TextEditingController _notes;
  late final TextEditingController _weeklyHours;
  late final TextEditingController _monthlyHours;
  late final TextEditingController _yearlyHours;
  late int _weeklyMin;
  late int _monthlyMin;
  late int _yearlyMin;
  DateTime? _deadline;
  late EducationTrackerType _type;
  late EducationPriority _priority;
  TrackerColorTag? _colorTag;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _link = TextEditingController(text: e?.metadata.link ?? '');
    _notes = TextEditingController(text: e?.metadata.notes ?? '');
    _weeklyMin = e?.goal.weeklyTargetMinutes ?? 0;
    _monthlyMin = e?.goal.monthlyTargetMinutes ?? 0;
    _yearlyMin = e?.goal.yearlyTargetMinutes ?? 0;
    _weeklyHours = TextEditingController(
        text: _weeklyMin > 0 ? '${_weeklyMin ~/ 60}' : '');
    _monthlyHours = TextEditingController(
        text: _monthlyMin > 0 ? '${_monthlyMin ~/ 60}' : '');
    _yearlyHours = TextEditingController(
        text: _yearlyMin > 0 ? '${_yearlyMin ~/ 60}' : '');
    _deadline = e?.goal.deadlineDate;
    _type = e?.type ?? EducationTrackerType.online_course;
    _priority = e?.priority ?? EducationPriority.medium;
    _colorTag = e?.colorTag;
  }

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _notes.dispose();
    _weeklyHours.dispose();
    _monthlyHours.dispose();
    _yearlyHours.dispose();
    super.dispose();
  }

  int _parseHours(String v) {
    final n = int.tryParse(v);
    return n == null || n < 0 ? 0 : n;
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.educationTrackerSheetTitleRequired),
            backgroundColor: LifeTokens.danger),
      );
      return;
    }
    final repo = ref.read(educationTrackerRepoProvider);
    await repo.ensureBoxOpen();

    if (widget.existing != null) {
      final t = widget.existing!.copyWith(
        title: title,
        type: _type,
        priority: _priority,
        colorTag: _colorTag,
        goal: TrackerGoal(
          weeklyTargetMinutes: _weeklyMin,
          monthlyTargetMinutes: _monthlyMin,
          yearlyTargetMinutes: _yearlyMin,
          deadlineDate: _deadline,
          minimumDailyMinutesForStreak:
              widget.existing!.goal.minimumDailyMinutesForStreak,
        ),
        metadata: widget.existing!.metadata.copyWith(
          link: _link.text.trim().isEmpty ? null : _link.text.trim(),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        ),
      );
      await repo.update(t);
    } else {
      final t = createTracker(
        title: title,
        type: _type,
        priority: _priority,
        colorTag: _colorTag,
        goal: TrackerGoal(
          weeklyTargetMinutes: _weeklyMin,
          monthlyTargetMinutes: _monthlyMin,
          yearlyTargetMinutes: _yearlyMin,
          deadlineDate: _deadline,
        ),
        metadata: TrackerMetadata(
          startDate: DateTime.now(),
          link: _link.text.trim().isEmpty ? null : _link.text.trim(),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        ),
      );
      await repo.add(t);
    }
    ref.invalidate(educationTrackersProvider);
    ref.invalidate(educationTrackersWithProgressProvider);
    ref.invalidate(educationRangeAnalyticsProvider);
    if (mounted) Navigator.of(context).pop();
  }

  InputDecoration _inputDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: LifeType.caption(context),
      filled: true,
      fillColor: LifeTokens.bgInset,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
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
            Text(isEdit ? AppLocalizations.of(context)!.educationTrackerSheetEditLabel : AppLocalizations.of(context)!.educationTrackerSheetAddLabel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(isEdit ? AppLocalizations.of(context)!.educationTrackerSheetUpdateTitle : AppLocalizations.of(context)!.educationTrackerSheetNewTitle,
                style: LifeType.h1(context).copyWith(fontSize: 20)),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.educationTrackerSheetType,
                style:
                    LifeType.caption(context).copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            DropdownButtonFormField<EducationTrackerType>(
              initialValue: _type,
              dropdownColor: LifeTokens.bgPrimary,
              decoration: _inputDecoration(context, ''),
              style: LifeType.body(context),
              items: EducationTrackerType.values.map((e) {
                return DropdownMenuItem(
                    value: e,
                    child: Text(_typeLabel(e),
                        style: LifeType.body(context)));
              }).toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              decoration: _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetTitle),
              style: LifeType.body(context),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weeklyHours,
                    decoration:
                        _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetWeeklyHours),
                    style: LifeType.body(context),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _weeklyMin = _parseHours(v) * 60),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _monthlyHours,
                    decoration:
                        _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetMonthlyHours),
                    style: LifeType.body(context),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(
                        () => _monthlyMin = _parseHours(v) * 60),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _yearlyHours,
                    decoration:
                        _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetYearlyHours),
                    style: LifeType.body(context),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _yearlyMin = _parseHours(v) * 60),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius:
                    BorderRadius.circular(LifeTokens.radiusInput),
                border: Border.all(color: LifeTokens.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.educationTrackerSheetDeadlineOptional,
                            style: LifeType.caption(context)
                                .copyWith(fontSize: 12)),
                        Text(
                          _deadline != null
                              ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                              : AppLocalizations.of(context)!.educationTrackerSheetNone,
                          style: LifeType.body(context),
                        ),
                      ],
                    ),
                  ),
                  if (_deadline != null)
                    TextButton(
                      onPressed: () => setState(() => _deadline = null),
                      child: Text(AppLocalizations.of(context)!.educationTrackerSheetClear,
                          style: LifeType.body(context)
                              .copyWith(color: LifeTokens.danger)),
                    ),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _deadline ??
                            DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now()
                            .add(const Duration(days: 365 * 2)),
                      );
                      if (d != null) setState(() => _deadline = d);
                    },
                    child: Text(AppLocalizations.of(context)!.educationTrackerSheetPick,
                        style: LifeType.body(context)
                            .copyWith(color: LifeTokens.accent)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)!.educationTrackerSheetPriority,
                style:
                    LifeType.caption(context).copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: EducationPriority.values.map((p) {
                final selected = _priority == p;
                return FilterChip(
                  label: Text(p.name),
                  selected: selected,
                  onSelected: (_) => setState(() => _priority = p),
                  backgroundColor: LifeTokens.bgInset,
                  selectedColor:
                      LifeTokens.accent.withValues(alpha: 0.18),
                  checkmarkColor: LifeTokens.accent,
                  side: BorderSide(
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.line),
                  labelStyle: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.inkSecondary),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _link,
              decoration: _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetLinkOptional),
              style: LifeType.body(context),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: _inputDecoration(context, AppLocalizations.of(context)!.educationTrackerSheetNotesOptional),
              style: LifeType.body(context),
            ),
            const SizedBox(height: 24),
            LifeButton.accent(
              label: isEdit ? AppLocalizations.of(context)!.educationTrackerSheetSave : AppLocalizations.of(context)!.educationTrackerSheetAddTracker,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(EducationTrackerType e) {
    switch (e) {
      case EducationTrackerType.university_course:
        return AppLocalizations.of(context)!.educationTrackerTypeUniversityCourse;
      case EducationTrackerType.online_course:
        return AppLocalizations.of(context)!.educationTrackerTypeOnlineCourse;
      case EducationTrackerType.exam_prep:
        return AppLocalizations.of(context)!.educationTrackerTypeExamPrep;
      case EducationTrackerType.reading:
        return AppLocalizations.of(context)!.educationTrackerTypeReading;
      case EducationTrackerType.project_learning:
        return AppLocalizations.of(context)!.educationTrackerTypeProjectLearning;
    }
  }
}
