import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Displays upcoming bills and recurring transactions in a timeline view.
class FinancialCalendarCard extends StatelessWidget {
  final List<UpcomingBill> bills;

  const FinancialCalendarCard({super.key, required this.bills});

  @override
  Widget build(BuildContext context) {
    final totalUpcoming =
        bills.fold<double>(0, (sum, b) => sum + b.amount);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.calendar_month,
                      color: GlassTheme.accentOrange, size: 20),
                  SizedBox(width: 8),
                  Text('Upcoming Bills',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
              Text(
                '${totalUpcoming.toStringAsFixed(0)} total',
                style: const TextStyle(
                    color: Color(0xFF8A887F), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (bills.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No upcoming bills',
                    style: TextStyle(color: Color(0xFF8A887F))),
              ),
            )
          else
            ...bills.take(5).map(_billRow),
        ],
      ),
    );
  }

  Widget _billRow(UpcomingBill bill) {
    final isToday = bill.daysUntilDue == 0;
    final isSoon = bill.daysUntilDue <= 2;
    final dateLabel = isToday
        ? 'Today'
        : bill.daysUntilDue == 1
            ? 'Tomorrow'
            : '${bill.daysUntilDue} days';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Timeline dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSoon ? const Color(0xFFA84A3A) : GlassTheme.accentGreen,
            ),
          ),
          const SizedBox(width: 12),
          // Bill info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(bill.name,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                    ),
                    Text(
                      bill.amount.toStringAsFixed(0),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      dateLabel,
                      style: TextStyle(
                        color: isSoon ? const Color(0xFFA84A3A) : const Color(0xFF8A887F),
                        fontSize: 11,
                        fontWeight:
                            isSoon ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MMM d').format(bill.dueDate),
                      style: const TextStyle(
                          color: Colors.white24, fontSize: 11),
                    ),
                    if (bill.isSubscription) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Sub',
                            style: TextStyle(
                                color: Color(0xFF8A887F), fontSize: 9)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UpcomingBill {
  final String name;
  final double amount;
  final DateTime dueDate;
  final int daysUntilDue;
  final String category;
  final bool isSubscription;

  const UpcomingBill({
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.daysUntilDue,
    required this.category,
    this.isSubscription = false,
  });
}
