import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class BodyMeasurementsScreen extends StatefulWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  State<BodyMeasurementsScreen> createState() => _BodyMeasurementsScreenState();
}

class _BodyMeasurementsScreenState extends State<BodyMeasurementsScreen> {
  final _weightController = TextEditingController();
  final _muscleController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipController = TextEditingController();
  final _chestController = TextEditingController();

  double _bodyFatPct = 20.0;
  DateTime _selectedDate = DateTime.now();
  bool _saved = false;

  // Mock history data
  static final List<_MeasurementEntry> _history = [
    _MeasurementEntry(
      date: DateTime.now().subtract(const Duration(days: 7)),
      weight: 78.5,
      bodyFat: 18.2,
      muscle: 35.0,
      waist: 82.0,
      hip: 96.0,
      chest: 100.0,
      bmi: 24.1,
    ),
    _MeasurementEntry(
      date: DateTime.now().subtract(const Duration(days: 14)),
      weight: 79.0,
      bodyFat: 18.8,
      muscle: 34.5,
      waist: 83.0,
      hip: 97.0,
      chest: 100.5,
      bmi: 24.3,
    ),
    _MeasurementEntry(
      date: DateTime.now().subtract(const Duration(days: 21)),
      weight: 79.8,
      bodyFat: 19.5,
      muscle: 34.0,
      waist: 84.0,
      hip: 97.5,
      chest: 101.0,
      bmi: 24.5,
    ),
    _MeasurementEntry(
      date: DateTime.now().subtract(const Duration(days: 30)),
      weight: 80.2,
      bodyFat: 20.0,
      muscle: 33.8,
      waist: 85.0,
      hip: 98.0,
      chest: 101.0,
      bmi: 24.7,
    ),
  ];

  double? get _bmi {
    final w = double.tryParse(_weightController.text);
    if (w == null || w <= 0) return null;
    // Assume height 1.80m for demo — in production this comes from profile
    const height = 1.80;
    return w / (height * height);
  }

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Zayif';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Fazla Kilolu';
    return 'Obez';
  }

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return GlassTheme.info;
    if (bmi < 25) return GlassTheme.success;
    if (bmi < 30) return GlassTheme.warning;
    return GlassTheme.error;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _muscleController.dispose();
    _waistController.dispose();
    _hipController.dispose();
    _chestController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScreenScaffold(
      title: 'Vucut Olculeri',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // BMI display
          if (_bmi != null) ...[
            _buildBmiCard(_bmi!),
            const SizedBox(height: 16),
          ],

          // Date selector
          GlassSection(
            child: GestureDetector(
              onTap: _pickDate,
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      color: GlassTheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Tarih: ${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right,
                      color: Colors.white38, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Measurements form
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Olcumler',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                _buildNumberInput(
                  controller: _weightController,
                  label: 'Kilo (kg)',
                  icon: Icons.monitor_weight_outlined,
                  decimal: true,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                _buildSliderInput(
                  label: 'Vucut Yag Orani (%)',
                  value: _bodyFatPct,
                  min: 5,
                  max: 50,
                  divisions: 90,
                  suffix: '%',
                  onChanged: (v) => setState(() => _bodyFatPct = v),
                ),
                const SizedBox(height: 16),
                _buildNumberInput(
                  controller: _muscleController,
                  label: 'Kas Kutlesi (kg)',
                  icon: Icons.fitness_center,
                ),
                const SizedBox(height: 16),
                _buildNumberInput(
                  controller: _waistController,
                  label: 'Bel Cevresi (cm)',
                  icon: Icons.straighten,
                ),
                const SizedBox(height: 16),
                _buildNumberInput(
                  controller: _hipController,
                  label: 'Kalca Cevresi (cm)',
                  icon: Icons.straighten,
                ),
                const SizedBox(height: 16),
                _buildNumberInput(
                  controller: _chestController,
                  label: 'Gogus Cevresi (cm)',
                  icon: Icons.straighten,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _saved ? Colors.white24 : GlassTheme.primary,
                foregroundColor: _saved ? Colors.white54 : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _saved ? null : _save,
              child: Text(
                _saved ? 'Kaydedildi' : 'Kaydet',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // History section
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gecmis Olcumler',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                ..._history.map(_buildHistoryTile),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildBmiCard(double bmi) {
    final color = _bmiColor(bmi);
    final category = _bmiCategory(bmi);
    return GlassSection(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
            child: Center(
              child: Text(
                bmi.toStringAsFixed(1),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('BMI (Vucut Kitle Indeksi)',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color, width: 1),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool decimal = false,
    ValueChanged<String>? onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: GlassTheme.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
        SizedBox(
          width: 100,
          child: TextField(
            controller: controller,
            keyboardType:
                TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(decimal ? r'[\d.]' : r'\d')),
            ],
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
              border: InputBorder.none,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSliderInput({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String suffix,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            Text(
              '${value.toStringAsFixed(1)}$suffix',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: GlassTheme.primary,
            inactiveTrackColor: Colors.white10,
            thumbColor: GlassTheme.primary,
            overlayColor: GlassTheme.primary.withValues(alpha: 0.15),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryTile(_MeasurementEntry entry) {
    final dateStr =
        '${entry.date.day.toString().padLeft(2, '0')}.${entry.date.month.toString().padLeft(2, '0')}.${entry.date.year}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(dateStr,
                    style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _bmiColor(entry.bmi).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'BMI ${entry.bmi.toStringAsFixed(1)}',
                    style: TextStyle(
                        color: _bmiColor(entry.bmi),
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _historyChip('Kilo', '${entry.weight} kg'),
                _historyChip('Yag', '${entry.bodyFat}%'),
                _historyChip('Kas', '${entry.muscle} kg'),
                _historyChip('Bel', '${entry.waist} cm'),
                _historyChip('Kalca', '${entry.hip} cm'),
                _historyChip('Gogus', '${entry.chest} cm'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyChip(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
        Text(value,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() {
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Olcumler kaydedildi'),
        backgroundColor: GlassTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _MeasurementEntry {
  final DateTime date;
  final double weight;
  final double bodyFat;
  final double muscle;
  final double waist;
  final double hip;
  final double chest;
  final double bmi;

  const _MeasurementEntry({
    required this.date,
    required this.weight,
    required this.bodyFat,
    required this.muscle,
    required this.waist,
    required this.hip,
    required this.chest,
    required this.bmi,
  });
}
