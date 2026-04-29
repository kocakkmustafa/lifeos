enum RecoveryOption {
  retry,
  wipe,
  diagnostics,
  support,
}

class RecoveryOrchestrator {
  static RecoveryOption getRecommendedOption(String? failureType) {
    if (failureType == null) return RecoveryOption.retry;

    final type = failureType.toLowerCase();
    if (type.contains('key') || type.contains('mismatch')) {
      // If encryption key is fundamentally broken, wipe is often the only path
      return RecoveryOption.wipe;
    }
    if (type.contains('corruption') || type.contains('io')) {
      return RecoveryOption.diagnostics;
    }
    if (type.contains('migration')) {
      return RecoveryOption.diagnostics;
    }

    return RecoveryOption.retry;
  }

  static String getInstruction(String? failureType) {
    if (failureType == null) return 'Try restarting the app.';
    
    final type = failureType.toLowerCase();
    if (type.contains('key') || type.contains('mismatch')) {
      return 'The security key for your data is invalid. A factory reset may be required.';
    }
    if (type.contains('corruption')) {
      return 'Data corruption detected. Run diagnostics to attempt repair.';
    }
    if (type.contains('migration')) {
      return 'An error occurred during a database update.';
    }
    
    return 'An unknown error occurred ($failureType).';
  }
}
