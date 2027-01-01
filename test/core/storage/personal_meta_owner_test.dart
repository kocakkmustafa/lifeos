// L2-018: well-being scores, goals, habit logs and reminders keep their owner.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/life/domain/services/perma_service.dart';
import 'package:lifeos/features/life/domain/services/swls_service.dart';

const _box = PersonalMetaBox.boxName;
const _deviceValues = <String, dynamic>{
  'providerCredentialDenied': {'p': true},
  'providerCredentialAccountBinding': 'binding',
  'reviewActiveDays': ['2026-12-01'],
  'reviewPromptCount': 2,
  'gemmaDownloadConsentV1': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  final day = DateTime.now();
  late Directory dir;

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_m_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await boot();
    NotificationService.initialize();
  });

  tearDown(() async {
    await NotificationService.settled;
    NotificationService.dispose();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Box<dynamic> box() => Hive.box<dynamic>(_box);

  /// What the app does on an account change (`LifeOSApp`).
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
  }

  Future<void> restart(String? user) async {
    await boot();
    NotificationService.initialize(); // a new process starts without a list
    await use(user);
  }

  /// One value for each key of a person.
  Map<String, dynamic> values(String id) => {
    'reminders': [
      {'id': id, 'title': 'reminder-$id', 'hour': 9, 'minute': 0},
    ],
    'permaScores': {
      '2026-12-01': {'notes': 'perma-$id'},
    },
    'swlsAssessments': {
      '2026-12-01': {'notes': 'swls-$id'},
    },
    'okrCycles': {
      id: {'title': 'cycle-$id'},
    },
    'okrObjectives': {
      id: {'title': 'objective-$id'},
    },
    'okrKeyResults': {
      id: {'title': 'result-$id'},
    },
    'okrHealthChecks': {
      id: {'note': 'check-$id'},
    },
    'okrMetricLinks': {
      id: {'metricName': 'metric-$id'},
    },
    'habitLogs': {
      id: {'habitId': 'log-$id'},
    },
    'story_origins': {
      'j-$id': {'story': 'sentence-$id'},
    },
    'habitStacks': {
      id: {'parentHabitId': 'stack-$id'},
    },
    'hydrationGoalMl': 2000 + id.length,
    'hydrationReminderMin': 60,
    'lastHealthSyncTime': 'time-$id',
    'source_status': {
      'healthkit': {'sourceId': 'healthkit', 'state': 'ok', 'new': id.length},
    },
    'story_bubbles_closed': ['bubble-$id'],
    'story_ask_first': id.length.isEven,
    'assistant_save_allowed': id.length.isOdd,
    'assistant_memory_allowed': id.length.isEven,
    'weekly_goals': ['sleep', id],
    'experiments': {'condition': 'workout', 'outcome': id, 'start': 20261201},
    'import_undo': {
      'run:$id': {'run': 'run:$id', 'owner': 'o', 'source': 's', 'entries': []},
    },
    'correction_rules': {
      'rule-$id': {'id': 'rule-$id', 'owner': 'o', 'kind': 'expense'},
    },
    'meaning_consent': {'v': 'meaning-v1', 'granted': true, 'at': id},
    'own_marks': {'gratitude_2026-12-24_l1': 'digest-$id'},
    'nutrition_targets': {'kcal': 2000 + id.length},
    'sick_day_answer': {
      '2026-12-24': {'answer': 'keep', 'done': <String>[id]},
    },
    'ritual_days': {
      'days': {
        '2026-12-24': {
          'morning': 'finished',
          'asked': ['spend', id],
        },
      },
    },
  };

  List<String> ids() => [for (final r in NotificationService.reminders) r.id];

  ScheduledReminder reminder(String id) => ScheduledReminder(
    id: id,
    title: 'reminder-$id',
    category: 'custom',
    hour: 9,
    minute: 0,
  );

  Future<void> addReminder(String id) async {
    NotificationService.addReminder(reminder(id));
    await NotificationService.settled;
  }

  const perma = PERMAService();
  const swls = SWLSService();

  Future<void> score(String note) async {
    await perma.saveDailyScores(
      PERMADailyEntry(date: day, scores: {'positive': 7}, notes: note),
    );
    await swls.saveWeeklyAssessment(
      SWLSAssessment(
        week: day,
        responses: {for (final q in SWLSService.questionIds) q: 5},
        score: 25,
        notes: note,
      ),
    );
  }

  List<String?> notes() => [
    perma.getTodayEntry()?.notes,
    swls.getWeeklyAssessment(day)?.notes,
  ];

  test('each account and the guest see their own values', () async {
    await use('acct-a');
    await score('a');
    await addReminder('a');
    await HiveService.writeHydrationGoalMl(1800);
    await use(null);
    expect(notes(), [null, null]);
    expect(ids(), isEmpty);
    expect(HiveService.readHydrationGoalMl(), 2500);
    await score('g');
    await addReminder('g');
    await use('acct-b');
    expect(notes(), [null, null]);
    expect(ids(), isEmpty);
    await score('b');
    await addReminder('b');
    expect(notes(), ['b', 'b']);
    await use('acct-a');
    expect(notes(), ['a', 'a']);
    expect(ids(), ['a']);
    expect(HiveService.readHydrationGoalMl(), 1800);
    await restart(null);
    expect(notes(), ['g', 'g']);
    expect(ids(), ['g']);
  });

  test('every key is of a person or of the device', () async {
    await use('acct-a');
    expect(PersonalMetaBox.personalKeys, values('a').keys.toSet());
    expect(PersonalMetaBox.keys.difference(PersonalMetaBox.personalKeys), {
      ..._deviceValues.keys,
      'reviewLastPromptAt',
      'debugPremiumOverride',
    });
    await PersonalMetaBox.write({...values('a'), ..._deviceValues});
    await use('acct-b');
    expect(PersonalMetaBox.read(), _deviceValues);
    await PersonalMetaBox.write(values('b'));
    expect(PersonalMetaBox.read(), {...values('b'), ..._deviceValues});
    await use('acct-a');
    expect(PersonalMetaBox.read(), {...values('a'), ..._deviceValues});
  });

  test('remove takes the value of the current account only', () async {
    await use('acct-a');
    await PersonalMetaBox.write(values('a'));
    await use('acct-b');
    await PersonalMetaBox.write(values('b'));
    await PersonalMetaBox.remove('permaScores');
    expect(PersonalMetaBox.read()['permaScores'], isNull);
    await use('acct-a');
    expect(PersonalMetaBox.read()['permaScores'], values('a')['permaScores']);
  });

  test('the hydration goal shown follows the account', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await use('acct-a');
    await HiveService.writeHydrationGoalMl(1800);
    c.invalidate(hydrationGoalMlProvider);
    expect(c.read(hydrationGoalMlProvider), 1800);
    await use('acct-b');
    expect(c.read(hydrationGoalMlProvider), 2500);
  });

  group('reminders', () {
    test('change with the account before its records have moved', () async {
      await use('acct-a');
      await addReminder('a');
      ScopeService.setCurrentUserId('acct-b');
      expect(ids(), isEmpty);
      ScopeService.setCurrentUserId('acct-a');
      expect(ids(), ['a']);
    });

    test('a waiting change is stored for the account that made it', () async {
      await use('acct-a');
      await addReminder('a');
      NotificationService.addReminder(reminder('a2'));
      ScopeService.setCurrentUserId('acct-b');
      NotificationService.addReminder(reminder('b'));
      await NotificationService.settled;
      expect(ids(), ['b']);
      await use('acct-a');
      expect(ids(), ['a', 'a2']);
    });

    test(
      'after a failed write the list is that of the current account',
      () async {
        await use('acct-a');
        await addReminder('a');
        NotificationService.debugWriter = (_) async {
          ScopeService.setCurrentUserId('acct-b');
          throw StateError('write failed');
        };
        addTearDown(() => NotificationService.debugWriter = null);
        await addReminder('a2');
        expect(ids(), isEmpty);
      },
    );

    test('the hydration timer runs only for the one who set it', () async {
      await use('acct-a');
      await NotificationService.setHydrationInterval(30);
      expect(NotificationService.hydrationTimerActive, isTrue);
      await use('acct-b');
      expect(NotificationService.hydrationInterval, 0);
      expect(NotificationService.hydrationTimerActive, isFalse);
      await use('acct-a');
      expect(NotificationService.hydrationTimerActive, isTrue);
      await NotificationService.setHydrationInterval(0);
      expect(NotificationService.hydrationTimerActive, isFalse);
    });
  });

  group('values with a bare key', () {
    test('without a known owner stay with the guest, then move once', () async {
      await use(null);
      await PersonalMetaBox.write(_deviceValues);
      await box().putAll(values('bare'));
      await restart(null);
      expect(PersonalMetaBox.read(), {...values('bare'), ..._deviceValues});
      expect(ids(), ['bare']);
      await use('acct-a');
      expect(PersonalMetaBox.read(), {...values('bare'), ..._deviceValues});
      expect(ids(), ['bare']);
      expect(box().keys.where((k) => !'$k'.contains('::')).toSet(), {
        ..._deviceValues.keys,
      });
      await restart('acct-b');
      expect(PersonalMetaBox.read(), _deviceValues);
      expect(ids(), isEmpty);
      await use(null);
      expect(PersonalMetaBox.read(), _deviceValues);
    });

    test('go to the known owner, whoever is signed in', () async {
      await use('acct-a');
      await PersonalMetaBox.write(_deviceValues);
      await box().putAll(values('bare'));
      ScopeService.setCurrentUserId('acct-b');
      expect(PersonalMetaBox.read(), _deviceValues, reason: 'before the move');
      await restart('acct-b');
      expect(PersonalMetaBox.read(), _deviceValues);
      await use('acct-a');
      expect(PersonalMetaBox.read(), {...values('bare'), ..._deviceValues});
    });

    test('from app_meta go the same way', () async {
      await use('acct-a');
      await HiveService.writeAppMeta({
        ...HiveService.readAppMeta()!,
        ...values('old'),
      });
      ScopeService.setCurrentUserId('acct-b');
      expect(PersonalMetaBox.read(), isEmpty);
      await restart('acct-b');
      expect(PersonalMetaBox.read(), isEmpty);
      await use('acct-a');
      expect(PersonalMetaBox.read(), values('old'));
      expect(
        HiveService.readAppMeta()!.keys.where(PersonalMetaBox.keys.contains),
        isEmpty,
      );
    });

    test('an old copy in app_meta never replaces or joins a newer value; '
        'it goes with its account', () async {
      await use('acct-a');
      await PersonalMetaBox.write({'reminders': values('new')['reminders']});
      await HiveService.writeAppMeta({
        ...HiveService.readAppMeta()!,
        'reminders': values('old')['reminders'],
      });
      await restart('acct-a');
      await restart('acct-a');
      expect(ids(), ['new']);
      expect(HiveService.readAppMeta()!['reminders'], isNotNull);
      await HiveService.clearScopeData('acct-b');
      expect(HiveService.readAppMeta()!['reminders'], isNotNull);
      await HiveService.clearScopeData('acct-a');
      expect(HiveService.readAppMeta()!['reminders'], isNull);
    });

    test('join a different value of the owner, nothing is lost', () async {
      await use('acct-a');
      await PersonalMetaBox.write(values('own'));
      await box().putAll(values('bare'));
      await restart('acct-a');
      expect(ids(), ['own', 'bare']);
      expect((PersonalMetaBox.read()['habitLogs'] as Map).keys.toSet(), {
        'own',
        'bare',
      });
      // One entry in two versions: the owner's is shown, the other is kept.
      expect(PersonalMetaBox.read()['permaScores'], {
        '2026-12-01': {'notes': 'perma-own'},
      });
      expect(
        box().get('acct-a::permaScores::aside'),
        values('bare')['permaScores'],
      );
      expect(PersonalMetaBox.read()['hydrationGoalMl'], 2003);
      expect(box().get('acct-a::hydrationGoalMl::aside'), 2004);
    });
  });

  test('guest values follow the first account once', () async {
    await score('g');
    await addReminder('g');
    await use('acct-a');
    expect(notes(), ['g', 'g']);
    expect(ids(), ['g']);
    await use(null);
    expect(notes(), [null, null]);
    expect(ids(), isEmpty);
    await score('later');
    await restart('acct-a');
    expect(notes(), ['g', 'g']);
  });

  test('a write that overlaps the move keeps what the move brings', () async {
    await use(null);
    await PersonalMetaBox.write(_deviceValues);
    await box().putAll(values('g'));
    ScopeService.setCurrentUserId('acct-a');
    final move = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    NotificationService.addReminder(reminder('a'));
    await PersonalMetaBox.write({'okrCycles': values('a')['okrCycles']});
    await move;
    await NotificationService.settled;
    expect(ids(), unorderedEquals(['g', 'a']));
    expect((PersonalMetaBox.read()['okrCycles'] as Map).keys.toSet(), {
      'g',
      'a',
    });
  });

  test('taking over old copies keeps what app_meta got meanwhile', () async {
    await PersonalMetaBox.write(_deviceValues);
    var meta = <String, dynamic>{...values('old')};
    await PersonalMetaBox.migrateLegacy(
      readMeta: () => {...meta},
      writeMeta: (next) async => meta = next,
      compactMeta: () async {},
      readBack: (k) {
        meta['guestDataClaim'] = {'owner': 'acct-a'};
        return box().get(k);
      },
    );
    expect(meta, {
      'guestDataClaim': {'owner': 'acct-a'},
    });
  });

  group('account deletion', () {
    test('takes only the values of that account', () async {
      await PersonalMetaBox.write(_deviceValues);
      for (final (user, id) in [
        ('acct-a', 'a'),
        ('acct-b', 'b'),
        (null, 'g'),
      ]) {
        await use(user);
        await PersonalMetaBox.write(values(id));
      }
      expect(await HiveService.clearScopeData('acct-b'), greaterThan(0));
      expect(box().keys.where((k) => '$k'.startsWith('acct-b::')), isEmpty);
      expect(PersonalMetaBox.read(), {...values('g'), ..._deviceValues});
      await use('acct-a');
      expect(PersonalMetaBox.read(), {...values('a'), ..._deviceValues});
    });

    test('bare values go only with their owner', () async {
      await use('acct-a');
      await PersonalMetaBox.write(_deviceValues);
      await box().putAll(values('bare'));
      await HiveService.clearScopeData('acct-b');
      expect(box().length, values('bare').length + _deviceValues.length);
      await HiveService.clearScopeData('acct-a');
      expect(box().toMap(), _deviceValues);
    });
  });

  group('export', () {
    Future<String> exported() async {
      final zip = ZipDecoder().decodeBytes(
        await FullExportService(
          databases: const {},
          appVersion: '9.9.9',
        ).buildZip(),
      );
      return [
        for (final name in [_box, 'app_meta'])
          utf8.decode(zip.findFile('boxes/$name.json')!.content as List<int>),
      ].join();
    }

    test('holds the values of the current account and the device', () async {
      await PersonalMetaBox.write(_deviceValues);
      const users = [('acct-a', 'aa'), ('acct-b', 'bb'), (null, 'gg')];
      for (final (user, id) in users) {
        await use(user);
        await PersonalMetaBox.write(values(id));
      }
      const kinds = [
        ...['reminder', 'perma', 'swls', 'cycle', 'objective', 'result'],
        ...['check', 'metric', 'log', 'stack', 'time'],
      ];
      await box().put('acct-a::okrCycles::aside', {'title': 'aside-aa'});
      await box().put('acct-a::hydrationGoalMl', 7123);
      await box().put('acct-a::hydrationReminderMin', 7456);
      for (final (user, id) in users) {
        await use(user);
        final json = await exported();
        for (final own in ['aside-aa', '7123', '7456']) {
          expect(json.contains(own), id == 'aa', reason: '$own for $id');
        }
        for (final (_, other) in users) {
          for (final kind in kinds) {
            expect(json.contains('"$kind-$other"'), id == other);
          }
        }
        expect(json, contains('reviewActiveDays'));
      }
    });

    test('holds bare values and old copies only for their owner', () async {
      await use('acct-a');
      await PersonalMetaBox.write(_deviceValues);
      await box().put('permaScores', values('box')['permaScores']);
      await HiveService.writeAppMeta({
        ...HiveService.readAppMeta()!,
        'swlsAssessments': values('meta')['swlsAssessments'],
      });
      expect(
        await exported(),
        allOf(contains('perma-box'), contains('swls-meta')),
      );
      ScopeService.setCurrentUserId('acct-b');
      final other = await exported();
      expect(other, isNot(contains('perma-box')));
      expect(other, isNot(contains('swls-meta')));
    });
  });
}
