// LIFEOS-M06: a file under lib/ that no import chain from lib/main.dart
// reaches is not part of the app. New ones stay out; the ones kept on purpose
// are listed here with the reason.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _bridge = 'local event bridge, built and switched off';
const _sync = 'sync and key recovery, not wired yet';
const _stored = 'describes a stored format of earlier versions';
const _twin = 'Dart side of the record rules the native library mirrors';
const _proof = 'used by tests of stored data of each account';
const _versions = 'record versions and conflicts, not wired yet';
const _choice = 'open choice strip and its rules, not wired yet';

const _education = 'lib/features/education';

const _kept = <String, String>{
  'lib/core/crypto/sync_device_key_service.dart': _sync,
  'lib/core/sync/sync_recovery_audit.dart': _sync,
  'lib/core/sync/sync_recovery_state_machine.dart': _sync,
  'lib/core/database/encrypted_db_migrator.dart': 'migration reader',
  'lib/core/event_bridge/event_bridge_audit.dart': _bridge,
  'lib/core/event_bridge/event_bridge_config.dart': _bridge,
  'lib/core/event_bridge/event_bridge_provider.dart': _bridge,
  'lib/core/event_bridge/event_bridge_service.dart': _bridge,
  'lib/core/event_bridge/event_consent.dart': _bridge,
  'lib/core/event_bridge/event_reason.dart': _bridge,
  'lib/core/event_bridge/event_stores.dart': _bridge,
  'lib/core/event_bridge/permitted_event.dart': _bridge,
  'lib/core/event_bridge/permitted_event_validator.dart': _bridge,
  'lib/core/sync/record_seal.dart': _versions,
  'lib/domain/write_gate/record_conflicts.dart': _versions,
  'lib/domain/write_gate/record_merge.dart': _versions,
  'lib/domain/write_gate/record_choices.dart': _choice,
  'lib/shared/widgets/open_choice_strip.dart': _choice,
  'lib/domain/registry/effective_visibility.dart': _twin,
  'lib/domain/registry/record_decision.dart': _twin,
  'lib/features/brain/presentation/mood_checkin.dart': 'open change',
  'lib/core/services/review_prompt_service.dart': 'store review request',
  'lib/data/repositories/today_repository_impl.dart': _proof,
  'lib/domain/today/repositories/today_repository.dart': _proof,
  'lib/features/life/domain/services/perma_service.dart': _proof,
  'lib/features/life/domain/services/swls_service.dart': _proof,
  'lib/features/today/data/capture_event_store.dart': _proof,
  'lib/shared/design/life_strings_ben_c.dart': 'labels held by text guards',
  'lib/hive_registrar.g.dart': 'generated',
  '$_education/data/models/growth_profile_model.dart': _stored,
  '$_education/data/models/growth_profile_model.g.dart': _stored,
  '$_education/data/models/growth_recommendation_model.dart': _stored,
  '$_education/data/models/growth_recommendation_model.g.dart': _stored,
  '$_education/data/models/skill_metric_model.dart': _stored,
  '$_education/data/models/skill_metric_model.g.dart': _stored,
  '$_education/models/education_models.dart': _stored,
  '$_education/models/education_models.g.dart': _stored,
  '$_education/domain/entities/growth_profile.dart': _stored,
  '$_education/domain/entities/growth_profile.freezed.dart': _stored,
  '$_education/domain/entities/growth_profile.g.dart': _stored,
  '$_education/domain/entities/growth_recommendation.dart': _stored,
  '$_education/domain/entities/growth_recommendation.freezed.dart': _stored,
  '$_education/domain/entities/growth_recommendation.g.dart': _stored,
  '$_education/domain/entities/skill_metric.dart': _stored,
  '$_education/domain/entities/skill_metric.freezed.dart': _stored,
  '$_education/domain/entities/skill_metric.g.dart': _stored,
};

final _directive = RegExp(
  r'^\s*(?:import|export|part)\s+(?!of\b)([^;]+);',
  multiLine: true,
);
final _address = RegExp('''['"]([^'"]+\\.dart)['"]''');

Set<String> _reached(Set<String> files) {
  final reached = <String>{};
  final open = ['lib/main.dart'];
  while (open.isNotEmpty) {
    final file = open.removeLast();
    if (!files.contains(file) || !reached.add(file)) continue;
    for (final d in _directive.allMatches(File(file).readAsStringSync())) {
      for (final a in _address.allMatches(d[1]!)) {
        final to = a[1]!;
        if (to.startsWith('package:lifeos/')) {
          open.add('lib/${to.substring('package:lifeos/'.length)}');
        } else if (!to.contains(':')) {
          open.add(Uri.parse(file).resolve(to).path);
        }
      }
    }
  }
  return reached;
}

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path.replaceAll(r'\', '/'))
      .where((p) => p.endsWith('.dart'))
      .toSet();
  final unreached = files.difference(_reached(files));

  test('no new file that the app start does not reach', () {
    expect(
      unreached.difference(_kept.keys.toSet()).toList()..sort(),
      isEmpty,
      reason: 'import it from the app, remove it, or list it with a reason',
    );
  });

  test('every kept entry is still a file the app does not reach', () {
    expect(_kept.keys.toSet().difference(unreached).toList()..sort(), isEmpty);
  });
}
