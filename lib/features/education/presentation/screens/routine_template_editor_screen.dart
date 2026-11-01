// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class RoutineTemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;
  const RoutineTemplateEditorScreen({super.key, this.templateId});

  @override
  ConsumerState<RoutineTemplateEditorScreen> createState() =>
      _RoutineTemplateEditorScreenState();
}

class _RoutineTemplateEditorScreenState
    extends ConsumerState<RoutineTemplateEditorScreen> {
  late WeeklyRoutineTemplate _template;
  int _selectedDay = DateTime.now().weekday; // 1=Mon

  @override
  void initState() {
    super.initState();
    _template = const WeeklyRoutineTemplate(
      id: 'default_routine',
      name: 'My Weekly Schedule',
      days: {},
    );
  }

  Future<void> _loadActiveTemplate() async {
    final repo = ref.read(routineTemplateRepositoryProvider);
    final existing = repo.getActiveTemplate();
    if (existing != null) {
      setState(() {
        _template = existing;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadActiveTemplate();
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _template.days[_selectedDay] ?? [];
    final trackers = ref.watch(activeTrackersProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationRoutineEditorAppBar,
        trailing: [
          InkWell(
            onTap: () async {
              final repo = ref.read(routineTemplateRepositoryProvider);
              await repo.save(_template);
              await repo.setActiveTemplateId(_template.id);
              ref.invalidate(activeRoutineTemplateProvider);
              if (mounted) Navigator.pop(context);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(
                Icons.check,
                size: 18,
                color: LifePalette.of(context).accent,
              ),
            ),
          ),
        ],
      ),
      floatingAction: FloatingActionButton(
        onPressed: () => _showAddBlockSheet(context, trackers),
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).bgPrimary,
        child: const Icon(Icons.add),
      ),
      child: Column(
        children: [
          // Day Selector
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 7,
              itemBuilder: (context, index) {
                final day = index + 1;
                final isSelected = day == _selectedDay;
                // v2 L-031(d) — sabit Türkçe liste yerine lokalize kaynak.
                final dayName = WeekdayLabels.short(
                  AppLocalizations.of(context)!,
                  index + 1,
                );

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: Container(
                    width: 50,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? LifePalette.of(context).inkPrimary
                          : LifePalette.of(context).bgInset,
                      borderRadius: BorderRadius.circular(
                        LifeTokens.radiusInput,
                      ),
                      border: Border.all(
                        color: isSelected
                            ? LifePalette.of(context).inkPrimary
                            : LifePalette.of(context).line,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayName,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: isSelected
                            ? LifePalette.of(context).bgPrimary
                            : LifePalette.of(context).inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: blocks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 36,
                          color: LifePalette.of(context).inkTertiary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.educationRoutineEditorNoBlocks,
                          style: LifeType.body(context).copyWith(
                            color: LifePalette.of(context).inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LifeButton.ghost(
                          label: AppLocalizations.of(
                            context,
                          )!.educationRoutineEditorAddBlock,
                          onPressed: () =>
                              _showAddBlockSheet(context, trackers),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: blocks.length,
                    itemBuilder: (context, index) {
                      final block = blocks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: LifePalette.of(context).bgInset,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                color: LifePalette.of(context).inkSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      block.title,
                                      style: LifeType.body(
                                        context,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${block.startTime} - ${block.endTime}',
                                      style: LifeType.caption(context),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    final newDays =
                                        Map<int, List<RoutineBlock>>.from(
                                          _template.days,
                                        );
                                    newDays[_selectedDay] = [...blocks]
                                      ..removeAt(index);
                                    _template = _template.copyWith(
                                      days: newDays,
                                    );
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: LifePalette.of(context).danger,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddBlockSheet(
    BuildContext context,
    List<EducationTracker> trackers,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LifeTokens.radiusSheet),
        ),
      ),
      builder: (context) => _AddBlockSheet(
        trackers: trackers,
        onAdd: (block) {
          setState(() {
            final newDays = Map<int, List<RoutineBlock>>.from(_template.days);
            final currentCheck = newDays[_selectedDay] ?? [];
            newDays[_selectedDay] = [...currentCheck, block]
              ..sort((a, b) => a.startTime.compareTo(b.startTime));
            _template = _template.copyWith(days: newDays);
          });
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _AddBlockSheet extends StatefulWidget {
  final List<EducationTracker> trackers;
  final Function(RoutineBlock) onAdd;

  const _AddBlockSheet({required this.trackers, required this.onAdd});

  @override
  State<_AddBlockSheet> createState() => _AddBlockSheetState();
}

class _AddBlockSheetState extends State<_AddBlockSheet> {
  String _title = '';
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  String? _selectedTrackerId;
  final RoutineBlockType _type = RoutineBlockType.study;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context)!.educationRoutineEditorNewBlock,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.educationRoutineEditorAddStudyBlock,
            style: LifeType.h1(context).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: AppLocalizations.of(
                context,
              )!.educationRoutineEditorTitleHint,
              filled: true,
              fillColor: LifePalette.of(context).bgInset,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: LifePalette.of(context).line),
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
            ),
            onChanged: (v) => _title = v,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _start,
                    );
                    if (t != null) setState(() => _start = t);
                  },
                  child: Text(
                    AppLocalizations.of(
                      context,
                    )!.educationRoutineEditorStartTime(_start.format(context)),
                    style: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkPrimary),
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _end,
                    );
                    if (t != null) setState(() => _end = t);
                  },
                  child: Text(
                    AppLocalizations.of(
                      context,
                    )!.educationRoutineEditorEndTime(_end.format(context)),
                    style: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkPrimary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: AppLocalizations.of(
                context,
              )!.educationRoutineEditorSubjectOptional,
              filled: true,
              fillColor: LifePalette.of(context).bgInset,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: LifePalette.of(context).line),
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
            ),
            initialValue: _selectedTrackerId,
            isExpanded: true,
            items: widget.trackers
                .map((t) => DropdownMenuItem(value: t.id, child: Text(t.title)))
                .toList(),
            onChanged: (v) => setState(() => _selectedTrackerId = v),
          ),
          const SizedBox(height: 16),
          LifeButton.accent(
            label: AppLocalizations.of(context)!.educationRoutineEditorAddBlock,
            onPressed: () {
              if (_title.isEmpty) return;
              widget.onAdd(
                RoutineBlock(
                  trackerId: _selectedTrackerId ?? '',
                  title: _title,
                  startTime:
                      '${_start.hour.toString().padLeft(2, '0')}:${_start.minute.toString().padLeft(2, '0')}',
                  endTime:
                      '${_end.hour.toString().padLeft(2, '0')}:${_end.minute.toString().padLeft(2, '0')}',
                  blockType: _type,
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
