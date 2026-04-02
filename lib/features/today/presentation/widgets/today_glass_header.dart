import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

class TodayGlassHeader extends ConsumerWidget {
  const TodayGlassHeader({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'Good night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }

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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: GlassTheme.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: GlassTheme.primary.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                capitalizedName.isNotEmpty ? capitalizedName[0] : 'G',
                style: const TextStyle(
                  color: GlassTheme.bgPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _greeting(),
                  style: GlassTheme.bodySmall.copyWith(
                    color: GlassTheme.textTertiary,
                  ),
                ),
                Text(
                  capitalizedName,
                  style: GlassTheme.headingSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: GlassTheme.cardGlass,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: GlassTheme.cardBorder),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: GlassTheme.textSecondary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(todayDateProvider);
    final now = DateTime.now();
    final List<DateTime> dates = List.generate(
      7,
      (index) => selectedDate.add(Duration(days: index - 3)),
    );

    return SizedBox(
      height: 68,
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
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 6.0),
              width: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? GlassTheme.primary.withValues(alpha: 0.12)
                    : GlassTheme.cardGlass,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? GlassTheme.primary.withValues(alpha: 0.5)
                      : GlassTheme.cardBorder,
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date).substring(0, 3).toUpperCase(),
                    style: GlassTheme.label.copyWith(
                      color: isSelected
                          ? GlassTheme.primary
                          : GlassTheme.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected
                          ? GlassTheme.textPrimary
                          : GlassTheme.textSecondary,
                      fontSize: 17,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (isToday)
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: GlassTheme.primary,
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
