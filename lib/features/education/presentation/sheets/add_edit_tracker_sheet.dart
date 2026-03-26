import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/data/models/education_tracker_model.dart';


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
        const SnackBar(
            content: Text('Title is required'), backgroundColor: Colors.orange),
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

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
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
            Text(
              isEdit ? 'Edit Tracker' : 'Add Tracker',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Type',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            const SizedBox(height: 4),
            DropdownButtonFormField<EducationTrackerType>(
              initialValue: _type,
              dropdownColor: const Color(0xFF2A2A30),
              decoration: InputDecoration(
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.06),
              ),
              items: EducationTrackerType.values.map((e) {
                return DropdownMenuItem(
                    value: e,
                    child: Text(_typeLabel(e),
                        style: const TextStyle(color: Colors.white)));
              }).toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              decoration: InputDecoration(
                labelText: 'Title',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white.withValues(alpha: 0.06),
                filled: true,
                labelStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weeklyHours,
                    decoration: InputDecoration(
                      labelText: 'Weekly (hours)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      filled: true,
                      labelStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _weeklyMin = _parseHours(v) * 60),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _monthlyHours,
                    decoration: InputDecoration(
                      labelText: 'Monthly (hours)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      filled: true,
                      labelStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _monthlyMin = _parseHours(v) * 60),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _yearlyHours,
                    decoration: InputDecoration(
                      labelText: 'Yearly (hours)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      filled: true,
                      labelStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _yearlyMin = _parseHours(v) * 60),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Deadline (optional)',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12)),
              subtitle: Text(
                _deadline != null
                    ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                    : 'None',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_deadline != null)
                    TextButton(
                      onPressed: () => setState(() => _deadline = null),
                      child: const Text('Clear',
                          style: TextStyle(color: Colors.redAccent)),
                    ),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _deadline ??
                            DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365 * 2)),
                        builder: (c, child) => Theme(
                          data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                  primary: Colors.cyanAccent)),
                          child: child!,
                        ),
                      );
                      if (d != null) setState(() => _deadline = d);
                    },
                    child: const Text('Pick',
                        style: TextStyle(color: Colors.cyanAccent)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Priority',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            Row(
              children: EducationPriority.values.map((p) {
                final selected = _priority == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(p.name),
                    selected: selected,
                    onSelected: (_) => setState(() => _priority = p),
                    selectedColor: Colors.indigoAccent.withValues(alpha: 0.3),
                    checkmarkColor: Colors.indigoAccent,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _link,
              decoration: InputDecoration(
                labelText: 'Link (optional)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white.withValues(alpha: 0.06),
                filled: true,
                labelStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white.withValues(alpha: 0.06),
                filled: true,
                labelStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEdit ? 'Save' : 'Add Tracker'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(EducationTrackerType e) {
    switch (e) {
      case EducationTrackerType.university_course:
        return 'University course';
      case EducationTrackerType.online_course:
        return 'Online course';
      case EducationTrackerType.exam_prep:
        return 'Exam prep';
      case EducationTrackerType.reading:
        return 'Reading';
      case EducationTrackerType.project_learning:
        return 'Project learning';
    }
  }
}
