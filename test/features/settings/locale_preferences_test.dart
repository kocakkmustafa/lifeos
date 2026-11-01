// Integration candidate: copy into test/core/localization only after the
// prepared locale modules and all seventeen gen-l10n locale outputs are installed.
// No Dart/Flutter execution was performed while authoring this file.
// Injected persist failures test controller/UI behavior, not a real Hive
// backend's RAM-before-durable or cross-writer failure atomicity. File tests
// below separately exercise actual Hive close/reopen and unavailable storage.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/localization/stored_locale.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/language_controls.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _localeProbe = ValueKey('resolved-locale-probe');

class _LocaleHarness extends ConsumerWidget {
  const _LocaleHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(localePreferencesProvider);
    return MaterialApp(
      locale: preferences.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: AppLocale.resolve,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const LanguageControls(),
              Builder(
                builder: (context) => Text(
                  Localizations.localeOf(context).toLanguageTag(),
                  key: _localeProbe,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _mount(WidgetTester tester, LocaleController controller) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localePreferencesProvider.overrideWith((ref) => controller)],
      child: const _LocaleHarness(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label) async {
  final field = find.byType(DropdownButtonFormField<String>);
  final dropdown = tester.widget<DropdownButton<String>>(
    find.descendant(of: field, matching: find.byType(DropdownButton<String>)),
  );
  final items = dropdown.items!;
  final matching = items.where((item) {
    final child = item.child;
    return child is Text && child.data == label;
  }).toList();
  expect(
    matching,
    hasLength(1),
    reason: 'Choose an actual labelled menu item.',
  );
  final targetValue = matching.single.value;
  final targetIndex = items.indexWhere((item) => item.value == targetValue);
  final selectedIndex = items.indexWhere(
    (item) => item.value == dropdown.value,
  );
  expect(targetValue, isNotNull);
  expect(targetIndex, greaterThanOrEqualTo(0));
  expect(selectedIndex, greaterThanOrEqualTo(0));

  expect(field.hitTestable(), findsOneWidget);
  await tester.tap(field.hitTestable());
  await tester.pumpAndSettle();
  // The popup is a lazy ListView. A label below/above its cache need not exist
  // yet, and the closed button's label must not be mistaken for a popup item.
  final menu = find.byType(ListView);
  expect(menu, findsOneWidget);
  final scrollable = find.descendant(
    of: menu,
    matching: find.byType(Scrollable),
  );
  expect(scrollable, findsOneWidget);
  final menuItem = find.descendant(
    of: menu,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DropdownMenuItem<String> && widget.value == targetValue,
    ),
  );
  // Tap the real action wrapper, not the item's inner label/alignment box.
  final target = find.ancestor(
    of: menuItem,
    matching: find.descendant(of: menu, matching: find.byType(InkWell)),
  );
  await tester.scrollUntilVisible(
    target.hitTestable(),
    targetIndex < selectedIndex ? -160 : 160,
    scrollable: scrollable,
    maxScrolls: 12,
  );
  // scrollUntilVisible ends with ensureVisible; render the resulting scroll
  // position before asking the real popup item to receive a pointer event.
  await tester.pumpAndSettle();
  expect(menuItem, findsOneWidget);
  expect(target, findsOneWidget);
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

DropdownButtonFormField<String> _field(WidgetTester tester) =>
    tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );

String? _selected(WidgetTester tester) => tester
    .state<FormFieldState<String>>(find.byType(DropdownButtonFormField<String>))
    .value;

Locale _resolved(WidgetTester tester) =>
    Localizations.localeOf(tester.element(find.byKey(_localeProbe)));

AppLocalizations _strings(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byKey(_localeProbe)))!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocaleController boot and durable-selection contract', () {
    test(
      'construction and pre-hydration selection never read or write storage',
      () async {
        var reads = 0;
        var writes = 0;
        final controller = LocaleController(
          read: () {
            reads++;
            return const LocalePreferences(locale: Locale('fr'));
          },
          persist: (_) async {
            writes++;
          },
        );
        addTearDown(controller.dispose);
        expect(controller.state.isLoaded, isFalse);
        expect(reads, 0);
        expect(await controller.select('fr'), isFalse);
        expect(reads, 0);
        expect(writes, 0);
        expect(controller.hydrateFromStorage(), isTrue);
        expect(controller.state.locale, const Locale('fr'));
        expect(controller.hydrateFromStorage(), isTrue);
        expect(reads, 1, reason: 'Boot hydration is idempotent after success.');
        expect(writes, 0);
      },
    );

