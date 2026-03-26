import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

class TodayGlassHeader extends ConsumerWidget {
  const TodayGlassHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopBar(context, ref),
        const SizedBox(height: 16),
        _buildDateSelector(context, ref),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authUserProvider);
    final user = authState.value;
    final email = user?.email ?? '';
    final name = email.isNotEmpty ? email.split('@').first : 'Guest';
    final capitalizedName =
        name.isNotEmpty ? '${name[0].toUpperCase()}${name.substring(1)}' : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: GlassTheme.glassBorder,
            child: Icon(Icons.person, color: GlassTheme.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Good morning,',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  capitalizedName,
                  style: const TextStyle(
                    color: GlassTheme.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: GlassTheme.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(todayDateProvider);
    final now = DateTime.now();
    // Generate an array of 7 days around the selected date
    final List<DateTime> dates = List.generate(
      7,
      (index) => selectedDate.add(Duration(days: index - 3)),
    );

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;

          final isToday = date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;

          return GestureDetector(
            onTap: () {
              ref.read(todayDateProvider.notifier).state = date;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              width: 52,
              decoration: BoxDecoration(
                color: isSelected
                    ? GlassTheme.accentGreen.withValues(alpha: 0.2)
                    : GlassTheme.glassWhite.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? GlassTheme.accentGreen
                      : GlassTheme.glassBorder.withValues(alpha: 0.5),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date).substring(0, 3).toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? GlassTheme.white : Colors.white54,
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected ? GlassTheme.white : Colors.white70,
                      fontSize: 18,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  if (isToday)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: GlassTheme.accentOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
