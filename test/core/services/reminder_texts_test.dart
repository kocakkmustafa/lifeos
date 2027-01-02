// Every planned reminder uses fixed, neutral texts. What it is about is read
// in the app. Checked on the calls that reach the plugin, in all languages.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications/method_channel_awesome_notifications.dart';
import 'package:awesome_notifications/awesome_notifications_platform.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/after_database_opens.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _channel = MethodChannel('awesome_notifications');

/// Names and numbers a person could have entered.
const _entered = [
  'Metformin',
  '850',
  'Therapy',
  'Hearing aid',
  '4711',
  'rtn-x',
];

/// Kinds of the insight engine that say something about health. Steps and
/// reading are left out: the fixed texts speak of "small steps".
const _healthKinds = [
  'sleep',
  'mood',
  'weight',
  'cycle_phase',
  'energy',
  'caffeine',
  'water',
  'workout',
  'meditation',
];

const _fact = MemoryFact(
  id: 'fact-1',
  content: 'sleep and mood move together (n=4711, r=0.90)',
  addedAt: '2026-12-01T00:00:00.000',
  derivedKey: 'sleep__mood',
  sourceRefs: ['sleep', 'mood'],
  sensitive: 'health',
  lagDays: 1,
  positive: true,
);

String _tag(Locale l) => l.toLanguageTag();

/// [name] at the start of a word (endings may follow), short names as a whole
/// word: "eau" is not found in "jumeau". Japanese and Chinese have no spaces.
bool _names(String text, String name, Locale locale) {
  final word = RegExp.escape(name.toLowerCase());
  final pattern = const {'ja', 'zh', 'ko'}.contains(locale.languageCode)
      ? word
      : '(?<!\\p{L})$word${name.length < 4 ? '(?!\\p{L})' : ''}';
  return RegExp(pattern, unicode: true).hasMatch(text);
}

/// The only texts a planned reminder may have.
Set<String> _fixed(AppLocalizations l) => {
  l.routineReminderTitle,
  for (final body in [
    l.routineReminderBodyCalm,
    l.routineReminderBodyTough,
    l.routineReminderBodyStoic,
  ]) ...[body, '$body\n${l.mentorNoticeBody}'],
  l.mentorNoticeTitle,
  l.mentorNoticeBody,
  l.reengageTitle,
  l.reengageBody,
  l.earlyWindowTitle,
  l.earlyWindowBody,
  l.financeDueNotifTitle,
  l.financeDueNotifBody,
  l.financeReflectNotifTitle,
  l.financeReflectNotifBody,
  l.assetsDueNotifTitle,
  l.assetsDueNotifBody,
};

/// The real plugin class. Two calls need callback handles, which do not exist
/// in `flutter test`; they are recorded with the function they were given.
class _Plugin extends MethodChannelAwesomeNotifications {
  Map<String, Function?> listeners = {};

  @override
  Future<bool> initialize(
    String? defaultIcon,
    List<NotificationChannel> channels, {
    List<NotificationChannelGroup>? channelGroups,
    bool debug = false,
  }) async => true;

  @override
  Future<bool> setListeners({
    required ActionHandler onActionReceivedMethod,
    NotificationHandler? onNotificationCreatedMethod,
    NotificationHandler? onNotificationDisplayedMethod,
    ActionHandler? onDismissActionReceivedMethod,
  }) async {
    listeners = {
      'action': onActionReceivedMethod,
      'created': onNotificationCreatedMethod,
      'displayed': onNotificationDisplayedMethod,
      'dismissed': onDismissActionReceivedMethod,
    };
    return await methodChannel.invokeMethod<bool>('setEventHandles') ?? false;
  }
}

class _NoWidget extends Fake implements HomeWidgetService {
  @override
  Future<void> updateToday() async {}
}

