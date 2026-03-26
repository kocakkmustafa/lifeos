import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';

/// View model for a single Today card — fully computed, ready for UI.
///
/// UI receives this and renders it. No business logic in widgets.
class TodayCardViewModel {
  final String configId;
  final TodayCardType type;
  final String module;
  final String title;
  final String? subtitle;
  final int position;
  final CardCompletionStatus status;
  final double progress; // 0.0–1.0
  final bool isRequired;
  final String gatingTier; // 'free' | 'premium' | 'hidden'
  final Map<String, dynamic> payload;

  // Routine-specific
  final String? routineId;
  final int streak;
  final bool missedYesterday;

  // Error/fallback info
  final String? disableReason;
  final String? errorMessage;

  const TodayCardViewModel({
    required this.configId,
    required this.type,
    required this.module,
    required this.title,
    this.subtitle,
    required this.position,
    required this.status,
    this.progress = 0.0,
    this.isRequired = false,
    this.gatingTier = 'free',
    this.payload = const {},
    this.routineId,
    this.streak = 0,
    this.missedYesterday = false,
    this.disableReason,
    this.errorMessage,
  });

  bool get isDone => status == CardCompletionStatus.done;
  bool get isLocked => status == CardCompletionStatus.locked;
  bool get isDisabled => status == CardCompletionStatus.disabled;
}

/// Complete view model for the Today screen.
class TodayViewModel {
  final List<TodayCardViewModel> cards;
  final double overallProgress; // 0.0–1.0
  final bool dayCompleted;
  final String dateKey; // YYYY-MM-DD
  final int requiredCount;
  final int completedCount;

  final List<TodayCardViewModel> routineCards;
  final bool hasAnyHealth;
  final bool hasEducation;
  final bool hasFinance;
  final bool hasLife;

  const TodayViewModel({
    required this.cards,
    required this.overallProgress,
    required this.dayCompleted,
    required this.dateKey,
    required this.requiredCount,
    required this.completedCount,
    required this.routineCards,
    required this.hasAnyHealth,
    required this.hasEducation,
    required this.hasFinance,
    required this.hasLife,
  });

  factory TodayViewModel.empty(String dateKey) => TodayViewModel(
        cards: const [],
        overallProgress: 0.0,
        dayCompleted: false,
        dateKey: dateKey,
        requiredCount: 0,
        completedCount: 0,
        routineCards: const [],
        hasAnyHealth: false,
        hasEducation: false,
        hasFinance: false,
        hasLife: false,
      );
}
