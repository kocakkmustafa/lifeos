import 'package:flutter/material.dart';

class HealthTimelineWidget extends StatelessWidget {
  const HealthTimelineWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data for prototype - in real app would aggregate from logs/providers
    final events = [
      _Event('07:30', 'Morning Vitamins', Icons.medication, const Color(0xFFC86B3C)),
      _Event('08:00', 'Breakfast: Oatmeal', Icons.restaurant, const Color(0xFF6B8E5A)),
      _Event('09:30', 'Workout: Upper Body', Icons.fitness_center, const Color(0xFFA84A3A)),
      _Event('12:00', 'Lunch: Salad', Icons.restaurant, const Color(0xFF6B8E5A)),
      _Event('14:00', 'Water: 500ml', Icons.local_drink, const Color(0xFF5A6B8E)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Timeline',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
              TextButton(
                  onPressed: () {},
                  child: const Text('View All',
                      style: TextStyle(color: Color(0xFF5C5A53)))),
            ],
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              return _buildEventCard(events[index], index == events.length - 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard(_Event event, bool isLast) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2DFD7)),
            ),
            child: Icon(event.icon, size: 20, color: event.color),
          ),
          const SizedBox(height: 8),
          Text(event.time,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8A887F))),
          const SizedBox(height: 2),
          Text(
            event.title,
            style: const TextStyle(fontSize: 12, color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Event {
  final String time;
  final String title;
  final IconData icon;
  final Color color;

  _Event(this.time, this.title, this.icon, this.color);
}
