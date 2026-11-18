import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/domain/today/repositories/today_repository.dart';

/// Pure logic for evaluating today's card completion.
class CompletionEvaluators {
  final TodayRepository _repository;

  CompletionEvaluators(this._repository);

  Future<CardCompletionResult> evaluate(
    TodayCardType type,
    String date,
    Map<String, dynamic> payload,
  ) async {
    if (type.name == TodayCardType.healthWorkout.name) {
      final hasFlag = await _repository.hasDailyEntryFlag(date, 'health');
      if (hasFlag) {
        return CardCompletionResult.done();
      }
    }

    if (type.name == TodayCardType.routine.name) {
      final routineId = payload['routineId'] as String?;
      if (routineId != null) {
        final log = await _repository.getRoutineLog(routineId, date);
        if (log != null) {
          if (log.completed == true) {
            return CardCompletionResult.done();
          } else {
            return const CardCompletionResult(
              status: CardCompletionStatus.partial,
              progress: 0.5,
            );
          }
        }
      }
    }

    return CardCompletionResult.notStarted();
  }
}
