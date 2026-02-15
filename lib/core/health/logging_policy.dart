import 'package:flutter/foundation.dart';

enum LogVerbosity { quiet, normal, verbose }

class LoggingPolicy {
  static LogVerbosity defaultVerbosity() {
    return kReleaseMode ? LogVerbosity.quiet : LogVerbosity.verbose;
  }

  static LogVerbosity fromString(String? value) {
    switch (value) {
      case 'normal':
        return LogVerbosity.normal;
      case 'verbose':
        return LogVerbosity.verbose;
      case 'quiet':
      default:
        return LogVerbosity.quiet;
    }
  }

  static bool shouldLogInfo(LogVerbosity verbosity) {
    return verbosity != LogVerbosity.quiet;
  }

  static bool shouldLog(String level, LogVerbosity verbosity) {
    if (level == 'warn' || level == 'error') return true;
    if (level == 'info') return shouldLogInfo(verbosity);
    return shouldLogInfo(verbosity);
  }
}