    test('an early failing read stays unloaded and can hydrate after boot', () {
      var ready = false;
      var reads = 0;
      final controller = LocaleController(
        read: () {
          reads++;
          if (!ready) throw StateError('Synthetic storage not ready');
          return const LocalePreferences(locale: Locale('ja'));
        },
      );
      addTearDown(controller.dispose);
      expect(controller.hydrateFromStorage(), isFalse);
      expect(controller.state.isLoaded, isFalse);
      expect(controller.state.locale, isNull);
      ready = true;
      expect(controller.hydrateFromStorage(), isTrue);
      expect(controller.state.locale, const Locale('ja'));
      expect(reads, 2);
    });

    test(
      'an unloaded read result is not prematurely accepted as hydration',
      () {
        var ready = false;
        final controller = LocaleController(
          read: () => ready
              ? const LocalePreferences(locale: Locale('de'))
              : const LocalePreferences(isLoaded: false),
        );
        addTearDown(controller.dispose);
        expect(controller.hydrateFromStorage(), isFalse);
        expect(controller.state.isLoaded, isFalse);
        ready = true;
        expect(controller.hydrateFromStorage(), isTrue);
        expect(controller.state.locale, const Locale('de'));
      },
    );

    test('an injected loaded initial state does not read a second source', () {
      var reads = 0;
      final controller = LocaleController(
        initial: const LocalePreferences(locale: Locale('en')),
        read: () {
          reads++;
          throw StateError('A loaded controller must not reread.');
        },
      );
      addTearDown(controller.dispose);
      expect(controller.hydrateFromStorage(), isTrue);
      expect(controller.state.locale, const Locale('en'));
      expect(reads, 0);
    });

