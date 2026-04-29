enum CardCompletionStatus {
  notStarted,
  partial,
  done,
  locked,
  disabled,
  error,
}

class CardCompletionResult {
  final CardCompletionStatus status;
  final double progress;
  final bool isCompleted;

  const CardCompletionResult({
    required this.status,
    this.progress = 0.0,
    this.isCompleted = false,
  });

  factory CardCompletionResult.done() => const CardCompletionResult(
        status: CardCompletionStatus.done,
        progress: 1.0,
        isCompleted: true,
      );

  factory CardCompletionResult.notStarted() => const CardCompletionResult(
        status: CardCompletionStatus.notStarted,
        progress: 0.0,
        isCompleted: false,
      );
}