class _Documents extends PathProviderPlatform {
  _Documents(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late List<MethodCall> calls;
  late bool allowed;
  late _Plugin plugin;
  String? failing;

  List<Map<Object?, Object?>> planned() => [
    for (final call in calls)
      if (call.method == 'createNewNotification')
        call.arguments as Map<Object?, Object?>,
  ];

  /// Everything of a notice except its time and technical switches.
  String shown(Map<Object?, Object?> notice) => jsonEncode({
    'content': {
      for (final e in (notice['content']! as Map).entries)
        if (e.value is String || e.value is Map) '${e.key}': e.value,
    },
    'buttons': notice['actionButtons'],
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = Directory.systemTemp.createTempSync('reminder_texts_');
    await HiveService.initForTesting(
      root.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
    ScopeService.setCurrentUserId('person-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    calls = [];
    allowed = true;
    failing = null;
    plugin = _Plugin();
    AwesomeNotificationsPlatform.instance = plugin;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          if (call.method == failing) throw PlatformException(code: 'x');
          return call.method == 'isNotificationAllowed' ? allowed : true;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    AwesomeNotificationsPlatform.resetInstance();
    await db.close();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    root.deleteSync(recursive: true);
  });

  Future<void> fill({bool withRoutine = true}) async {
    final now = DateTime.now();
    final soon = now.add(const Duration(days: 9)).toIso8601String();
    if (withRoutine) {
      await db
          .into(db.routines)
          .insert(
            RoutinesCompanion.insert(
              id: 'rtn-x',
              moduleType: 'health',
              name: 'Metformin 850 mg',
              frequency: 'daily',
              metadataJson: const Value('{"reminderTime":"20:15"}'),
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            ownerRef: Value(FinanceOwner.tryCapture()!.ref),
            id: 'sub-1',
            title: 'Therapy',
            amount: 4711,
            nextChargeDate: Value(soon.substring(0, 10)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.physicalAssets)
        .insert(
          PhysicalAssetsCompanion.insert(
            id: 'asset-1',
            name: 'Hearing aid',
            warrantyUntil: Value(soon.substring(0, 10)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.onboardingStates)
        .insertOnConflictUpdate(
          OnboardingStatesCompanion.insert(completedAt: Value(now)),
        );
    // The person said yes to every sensitive category: a note may be planned.
    final prefs = await SharedPreferences.getInstance();
    for (final c in MemoryCategoryPreferences.categories) {
      await MemoryCategoryPreferences.write(prefs, c, true);
    }
    await HiveService.aiMemoryFactsBox()!.put(
      '${ScopeService.currentScope()}::${_fact.id}',
      _fact.toMap(),
    );
    expect(MemoryFactsService().all().single.id, _fact.id);
  }

  Future<void> language(Locale locale) async => HiveService.writeAppMeta({
    ...?HiveService.readAppMeta(),
    'uiLocaleTag': _tag(locale),
  });

  Future<void> frequency(MentorNoticeFrequency value) async =>
      (await SharedPreferences.getInstance()).setString(
        MentorNoticePreferences.key,
        value.name,
      );

  test('no planned reminder holds an entered name, a value or a health '
      'area, in all languages', () async {
    await fill();
    final service = AwesomeRoutineNotificationService(db);
    expect(AppLocale.supported, hasLength(14));
    for (final locale in AppLocale.supported) {
      final l10n = lookupAppLocalizations(locale);
      await language(locale);
      for (final (rhythm, persona) in [
        for (final r in MentorNoticeFrequency.values)
          for (final p in MentorPersona.values) (r, p),
      ]) {
        await frequency(rhythm);
        await MentorPersonaService.setPersona(persona);
        calls.clear();
        await service.rehydrateAll();
        final reason = '${_tag(locale)} ${rhythm.name} ${persona.name}';
        final notices = planned();
        final ids = {
          for (final n in notices) (n['content']! as Map)['id'] as int,
        };
        // One-offs 900001 to 900005 and the routine; weekly adds its own.
        expect(ids, containsAll([for (var i = 1; i < 6; i++) 900000 + i]));
        expect(
          ids.contains(900006),
          rhythm == MentorNoticeFrequency.weekly,
          reason: reason,
        );
        expect(
          ids,
          hasLength(rhythm == MentorNoticeFrequency.weekly ? 7 : 6),
          reason: reason,
        );
        final all = notices.map(shown).join('\n').toLowerCase();
        expect(
          all.contains(l10n.mentorNoticeBody.toLowerCase()),
          rhythm != MentorNoticeFrequency.off,
          reason: '$reason: the language and the note really arrive',
        );
        for (final word in _entered) {
          expect(all, isNot(contains(word.toLowerCase())), reason: reason);
        }
        for (final kind in _healthKinds) {
          final name = canonicalInsightLabel(l10n, kind)!;
          // In Hindi the word for meditation is also the one for attention.
          if (name == 'ध्यान' && persona == MentorPersona.stoic) continue;
          expect(_names(all, name, locale), isFalse, reason: '$reason: $name');
        }
        for (final notice in notices) {
          final content = notice['content']! as Map;
          expect(_fixed(l10n), contains(content['title']), reason: reason);
          expect(_fixed(l10n), contains(content['body']), reason: reason);
          for (final field in ['payload', 'summary', 'ticker', 'groupKey']) {
            expect(content[field], isNull, reason: '$reason: $field');
          }
          expect(
            [
              for (final b in (notice['actionButtons'] as List?) ?? const [])
                (b as Map)['label'],
            ],
            anyOf(isEmpty, [l10n.routineReminderActionDone]),
            reason: reason,
          );
        }
      }
    }
  });

  test('without a routine the note goes alone, with the same fixed text '
      'and the way to the screen', () async {
    await fill(withRoutine: false);
    final service = AwesomeRoutineNotificationService(db);
    for (final locale in AppLocale.supported) {
      final l10n = lookupAppLocalizations(locale);
      await language(locale);
      calls.clear();
      await service.rearmMentorNotice();
      final content = planned().single['content']! as Map;
      expect(content['id'], 900006);
      expect(content['title'], l10n.mentorNoticeTitle);
      expect(content['body'], l10n.mentorNoticeBody);
      expect(content['payload'], isNull);
      expect(content['body'], contains(l10n.lifeStringsInsights));
    }
  });

  group('plugin 1.0.0', () {
    test('plans left by the version before are replaced once', () async {
      SharedPreferences.setMockInitialValues({'reminder_texts_version': 1});
      await fill();
      final service = AwesomeRoutineNotificationService(db);
      await service.init(requestPermission: false);
      await service.rehydrateAll();
      expect(calls.map((c) => c.method), contains('cancelAllNotifications'));
      calls.clear();
      await service.init(requestPermission: false);
      expect(
        calls.map((c) => c.method),
        isNot(contains('cancelAllNotifications')),
      );
    });

    test('a plan carries its hour beside the content', () async {
      await fill();
      final service = AwesomeRoutineNotificationService(db);
      await service.init(requestPermission: false);
      await service.rehydrateAll();
      final plans = [
        for (final call in calls)
          if (call.method == 'createNewNotification')
            Map<Object?, Object?>.from(call.arguments as Map),
      ];
      expect(plans, isNotEmpty);
      for (final plan in plans) {
        expect(plan['schedule'], isNotNull);
      }
      final routine =
          plans.lastWhere(
                (p) => (p['content'] as Map)['channelKey'] == 'lifeos_routines',
              )['schedule']
              as Map;
      expect(routine['hour'], 20);
      expect(routine['minute'], 15);
      expect(routine['repeats'], isTrue);
    });

    test('after an earlier refusal the settings open, as before', () async {
      allowed = false;
      await AwesomeRoutineNotificationService(db).init();
      final ask = calls.singleWhere((c) => c.method == 'requestNotifications');
      expect((ask.arguments as Map)['openSettingsWhenDenied'], isTrue);
    });

    test('after an update the plugin only learns where "Done" goes', () async {
      await AwesomeRoutineNotificationService.listenAfterUpdate();
      expect(plugin.listeners['action'], same(onReminderAction));
      expect(calls.map((c) => c.method), ['setEventHandles']);
    });
  });

  group('planned reminders carry the current texts', () {
    List<String> steps() => [
      for (final call in calls)
        if (const {
          'cancelAllNotifications',
          'setEventHandles',
          'createNewNotification',
        }.contains(call.method))
          call.method,
    ];

    test('the first start cancels everything, then plans again; later starts '
        'leave the plan alone', () async {
      await fill();
      final service = AwesomeRoutineNotificationService(db);
      await service.init(requestPermission: false);
      await service.rehydrateAll();
      expect(steps().take(3), [
        'cancelAllNotifications',
        'setEventHandles',
        'createNewNotification',
      ]);
      calls.clear();
      await service.init(requestPermission: false);
      expect(steps(), ['setEventHandles']);
    });

    test('also without permission', () async {
      allowed = false;
      final service = AwesomeRoutineNotificationService(db);
      await service.init(requestPermission: false);
      await service.rehydrateAll();
      expect(steps(), ['cancelAllNotifications', 'setEventHandles']);
    });

    test('a failed step is tried again at the next start and does not stop '
        'the reminders', () async {
      final service = AwesomeRoutineNotificationService(db);
      failing = 'cancelAllNotifications';
      expect(await service.init(requestPermission: false), isTrue);
      expect(await service.init(requestPermission: false), isTrue);
      expect(steps(), ['cancelAllNotifications', 'cancelAllNotifications']);
      // Only the handler fails: nothing is cancelled a second time.
      failing = 'setEventHandles';
      calls.clear();
      expect(await service.init(requestPermission: false), isTrue);
      expect(await service.init(requestPermission: false), isTrue);
      expect(steps(), [
        'cancelAllNotifications',
        'setEventHandles',
        'setEventHandles',
      ]);
    });

    test('a start that opens the database only after a retry plans them '
        'too', () async {
      await fill();
      final paths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _Documents(root.path);
      addTearDown(() => PathProviderPlatform.instance = paths);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeWidgetServiceProvider.overrideWithValue(_NoWidget()),
        ],
      );
      addTearDown(container.dispose);
      final start = runAfterDatabaseOpens(container);
      final broken = File(
        '${root.path}/broken.sqlite',
      )..writeAsStringSync('not a database, long enough to be read as one' * 9);
      final closed = AppDatabase.forTesting(NativeDatabase(broken));
      expect(
        await DatabaseBootManager.bootstrap(closed),
        isNot(DbBootStatus.success),
      );
      await closed.close();
      await pumpEventQueue();
      expect(steps(), ['cancelAllNotifications', 'setEventHandles']);
      expect(await DatabaseBootManager.bootstrap(db), DbBootStatus.success);
      await start;
      expect(steps(), contains('createNewNotification'));
    });

    test('the plugin gets a handler for taps and none for the lists of '
        'created, shown and dismissed notices', () async {
      await AwesomeRoutineNotificationService(
        db,
      ).init(requestPermission: false);
      expect(plugin.listeners['action'], same(onReminderAction));
      for (final kind in ['created', 'displayed', 'dismissed']) {
        expect(plugin.listeners[kind], isNull, reason: kind);
      }
    });
  });
}
