import 'package:flutter/material.dart';

class TodayData {
  String workoutSplit;
  List<Map<String, dynamic>> exercises;
  double targetWater;
  double currentWater;
  int targetCalories;
  int currentCalories;
  String targetMacros;
  
  bool hasUniversityClassesToday;
  List<Map<String, dynamic>> activeCourses;
  int readingTargetPages;
  int currentReadingPages;

  String topPriorityTask;

  TodayData({
    required this.workoutSplit,
    required this.exercises,
    required this.targetWater,
    required this.currentWater,
    required this.targetCalories,
    required this.currentCalories,
    required this.targetMacros,
    required this.hasUniversityClassesToday,
    required this.activeCourses,
    required this.readingTargetPages,
    required this.currentReadingPages,
    required this.topPriorityTask,
  });
}

class TodayScreen extends StatefulWidget {
  final TodayData data;

  const TodayScreen({super.key, required this.data});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _expenseController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Today Execution', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHealthCard(),
            const SizedBox(height: 16),
            _buildEducationCard(),
            const SizedBox(height: 16),
            _buildFinanceCard(),
            const SizedBox(height: 16),
            _buildDailyAlignmentCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardContainer({required String title, required IconData icon, required Color color, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildHealthCard() {
    return _buildCardContainer(
      title: 'Health',
      icon: Icons.fitness_center,
      color: Colors.redAccent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Workout: ${widget.data.workoutSplit}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.sync, size: 16),
                label: const Text('Sync Health Data'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800], padding: const EdgeInsets.symmetric(horizontal: 8)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.data.exercises.map((e) => CheckboxListTile(
            title: Text(e['name'], style: const TextStyle(color: Colors.white70)),
            subtitle: Text('${e['sets']}x${e['reps']}', style: const TextStyle(color: Colors.grey)),
            value: e['completed'],
            onChanged: (v) => setState(() => e['completed'] = v),
            activeColor: Colors.redAccent,
            checkColor: Colors.black,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
          )),
          const Divider(color: Colors.grey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Water (Liters)', style: TextStyle(color: Colors.white70)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.blueAccent), onPressed: () => setState(() => widget.data.currentWater = (widget.data.currentWater - 0.25).clamp(0.0, 10.0))),
                  Text('${widget.data.currentWater.toStringAsFixed(2)} / ${widget.data.targetWater.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.blueAccent), onPressed: () => setState(() => widget.data.currentWater += 0.25)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Calories', style: TextStyle(color: Colors.white70)),
              Text('${widget.data.currentCalories} / ${widget.data.targetCalories} kcal', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: widget.data.currentCalories / widget.data.targetCalories, backgroundColor: Colors.grey[800], color: Colors.orangeAccent),
        ],
      ),
    );
  }

  Widget _buildEducationCard() {
    return _buildCardContainer(
      title: 'Education',
      icon: Icons.school,
      color: Colors.orangeAccent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.data.hasUniversityClassesToday) ...[
            const Text('University Classes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const ListTile(
              title: Text('Computer Science 101', style: TextStyle(color: Colors.white70)),
              subtitle: Text('10:00 AM - 11:30 AM', style: TextStyle(color: Colors.grey)),
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(color: Colors.grey),
          ],
          const Text('Active Courses', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ...widget.data.activeCourses.map((c) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(c['name'], style: const TextStyle(color: Colors.white70)),
                  Text('${(c['progress'] * 100).toInt()}%', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              Slider(
                value: c['progress'],
                onChanged: (v) => setState(() => c['progress'] = v),
                activeColor: Colors.orangeAccent,
                inactiveColor: Colors.grey[800],
              ),
            ],
          )),
          const Divider(color: Colors.grey),
          const Text('Reading Target', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pages read today', style: TextStyle(color: Colors.white70)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.remove, color: Colors.purpleAccent), onPressed: () => setState(() => widget.data.currentReadingPages = (widget.data.currentReadingPages - 1).clamp(0, 1000))),
                  Text('${widget.data.currentReadingPages} / ${widget.data.readingTargetPages}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.add, color: Colors.purpleAccent), onPressed: () => setState(() => widget.data.currentReadingPages += 1)),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceCard() {
    return _buildCardContainer(
      title: 'Finance',
      icon: Icons.attach_money,
      color: Colors.green,
      child: Column(
        children: [
          TextField(
            controller: _incomeController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Ad-hoc Income (\$)',
              labelStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[850],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              suffixIcon: IconButton(icon: const Icon(Icons.add, color: Colors.greenAccent), onPressed: () {
                _incomeController.clear();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Income logged')));
              }),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _expenseController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Ad-hoc Expense (\$)',
              labelStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[850],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              suffixIcon: IconButton(icon: const Icon(Icons.remove, color: Colors.redAccent), onPressed: () {
                _expenseController.clear();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense logged')));
              }),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAlignmentCard() {
    return _buildCardContainer(
      title: 'Daily Alignment',
      icon: Icons.auto_awesome,
      color: Colors.purpleAccent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Priority Today', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(widget.data.topPriorityTask, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Journal...')));
              },
              icon: const Icon(Icons.edit_note, color: Colors.white),
              label: const Text('Log to Journal', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
