import 'package:flutter/material.dart';
import 'package:lifeos/features/life/models/life_models.dart';

class FreedomSimulatorScreen extends StatefulWidget {
  final LifeMetric freedomScore;
  final double currentRunway;

  const FreedomSimulatorScreen(
      {super.key, required this.freedomScore, required this.currentRunway});

  @override
  State<FreedomSimulatorScreen> createState() => _FreedomSimulatorScreenState();
}

class _FreedomSimulatorScreenState extends State<FreedomSimulatorScreen> {
  double _monthlyExpenses = 3000;
  double _passiveIncome = 500;
  double _savings = 25000;

  double get _financialRunway =>
      _savings / (_monthlyExpenses - _passiveIncome).clamp(1, double.infinity);
  double get _independenceRatio =>
      (_passiveIncome / _monthlyExpenses).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Freedom Simulator")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Gauge / Meter
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 200,
                  width: 200,
                  child: CircularProgressIndicator(
                    value: _independenceRatio,
                    strokeWidth: 20,
                    backgroundColor: Colors.grey.shade100,
                    color:
                        _independenceRatio > 0.8 ? Colors.green : Colors.blue,
                  ),
                ),
                Column(
                  children: [
                    Text("${(_independenceRatio * 100).toStringAsFixed(1)}%",
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold)),
                    const Text("Financial Independence",
                        style: TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 32),

            // Key Metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricCard(
                    "Runway",
                    "${_financialRunway.toStringAsFixed(1)} mo",
                    Icons.flight_takeoff),
                _buildMetricCard(
                    "Gap",
                    "\$${(_monthlyExpenses - _passiveIncome).toStringAsFixed(0)}",
                    Icons.money_off),
              ],
            ),
            const SizedBox(height: 32),

            // Sliders
            const Text("Simulate Scenarios",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSlider("Monthly Expenses", _monthlyExpenses, 1000, 10000,
                (val) => setState(() => _monthlyExpenses = val)),
            _buildSlider("Passive Income", _passiveIncome, 0, 10000,
                (val) => setState(() => _passiveIncome = val)),
            _buildSlider("Total Savings", _savings, 0, 100000,
                (val) => setState(() => _savings = val)),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max,
      Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text("\$${value.toStringAsFixed(0)}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blue)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 100,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: Colors.blue.shade700),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