    test(
      'unsupported selections do not persist or replace a valid selection',
      () async {
        var writes = 0;
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('fr')),
          persist: (_) async {
            writes++;
          },
        );
        addTearDown(controller.dispose);
        for (final tag in ['system', 'zh', 'pt-PT', 'es', '']) {
          expect(await controller.select(tag), isFalse, reason: tag);
        }
        expect(writes, 0);
        expect(controller.state.locale, const Locale('fr'));
      },
    );

    test(
      'selection becomes visible only after the durable save completes',
      () async {
        final saved = Completer<void>();
        final attempts = <LocalePreferences>[];
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (value) {
            attempts.add(value);
            return saved.future;
          },
        );
        addTearDown(controller.dispose);
        final selecting = controller.select('PT_br');
        expect(attempts.single.locale, const Locale('pt', 'BR'));
        expect(controller.state.locale, const Locale('en'));
        saved.complete();
        expect(await selecting, isTrue);
        expect(controller.state.locale, const Locale('pt', 'BR'));
      },
    );

    test(
      'a conflicting save is rejected and cannot overtake the first save',
      () async {
        final firstSave = Completer<void>();
        final attempts = <Locale?>[];
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (value) {
            attempts.add(value.locale);
            return attempts.length == 1
                ? firstSave.future
                : Future<void>.value();
          },
        );
        addTearDown(controller.dispose);
        final first = controller.select('fr');
        expect(await controller.select('ar'), isFalse);
        expect(attempts, const [Locale('fr')]);
        expect(controller.state.locale, const Locale('en'));
        firstSave.complete();
        expect(await first, isTrue);
        expect(controller.state.locale, const Locale('fr'));
        expect(await controller.select('ar'), isTrue);
        expect(attempts, const [Locale('fr'), Locale('ar')]);
        expect(controller.state.locale, const Locale('ar'));
      },
    );

    test(
      'a rejected durable save preserves the old value and releases the retry lock',
      () async {
        var calls = 0;
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (_) async {
            if (++calls == 1) throw StateError('Synthetic persist rejection');
          },
        );
        addTearDown(controller.dispose);
        expect(await controller.select('fr'), isFalse);
        expect(controller.state.locale, const Locale('en'));
        expect(controller.state.isLoaded, isTrue);
        expect(await controller.select('fr'), isTrue);
        expect(controller.state.locale, const Locale('fr'));
        expect(calls, 2);
      },
    );

    test(
      'system selection persists a null override after the save succeeds',
      () async {
        final saved = Completer<void>();
        final attempts = <LocalePreferences>[];
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('ar')),
          persist: (value) {
            attempts.add(value);
            return saved.future;
          },
        );
        addTearDown(controller.dispose);
        final selecting = controller.select(null);
        expect(attempts.single.locale, isNull);
        expect(controller.state.locale, const Locale('ar'));
        saved.complete();
        expect(await selecting, isTrue);
        expect(controller.state.locale, isNull);
      },
    );

    test(
      'disposing during an in-flight save does not publish a late state',
      () async {
        final saved = Completer<void>();
        final states = <LocalePreferences>[];
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (_) => saved.future,
        );
        controller.addListener(states.add, fireImmediately: false);
        final selecting = controller.select('fr');
        controller.dispose();
        saved.complete();
        // A completed persistence operation can still return true. No assertion
        // claims disposal rolls back an already completed storage write.
        expect(await selecting, isTrue);
        expect(states, isEmpty);
        expect(controller.hydrateFromStorage(), isFalse);
        expect(await controller.select('de'), isFalse);
      },
    );
  });

  group('real temporary Hive metadata files', () {
    late Directory directory;
    late String? previousUser;
    final cipher = HiveAesCipher(List<int>.generate(32, (index) => index));

    Future<void> open() =>
        HiveService.initForTesting(directory.path, cipher: cipher);
    Future<void> close() async {
      await Hive.close();
      HiveService.debugResetInitializedForTesting();
    }

    setUp(() async {
      directory = await Directory.systemTemp.createTemp(
        'lifeos_locale_preferences_',
      );
      previousUser = ScopeService.currentUserId();
      ScopeService.setCurrentUserId(null);
      await close();
    });

    tearDown(() async {
      await close();
      ScopeService.setCurrentUserId(previousUser);
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    test(
      'default hydration fails before Hive boot then reads the stored locale after boot',
      () async {
        final controller = LocaleController();
        addTearDown(controller.dispose);
        expect(HiveService.isInitialized, isFalse);
        expect(controller.hydrateFromStorage(), isFalse);
        expect(
          controller.state.isLoaded,
          isFalse,
          reason:
              'An unopened store is not a successfully loaded system preference.',
        );
        expect(await controller.select('de'), isFalse);
        expect(HiveService.isInitialized, isFalse);
        await open();
        await HiveService.writeAppMeta({
          'uiLocaleTag': 'ES_419',
          'schemaVersion': 9,
        });
        expect(controller.hydrateFromStorage(), isTrue);
        expect(controller.state.locale, const Locale('es', '419'));
        expect(HiveService.readAppMeta()!['schemaVersion'], 9);
      },
    );

    test(
      'saved locale survives file reopen and preserves the latest unrelated metadata',
      () async {
        await open();
        const seed = <String, dynamic>{
          'uiLocaleTag': 'en',
          'schemaVersion': 9,
          'deviceId': 'synthetic-device',
          'scopes': {
            'guest': {'lastSyncAtEpochMs': 123, 'syncEnabled': false},
          },
        };
        await HiveService.writeAppMeta(seed);
        final controller = LocaleController();
        addTearDown(controller.dispose);
        expect(controller.hydrateFromStorage(), isTrue);
        // Another metadata writer finishes after hydration and before select.
        // This checks a fresh merge, not simultaneous cross-writer atomicity.
        await HiveService.writeAppMeta({...seed, 'reduceMotion': true});
        expect(await controller.select('PT_br'), isTrue);
        final expected = {
          ...seed,
          'reduceMotion': true,
          'uiLocaleTag': 'pt-BR',
        };
        expect(HiveService.readAppMeta(), expected);
        expect(File('${directory.path}/app_meta.hive').existsSync(), isTrue);
        await close();
        await open();
        final reopened = LocaleController();
        addTearDown(reopened.dispose);
        expect(reopened.hydrateFromStorage(), isTrue);
        expect(reopened.state.locale, const Locale('pt', 'BR'));
        expect(HiveService.readAppMeta(), expected);
        expect(
          storedOrDeviceLocale(const [Locale('ja', 'JP')]),
          const Locale('pt', 'BR'),
        );
      },
    );

    test(
      'system override removal survives reopen and follows the device variant',
      () async {
        await open();
        await HiveService.writeAppMeta({
          'uiLocaleTag': 'fr',
          'onboardingCompleted': true,
        });
        final controller = LocaleController();
        addTearDown(controller.dispose);
        expect(controller.hydrateFromStorage(), isTrue);
        expect(await controller.select(null), isTrue);
        await close();
        await open();
        final reopened = LocaleController();
        addTearDown(reopened.dispose);
        expect(reopened.hydrateFromStorage(), isTrue);
        expect(reopened.state.locale, isNull);
        expect(HiveService.readAppMeta(), {
          'uiLocaleTag': null,
          'onboardingCompleted': true,
        });
        expect(
          storedOrDeviceLocale(const [Locale('es', 'ES')]),
          const Locale('es', '419'),
        );
        expect(
          storedOrDeviceLocale(const [Locale('pt', 'PT')]),
          const Locale('pt', 'BR'),
        );
        expect(
          storedOrDeviceLocale(const [Locale('zh', 'TW')]),
          const Locale('en'),
        );
      },
    );

    test(
      'unsupported stored tags follow device without rewriting unrelated metadata',
      () async {
        await open();
        const meta = {
          'uiLocaleTag': 'zh',
          'schemaVersion': 9,
          'reduceMotion': true,
        };
        await HiveService.writeAppMeta(meta);
        final controller = LocaleController();
        addTearDown(controller.dispose);
        expect(controller.hydrateFromStorage(), isTrue);
        expect(controller.state.locale, isNull);
        expect(
          storedOrDeviceLocale(const [Locale('fr', 'CA')]),
          const Locale('fr'),
        );
        expect(HiveService.readAppMeta(), meta);
      },
    );

    test(
      'closed storage rejects a save, retains UI state and can retry after reopen',
      () async {
        await open();
        await HiveService.writeAppMeta({
          'uiLocaleTag': 'en',
          'schemaVersion': 9,
        });
        final controller = LocaleController();
        addTearDown(controller.dispose);
        expect(controller.hydrateFromStorage(), isTrue);
        await close();
        // Real closed-box rejection, not an injected persist function. This
        // does not simulate a mid-write fsync error or shared app_meta race.
        expect(await controller.select('fr'), isFalse);
        expect(controller.state.locale, const Locale('en'));
        await open();
        expect(HiveService.readAppMeta()!['uiLocaleTag'], 'en');
        expect(await controller.select('fr'), isTrue);
        await close();
        await open();
        expect(HiveService.readAppMeta(), {
          'uiLocaleTag': 'fr',
          'schemaVersion': 9,
        });
      },
    );

    test(
      'context-free reads before boot do not initialize or pin a system override',
      () {
        expect(HiveService.isInitialized, isFalse);
        expect(
          storedOrDeviceLocale(const [Locale('pt', 'PT')]),
          const Locale('pt', 'BR'),
        );
        expect(
          storedOrDeviceLocale(const [Locale('es', 'ES')]),
          const Locale('es', '419'),
        );
        expect(storedOrDeviceLocale(const [Locale('ru')]), const Locale('en'));
        expect(HiveService.isInitialized, isFalse);
        expect(HiveService.readAppMeta(), isNull);
      },
    );
  });

  group('LanguageControls with generated localization delegates', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue =
          const [Locale('en')];
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher
          .clearLocalesTestValue();
    });

    for (final locale in AppLocale.supported) {
      final tag = locale.toLanguageTag();
      testWidgets(
        'choosing $tag uses its generated locale and correct text direction',
        (tester) async {
          final writes = <Locale?>[];
          final controller = LocaleController(
            initial: const LocalePreferences(),
            persist: (value) async {
              writes.add(value.locale);
            },
          );
          await _mount(tester, controller);
          expect(
            AppLocalizations.supportedLocales,
            contains(locale),
            reason:
                'Run only after all seventeen gen-l10n locale outputs are installed.',
          );
          final dropdown = tester.widget<DropdownButton<String>>(
            find.descendant(
              of: find.byType(DropdownButtonFormField<String>),
              matching: find.byType(DropdownButton<String>),
            ),
          );
          final items = dropdown.items!;
          expect(items.map((item) => item.value), [
            'system',
            ...AppLocale.names.keys,
          ]);
          await _choose(tester, AppLocale.names[tag]!);
          expect(writes, [locale]);
          expect(controller.state.locale, locale);
          expect(_selected(tester), tag);
          expect(_resolved(tester), locale);
          expect(_strings(tester).localeName.replaceAll('_', '-'), tag);
          expect(
            _field(tester).decoration.labelText,
            _strings(tester).settingsProfileFieldLanguage,
          );
          expect(
            Directionality.of(tester.element(find.byKey(_localeProbe))),
            tag == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'failed save restores the old dropdown value and Snackbar then retry changes language',
      (tester) async {
        final firstSave = Completer<void>();
        var attempts = 0;
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (_) {
            attempts++;
            return attempts == 1 ? firstSave.future : Future<void>.value();
          },
        );
        await _mount(tester, controller);
        final oldLabel = _strings(tester).settingsProfileFieldLanguage;
        final saveFailure = _strings(tester).v6AppearanceSaveFailed;
        await _choose(tester, 'Français');
        expect(attempts, 1);
        expect(controller.state.locale, const Locale('en'));
        expect(_resolved(tester), const Locale('en'));
        expect(
          _field(tester).onChanged,
          isNull,
          reason: 'A pending write disables further UI saves.',
        );
        firstSave.completeError(StateError('Synthetic durable save rejection'));
        await tester.pumpAndSettle();
        // Read FormFieldState.value: checking only initialValue would miss a
        // stale FormField selection after an unsuccessful save.
        expect(_selected(tester), 'en');
        expect(_field(tester).onChanged, isNotNull);
        expect(controller.state.locale, const Locale('en'));
        expect(find.widgetWithText(SnackBar, saveFailure), findsOneWidget);
        await _choose(tester, 'Français');
        expect(attempts, 2);
        expect(_selected(tester), 'fr');
        expect(controller.state.locale, const Locale('fr'));
        expect(_resolved(tester), const Locale('fr'));
        expect(_strings(tester).settingsProfileFieldLanguage, isNot(oldLabel));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'system choice clears the override and follows the device locale',
      (tester) async {
        tester.platformDispatcher.localesTestValue = const [Locale('pt', 'PT')];
        final writes = <Locale?>[];
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('fr')),
          persist: (value) async {
            writes.add(value.locale);
          },
        );
        await _mount(tester, controller);
        expect(_resolved(tester), const Locale('fr'));
        final systemLabel = _strings(tester).nightThemeSystem;
        await _choose(tester, systemLabel);
        expect(writes, [null]);
        expect(controller.state.locale, isNull);
        expect(_selected(tester), 'system');
        expect(_resolved(tester), const Locale('pt', 'BR'));
        tester.platformDispatcher.localesTestValue = const [Locale('es', 'ES')];
        await tester.pumpAndSettle();
        expect(_resolved(tester), const Locale('es', '419'));
        expect(writes, [
          null,
        ], reason: 'Device changes must not persist an explicit override.');
      },
    );

    testWidgets(
      'control stays disabled before explicit boot hydration and never reads during build',
      (tester) async {
        var reads = 0;
        final controller = LocaleController(
          read: () {
            reads++;
            return const LocalePreferences(locale: Locale('ja'));
          },
        );
        await _mount(tester, controller);
        expect(reads, 0);
        expect(controller.state.isLoaded, isFalse);
        expect(_field(tester).onChanged, isNull);
        expect(controller.hydrateFromStorage(), isTrue);
        await tester.pumpAndSettle();
        expect(reads, 1);
        expect(_selected(tester), 'ja');
        expect(_field(tester).onChanged, isNotNull);
        expect(_resolved(tester), const Locale('ja'));
      },
    );

    testWidgets(
      'unmount during a failed save does not show a late Snackbar or call setState',
      (tester) async {
        final save = Completer<void>();
        final controller = LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (_) => save.future,
        );
        await _mount(tester, controller);
        await _choose(tester, 'Français');
        await tester.pumpWidget(const SizedBox.shrink());
        save.completeError(
          StateError('Synthetic save failure after route disposal'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
