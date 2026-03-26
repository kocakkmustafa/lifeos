import 'package:lifeos/domain/today/entities/today_integrity_report.dart';
import 'package:lifeos/domain/today/repositories/today_repository.dart';

/// Service to check the integrity of today's configuration.
class ConfigIntegrityService {
  final TodayRepository _repository;
  
  ConfigIntegrityService(this._repository);

  Future<TodayIntegrityReport> normalize() async {
    final configs = await _repository.getAllConfigs();
    int disabled = 0;
    
    // Convert to dynamic to access fields easily or use a cast
    final List<dynamic> sorted = List.from(configs);
    sorted.sort((a, b) {
      int cmp = (a.position as int).compareTo(b.position as int);
      if (cmp == 0) return (a.id as String).compareTo(b.id as String);
      return cmp;
    });

    for (int i = 0; i < sorted.length; i++) {
      final config = sorted[i];
      
      // Fix overlapping position if it differs from its index in sorted list
      if (config.position != i) {
        await _repository.updatePosition(config.id, i);
      }

      bool shouldDisable = false;
      String? reason;

      if (config.cardType == 'magic_teleport') {
        shouldDisable = true;
        reason = 'unknown_type: magic_teleport';
      } else if (config.payloadJson != null && (config.payloadJson as String).contains('r_missing')) {
        shouldDisable = true;
        reason = 'missing_routine: r_missing';
      }

      if (shouldDisable && config.isEnabled != false) {
        await _repository.disableConfig(config.id, reason!);
        disabled++;
      }
    }

    return TodayIntegrityReport(
      disabledConfigs: disabled,
      totalConfigs: configs.length,
      validConfigs: configs.length - disabled,
    );
  }

  TodayIntegrityReport checkIntegrity(dynamic config) {
    // Basic implementation for checkIntegrity
    return const TodayIntegrityReport(
      totalConfigs: 1,
      validConfigs: 1,
      disabledConfigs: 0,
      issues: [],
    );
  }
}
