import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class VitalsEntryScreen extends StatefulWidget {
  const VitalsEntryScreen({super.key});

  @override
  State<VitalsEntryScreen> createState() => _VitalsEntryScreenState();
}

class _VitalsEntryScreenState extends State<VitalsEntryScreen> {
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _bloodSugarController = TextEditingController();
  final _tempController = TextEditingController();
  final _notesController = TextEditingController();

  double _spo2 = 97.0;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _saved = false;

  // Mock recent entries
  static final List<_VitalEntry> _recentEntries = [
    _VitalEntry(
      date: DateTime.now().subtract(const Duration(hours: 12)),
      systolic: 120,
      diastolic: 80,
      heartRate: 72,
      bloodSugar: 95,
      temp: 36.6,
      spo2: 98,
    ),
    _VitalEntry(
      date: DateTime.now().subtract(const Duration(days: 1)),
      systolic: 125,
      diastolic: 82,
      heartRate: 78,
      bloodSugar: 110,
      temp: 36.7,
      spo2: 97,
    ),
    _VitalEntry(
      date: DateTime.now().subtract(const Duration(days: 2)),
      systolic: 135,
      diastolic: 88,
      heartRate: 85,
      bloodSugar: 130,
      temp: 37.2,
      spo2: 96,
    ),
    _VitalEntry(
      date: DateTime.now().subtract(const Duration(days: 3)),
      systolic: 118,
      diastolic: 76,
      heartRate: 68,
      bloodSugar: 90,
      temp: 36.5,
      spo2: 99,
    ),
  ];

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _heartRateController.dispose();
    _bloodSugarController.dispose();
    _tempController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Status color helpers
  static Color _bpColor(int systolic, int diastolic) {
    if (systolic < 120 && diastolic < 80) return GlassTheme.success;
    if (systolic < 130 && diastolic < 85) return GlassTheme.warning;
    return GlassTheme.error;
  }

  static Color _hrColor(int hr) {
    if (hr >= 60 && hr <= 100) return GlassTheme.success;
    if (hr >= 50 && hr <= 110) return GlassTheme.warning;
    return GlassTheme.error;
  }

  static Color _bsColor(int bs) {
    if (bs >= 70 && bs <= 100) return GlassTheme.success;
    if (bs >= 60 && bs <= 140) return GlassTheme.warning;
    return GlassTheme.error;
  }

  static Color _tempColor(double t) {
    if (t >= 36.1 && t <= 37.2) return GlassTheme.success;
    if (t >= 35.5 && t <= 37.8) return GlassTheme.warning;
    return GlassTheme.error;
  }

  static Color _spo2Color(double s) {
    if (s >= 95) return GlassTheme.success;
    if (s >= 90) return GlassTheme.warning;
    return GlassTheme.error;
  }

  static String _bpLabel(int systolic, int diastolic) {
    if (systolic < 120 && diastolic < 80) return 'Normal';
    if (systolic < 130 && diastolic < 85) return 'Sinirda';
    return 'Yuksek';
  }

