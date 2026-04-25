// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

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
    // Initialize with empty or fetch active
    _template = const WeeklyRoutineTemplate(
      id: 'default_routine',
      name: 'My Weekly Schedule',
      days: {},
    );

    // Defer loading to post-frame or use simpler logic?
    // Let's just load in build or use a FutureBuilder wrapper if we want to edit existing.
    // For now, we start fresh or load if we can.
  }

  // Load existing template helper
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Schedule"),
        actions: [
          IconButton(
            tooltip: 'Kaydet',
            icon: const Icon(Icons.save),
            onPressed: () async {
              final repo = ref.read(routineTemplateRepositoryProvider);
              await repo.save(_template);
              await repo.setActiveTemplateId(_template.id);
              ref.invalidate(
                  activeRoutineTemplateProvider); // Refresh dashboard
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Day Selector
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final day = index + 1;
                final isSelected = day == _selectedDay;
                final dayName =
                    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: Container(
                    width: 50,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.indigo : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isSelected
                              ? Colors.indigo
                              : Colors.grey.shade300),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayName,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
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
                        const Icon(Icons.calendar_today,
                            size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text("No blocks for this day"),
                        TextButton(
                          onPressed: () =>
                              _showAddBlockSheet(context, trackers),
                          child: const Text("Add Block"),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: blocks.length,
                    itemBuilder: (context, index) {
                      final block = blocks[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.schedule),
                          title: Text(block.title),
                          subtitle:
                              Text("${block.startTime} - ${block.endTime}"),
                          trailing: IconButton(
                            tooltip: 'Sil',
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                final newDays =
                                    Map<int, List<RoutineBlock>>.from(
                                        _template.days);
                                newDays[_selectedDay] = [...blocks]
                                  ..removeAt(index);
                                _template = _template.copyWith(days: newDays);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBlockSheet(context, trackers),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddBlockSheet(
      BuildContext context, List<EducationTracker> trackers) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddBlockSheet(
        trackers: trackers,
        onAdd: (block) {
          setState(() {
            final newDays = Map<int, List<RoutineBlock>>.from(_template.days);
            final currentCheck = newDays[_selectedDay] ?? [];
            newDays[_selectedDay] = [...currentCheck, block]..sort(
                (a, b) => a.startTime.compareTo(b.startTime)); // Keep sorted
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
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: const InputDecoration(
                labelText: "Block Title (e.g. Morning Study)"),
            onChanged: (v) => _title = v,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _start);
                    if (t != null) setState(() => _start = t);
                  },
                  child: Text("Start: ${_start.format(context)}"),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _end);
                    if (t != null) setState(() => _end = t);
                  },
                  child: Text("End: ${_end.format(context)}"),
                ),
              ),
            ],
          ),
          DropdownButton<String>(
            hint: const Text("Select Subject (Optional)"),
            value: _selectedTrackerId,
            isExpanded: true,
            items: widget.trackers
                .map((t) => DropdownMenuItem(
                      value: t.id,
                      child: Text(t.title),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _selectedTrackerId = v),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (_title.isEmpty) return;
              widget.onAdd(RoutineBlock(
                trackerId: _selectedTrackerId ?? '',
                title: _title,
                startTime:
                    "${_start.hour.toString().padLeft(2, '0')}:${_start.minute.toString().padLeft(2, '0')}",
                endTime:
                    "${_end.hour.toString().padLeft(2, '0')}:${_end.minute.toString().padLeft(2, '0')}",
                blockType: _type,
              ));
            },
            child: const Text("Add Block"),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
