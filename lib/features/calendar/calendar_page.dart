import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:lifeos/features/details/calorie_tracker_service.dart'; // MetricService
import 'package:lifeos/l10n/app_localizations.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _selectedDayLogs = [];
  Map<String, num> _selectedDayAggregates = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadLogs();
  }

  void _loadLogs() {
    if (_selectedDay != null) {
      setState(() {
        _selectedDayLogs = MetricService.getDayLogs(_selectedDay!);
        _selectedDayAggregates =
            MetricService.getDailyAggregates(_selectedDay!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 10, 16),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _loadLogs();
            },
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Color(0xFF5A6B8E),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Color(0xFFC86B3C),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: _buildLogList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLogList() {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedDayLogs.isEmpty) {
      return Center(
        child: Text(l10n.calendarEmptyDay),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedDayAggregates.entries.map((e) {
              return Chip(
                label: Text('${e.key}: ${e.value}'),
                backgroundColor: const Color(0xFF5A6B8E),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _selectedDayLogs.length,
            itemBuilder: (context, index) {
              final log = _selectedDayLogs[index];
              final label =
                  log['label'] ?? log['title'] ?? l10n.calendarUnknownLabel;
              final value = log['value'];
              final unit = log['unit'] ?? '';
              final calories = log['calories'] as int? ?? 0;

              return ListTile(
                leading: CircleAvatar(
                  child: Text(label.substring(0, 1).toUpperCase()),
                ),
                title: Text(label),
                subtitle: Text(log['details'] ?? ''),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (value != null) Text('$value $unit'),
                    if (calories != 0)
                      Text(l10n.calendarKcal(calories),
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFF8A887F))),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