  @override
  Widget build(BuildContext context) {
    return GlassScreenScaffold(
      title: 'Vital Bulgular',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Date/time selector
          GlassSection(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: GlassTheme.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _pickTime,
                  child: Row(
                    children: [
                      const Icon(Icons.access_time,
                          color: GlassTheme.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Blood pressure
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite, color: GlassTheme.secondary, size: 20),
                    const SizedBox(width: 8),
                    const Text('Tansiyon',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const Spacer(),
                    if (_systolicController.text.isNotEmpty &&
                        _diastolicController.text.isNotEmpty)
                      _statusBadge(
                        _bpLabel(
                          int.tryParse(_systolicController.text) ?? 0,
                          int.tryParse(_diastolicController.text) ?? 0,
                        ),
                        _bpColor(
                          int.tryParse(_systolicController.text) ?? 0,
                          int.tryParse(_diastolicController.text) ?? 0,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildCompactInput(
                        controller: _systolicController,
                        label: 'Sistolik',
                        hint: '120',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('/',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 24)),
                    ),
                    Expanded(
                      child: _buildCompactInput(
                        controller: _diastolicController,
                        label: 'Diastolik',
                        hint: '80',
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('mmHg',
                        style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Heart rate
          _buildVitalInput(
            icon: Icons.monitor_heart,
            iconColor: GlassTheme.error,
            label: 'Nabiz',
            controller: _heartRateController,
            unit: 'BPM',
            hint: '72',
            statusFn: () {
              final v = int.tryParse(_heartRateController.text);
              if (v == null) return null;
              return (
                v >= 60 && v <= 100 ? 'Normal' : v >= 50 && v <= 110 ? 'Sinirda' : 'Anormal',
                _hrColor(v),
              );
            },
          ),
          const SizedBox(height: 12),

          // Blood sugar
          _buildVitalInput(
            icon: Icons.water_drop,
            iconColor: GlassTheme.info,
            label: 'Kan Sekeri',
            controller: _bloodSugarController,
            unit: 'mg/dL',
            hint: '95',
            statusFn: () {
              final v = int.tryParse(_bloodSugarController.text);
              if (v == null) return null;
              return (
                v >= 70 && v <= 100 ? 'Normal' : v >= 60 && v <= 140 ? 'Sinirda' : 'Yuksek',
                _bsColor(v),
              );
            },
          ),
          const SizedBox(height: 12),

          // Body temperature
          _buildVitalInput(
            icon: Icons.thermostat,
            iconColor: GlassTheme.warning,
            label: 'Vucut Sicakligi',
            controller: _tempController,
            unit: '\u00b0C',
            hint: '36.6',
            decimal: true,
            statusFn: () {
              final v = double.tryParse(_tempController.text);
              if (v == null) return null;
              return (
                v >= 36.1 && v <= 37.2 ? 'Normal' : v >= 35.5 && v <= 37.8 ? 'Sinirda' : 'Anormal',
                _tempColor(v),
              );
            },
          ),
          const SizedBox(height: 12),

          // SpO2 slider
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.air,
                        color: GlassTheme.info, size: 20),
                    const SizedBox(width: 8),
                    const Text('SpO2',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const Spacer(),
                    _statusBadge(
                      _spo2 >= 95
                          ? 'Normal'
                          : _spo2 >= 90
                              ? 'Dusuk'
                              : 'Kritik',
                      _spo2Color(_spo2),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: _spo2Color(_spo2),
                          inactiveTrackColor: Colors.white10,
                          thumbColor: _spo2Color(_spo2),
                          overlayColor:
                              _spo2Color(_spo2).withValues(alpha: 0.15),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: _spo2,
                          min: 85,
                          max: 100,
                          divisions: 30,
                          onChanged: (v) => setState(() => _spo2 = v),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_spo2.toInt()}%',
                      style: TextStyle(
                        color: _spo2Color(_spo2),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Notes
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notlar',
                    style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Ek notlarinizi yazin...',
                    hintStyle:
                        TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                    border: InputBorder.none,
                    isDense: true,
                  ),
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

          // Recent entries
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Son Kayitlar',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                ..._recentEntries.map(_buildRecentTile),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildVitalInput({
    required IconData icon,
    required Color iconColor,
    required String label,
    required TextEditingController controller,
    required String unit,
    required String hint,
    bool decimal = false,
    required (String, Color)? Function() statusFn,
  }) {
    final status = statusFn();
    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              const Spacer(),
              if (status != null) _statusBadge(status.$1, status.$2),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType:
                      TextInputType.numberWithOptions(decimal: decimal),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(decimal ? r'[\d.]' : r'\d')),
                  ],
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 22),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle:
                        TextStyle(color: Colors.white.withValues(alpha: 0.15)),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Text(unit,
                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactInput({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 22),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                TextStyle(color: Colors.white.withValues(alpha: 0.15)),
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  Widget _buildRecentTile(_VitalEntry entry) {
    final dateStr =
        '${entry.date.day.toString().padLeft(2, '0')}.${entry.date.month.toString().padLeft(2, '0')} ${entry.date.hour.toString().padLeft(2, '0')}:${entry.date.minute.toString().padLeft(2, '0')}';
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
            Text(dateStr,
                style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: [
                _recentChip(
                    Icons.favorite,
                    '${entry.systolic}/${entry.diastolic}',
                    _bpColor(entry.systolic, entry.diastolic)),
                const SizedBox(width: 12),
                _recentChip(Icons.monitor_heart, '${entry.heartRate}',
                    _hrColor(entry.heartRate)),
                const SizedBox(width: 12),
                _recentChip(Icons.water_drop, '${entry.bloodSugar}',
                    _bsColor(entry.bloodSugar)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _recentChip(Icons.thermostat,
                    '${entry.temp.toStringAsFixed(1)}\u00b0', _tempColor(entry.temp)),
                const SizedBox(width: 12),
                _recentChip(
                    Icons.air, '${entry.spo2}%', _spo2Color(entry.spo2.toDouble())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentChip(IconData icon, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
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

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _save() {
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Vital bulgular kaydedildi'),
        backgroundColor: GlassTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _VitalEntry {
  final DateTime date;
  final int systolic;
  final int diastolic;
  final int heartRate;
  final int bloodSugar;
  final double temp;
  final int spo2;

  const _VitalEntry({
    required this.date,
    required this.systolic,
    required this.diastolic,
    required this.heartRate,
    required this.bloodSugar,
    required this.temp,
    required this.spo2,
  });
}
