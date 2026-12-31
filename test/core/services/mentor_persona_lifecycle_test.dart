import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('persona-lifetime-');
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test(
    'closing persona UI during persistence keeps selection without stale state',
    () async {
      final notifier = MentorPersonaNotifier();
      final saving = notifier.select(MentorPersona.stoic);
      notifier.dispose();
      await expectLater(saving, completes);
      expect(MentorPersonaService.currentSync(), MentorPersona.stoic);
    },
  );

  test('mounted persona UI publishes selection after persistence', () async {
    final notifier = MentorPersonaNotifier();
    addTearDown(notifier.dispose);
    await notifier.select(MentorPersona.tough);
    expect(notifier.state, MentorPersona.tough);
    expect(MentorPersonaService.currentSync(), MentorPersona.tough);
  });

  test('a choice made while an erase runs is not kept', () async {
    final notifier = MentorPersonaNotifier();
    addTearDown(notifier.dispose);
    await BackupLifecycle.wipe(() => notifier.select(MentorPersona.tough));
    expect(notifier.state, MentorPersona.calm);
    expect(MentorPersonaService.currentSync(), MentorPersona.calm);
    await notifier.select(MentorPersona.stoic);
    expect(notifier.state, MentorPersona.stoic);
  });
}
