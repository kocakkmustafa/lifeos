import 'package:flutter/cupertino.dart';

class RulerPicker extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final Function(double) onChanged;
  final String unit;

  const RulerPicker({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${value.toStringAsFixed(1)} $unit',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: CupertinoColors.activeBlue,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(
              initialItem: ((value - min) * 10).round(),
            ),
            itemExtent: 15,
            selectionOverlay: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                      color: CupertinoColors.activeBlue.withValues(alpha: 0.5)),
                  bottom: BorderSide(
                      color: CupertinoColors.activeBlue.withValues(alpha: 0.5)),
                ),
              ),
            ),
            onSelectedItemChanged: (index) {
              final newValue = min + (index / 10);
              if (newValue <= max) {
                onChanged(newValue);
              }
            },
            children: List.generate(((max - min) * 10).round() + 1, (index) {
              final val = min + (index / 10);
              final isInteger = (val % 1) == 0;
              return Center(
                child: Container(
                  width: 2,
                  height: isInteger ? 40 : 20,
                  color: isInteger
                      ? CupertinoColors.black
                      : CupertinoColors.systemGrey,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class TimeWheelPicker extends StatelessWidget {
  final String time;
  final Function(String) onTimeChanged;

  const TimeWheelPicker({
    super.key,
    required this.time,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final parts = time.split(':');
    final initialHour = int.tryParse(parts[0]) ?? 0;
    final initialMinute = int.tryParse(parts[1]) ?? 0;

    return SizedBox(
      height: 150,
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: DateTime(2024, 1, 1, initialHour, initialMinute),
        use24hFormat: true,
        onDateTimeChanged: (dt) {
          final h = dt.hour.toString().padLeft(2, '0');
          final m = dt.minute.toString().padLeft(2, '0');
          onTimeChanged('$h:$m');
        },
      ),
    );
  }
}
