import 'package:flutter/material.dart';

class DashboardData {
  final int dietStreak;
  final double sleepAvg;
  final double portfolioBalance;
  final double dailyNetChange;
  final double courseCompletion;
  final int readingStreak;
  final double goal1Y;
  final double goal3Y;
  final double goal5Y;
  final double goal10Y;
  final String abstractGrowth;

  const DashboardData({
    required this.dietStreak,
    required this.sleepAvg,
    required this.portfolioBalance,
    required this.dailyNetChange,
    required this.courseCompletion,
    required this.readingStreak,
    required this.goal1Y,
    required this.goal3Y,
    required this.goal5Y,
    required this.goal10Y,
    required this.abstractGrowth,
  });
}

class HomeDashboardScreen extends StatelessWidget {
  final DashboardData data;

  const HomeDashboardScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('LifeOS Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHealthCard(),
            const SizedBox(height: 16),
            _buildFinanceCard(),
            const SizedBox(height: 16),
            _buildEducationCard(),
            const SizedBox(height: 16),
            _buildLifeCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))),
        IconButton(icon: const Icon(Icons.history, color: Colors.grey), onPressed: () {}),
        IconButton(icon: const Icon(Icons.settings, color: Colors.grey), onPressed: () {}),
      ],
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }

  Widget _buildHealthCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Health', Icons.favorite, Colors.redAccent),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatMetric('${data.dietStreak}-Day', 'Diet Streak', Colors.greenAccent),
              _buildStatMetric('${data.sleepAvg.toStringAsFixed(1)} hrs', 'Avg Sleep', Colors.blueAccent),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(8)),
            alignment: Alignment.center,
            child: const Text('Pie Chart Placeholder (Macros/Calories)', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Finance', Icons.attach_money, Colors.green),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatMetric('\$${data.portfolioBalance.toStringAsFixed(2)}', 'Total Portfolio', Colors.white),
              _buildStatMetric(
                '${data.dailyNetChange >= 0 ? '+' : ''}\$${data.dailyNetChange.toStringAsFixed(2)}', 
                'Daily Net Change', 
                data.dailyNetChange >= 0 ? Colors.greenAccent : Colors.redAccent
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(8)),
            alignment: Alignment.center,
            child: const Text('Line Chart Placeholder (Portfolio Growth)', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Education', Icons.school, Colors.orangeAccent),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(height: 60, width: 60, child: CircularProgressIndicator(value: data.courseCompletion, backgroundColor: Colors.grey[800], color: Colors.orange)),
                      Text('${(data.courseCompletion * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Active Courses', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(height: 60, width: 60, child: CircularProgressIndicator(value: data.readingStreak / 30.0, backgroundColor: Colors.grey[800], color: Colors.purpleAccent)),
                      Text('${data.readingStreak}d', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Reading Streak', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLifeCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Life', Icons.auto_awesome, Colors.purpleAccent),
          const SizedBox(height: 16),
          _buildProgressBar('1-Year Goals', data.goal1Y, Colors.blue),
          const SizedBox(height: 8),
          _buildProgressBar('3-Year Goals', data.goal3Y, Colors.cyan),
          const SizedBox(height: 8),
          _buildProgressBar('5-Year Goals', data.goal5Y, Colors.teal),
          const SizedBox(height: 8),
          _buildProgressBar('10-Year Goals', data.goal10Y, Colors.indigo),
          const SizedBox(height: 16),
          Text('Growth Metric: ${data.abstractGrowth}', style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildStatMetric(String value, String label, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: valueColor)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildProgressBar(String label, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            Text('${(progress * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: progress, backgroundColor: Colors.grey[800], color: color, minHeight: 8, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }
}
