// L2-094 — the journal screen from the photo sign to the found record: the
// person picks a photo, corrects a line, sends the text, sees on the card
// that it is kept with the entry, approves, and the app's index finds it.
// Words that no photo gave are not kept. What stands in the field belongs to
// the account that wrote it: an account change while the screen is open
// takes it away, closes the card and saves nothing.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('lifeos.image.text');
const _note = Key('aiConfirm.photoText');

class _Photos implements PhotoCaptureService {
  _Photos(this.path);
  final String path;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> pickFromGallery() async => path;
  @override
  Future<String?> takePhoto() async => path;
}

class _Paths extends PathProviderPlatform {
  _Paths(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

/// The model's answer: one expense of 350 today. [hold] keeps it waiting.
class _Parse extends AiParseService {
  _Parse();
  Completer<void>? hold;
  final asked = <String>[];
  @override
  bool requiresSharing = false;
  @override
  Future<AiParseResult> parse(AiInput input) async {
    asked.add(input.rawText);
    await hold?.future;
    final d = DateTime.now();
    return AiParseResult(
      confidence: .9,
      actions: [
        AiAction(
          type: 'finance_tx',
          date:
              '${d.year}-${'${d.month}'.padLeft(2, '0')}-'
              '${'${d.day}'.padLeft(2, '0')}',
          data: const {'amount': 350, 'tx_type': 'expense'},
        ),
      ],
    );
  }
}

/// Asks to send the exact text, as the gateway does; nothing is sent.
class _Gateway implements AiGatewayClient {
  @override
  Future<AiTextGrant> prepare(
    AiTextTask task,
    String text, {
    required Future<bool> Function(AiTextDisclosure) approve,
    List<AiChatExchange> conversation = const [],
    bool temporary = false,
  }) async {
    final yes = await approve(AiTextDisclosure(task, text, 'p', 'm', 20));
    throw AiGatewayException(yes ? 'unavailable' : 'consent_required');
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Saves the entry and cannot keep the text.
class _TextLost implements AiEntryApplyService {
  int saved = 0;
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    saved++;
    onPhotoTextNotKept?.call();
    return 1;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

void main() {
  late Directory dir;
  late File photo;
  late PathProviderPlatform previous;
  late AppDatabase db;
  late ProviderContainer container;
  late _Parse parse;
  late AppLocalizations labels;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('l2_094_screen_');
    photo = File('${dir.path}/image_picker_1.png')..writeAsBytesSync([1, 2]);
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir);
    BackupLifecycle.debugResetForTesting();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    ScopeService.setCurrentUserId('user-a');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (_) async => ['Isikgol concert', 'spent 35O USD today'],
        );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    bindOldRecordSearch();
    parse = _Parse();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    PathProviderPlatform.instance = previous;
    container.dispose();
    unbindOldRecordSearch();
    await Hive.close();
    await db.close();
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    dir.deleteSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool searchOn = true,
    AiEntryApplyService? apply,
  }) async {
    // The box of begun erasures, open since the start of the app: while it
    // cannot be read, the search shows no saved entry.
    await tester.runAsync(
      () => Hive.openBox<dynamic>('secure_settings', bytes: Uint8List(0)),
    );
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        photoCaptureServiceProvider.overrideWithValue(_Photos(photo.path)),
        imageTextReaderProvider.overrideWithValue(
          imageTextReaderFor(on: true, platform: TargetPlatform.iOS),
        ),
        // The switch of the record search, as a release would turn it on.
        if (searchOn) photoTextKeptProvider.overrideWithValue(true),
        aiParseServiceProvider.overrideWithValue(parse),
        aiGatewayClientProvider.overrideWithValue(_Gateway()),
        if (apply != null) aiEntryApplyServiceProvider.overrideWithValue(apply),
        premiumServiceProvider.overrideWithValue(const _Premium()),
        aiAvailableProvider.overrideWith((ref) async => true),
        currencyCodeProvider.overrideWith((ref) async => 'USD'),
        currencySymbolProvider.overrideWith((ref) async => r'$'),
      ],
    );
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AiJournalEntryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    labels = AppLocalizations.of(
      tester.element(find.byType(AiJournalEntryScreen)),
    )!;
  }

  String field(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  /// The photo sign, a photo, the wrong figure corrected, "use this text".
  Future<void> usePhoto(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('aiJournal.readPhoto')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('imageText.gallery')));
      for (
        var i = 0;
        i < 50 && find.byKey(const Key('imageText.use')).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.enterText(
      find.byKey(const Key('imageText.line.1')),
      'spent 350 USD today',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('imageText.use')));
    await tester.tap(find.byKey(const Key('imageText.use')));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text(labels.aiJournalSubmitButton));
    await tester.pumpAndSettle();
  }

  Future<void> approve(WidgetTester tester) async {
    await tester.tap(find.text(labels.aiConfirmApplyActions(1)));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    // The screen closes by itself two seconds after the saving.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Future<List<String>> notes(WidgetTester tester) async =>
      (await tester.runAsync(
        () async => [
          for (final t in await db.select(db.financeTransactions).get()) t.note,
        ],
      ))!;

  testWidgets('photo, correction, card, saved, found by its words', (
    tester,
  ) async {
    await pump(tester);
    await usePhoto(tester);
    const text = 'Isikgol concert\nspent 350 USD today';
    expect(field(tester), text);
    await submit(tester);
    expect(parse.asked, [text]);
    expect(
      tester.widget<Text>(find.byKey(_note)).data,
      '${labels.categoriesFieldNote}: $text',
    );
    await approve(tester);
    expect(await notes(tester), [text], reason: 'the corrected text');
    final hits = await tester.runAsync(() async {
      await container.read(memoryCategoryPreferencesProvider.future);
      return container
          .read(searchIndexProvider)
          .search(
            const SearchQuery(text: 'isikgol'),
            owner: 'acct:user-a',
            enabledMask: SearchSensitive.all,
          );
    });
    expect(hits, hasLength(1));
    expect(hits!.single, startsWith('money:'));
  });

  testWidgets('typed in front of the photo text, letter by letter, with '
      'its own first letter: not kept', (tester) async {
    await pump(tester);
    await usePhoto(tester);
    final photoText = field(tester);
    const own = 'Idle day ';
    await tester.showKeyboard(find.byType(TextField));
    for (var i = 0; i <= own.length; i++) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: '${own.substring(0, i)}$photoText',
          selection: TextSelection.collapsed(offset: i),
        ),
      );
      await tester.pump();
    }
    expect(field(tester), '$own$photoText');
    await submit(tester);
    await approve(tester);
    expect(await notes(tester), [photoText]);
  });

  testWidgets('a page opened right after the saving is not closed by the '
      'screen', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'spent 350 USD today');
    await submit(tester);
    await tester.tap(find.text(labels.aiConfirmApplyActions(1)));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(field(tester), isEmpty, reason: 'saved');
    unawaited(
      Navigator.of(tester.element(find.byType(TextField))).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('another page')),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('another page'), findsOneWidget);
  });

  testWidgets('cancelled on the card: nothing is kept', (tester) async {
    await pump(tester);
    await usePhoto(tester);
    await submit(tester);
    await tester.tap(find.text(labels.aiConfirmCancel));
    await tester.pumpAndSettle();
    expect(await notes(tester), isEmpty);
    expect(field(tester), isNotEmpty, reason: 'the words stay to be changed');
  });

  testWidgets('typed words, also after a photo text was taken out, are not '
      'kept', (tester) async {
    await pump(tester);
    await usePhoto(tester);
    // Typed over in one go: the field was never empty.
    await tester.enterText(find.byType(TextField), 'lunch was 350 USD, mine');
    await submit(tester);
    expect(find.byKey(_note), findsNothing);
    await approve(tester);
    expect(await notes(tester), ['']);
  });

  testWidgets('typed words beside the photo text are sent, not kept', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'a private thought');
    await usePhoto(tester);
    await submit(tester);
    expect(parse.asked.single, startsWith('a private thought'));
    await approve(tester);
    expect(await notes(tester), ['Isikgol concert\nspent 350 USD today']);
  });

  testWidgets('saved, but the text could not be kept: it stays in the field '
      'and the same words are not saved twice', (tester) async {
    final apply = _TextLost();
    await pump(tester, apply: apply);
    await usePhoto(tester);
    await submit(tester);
    await approve(tester);
    expect(field(tester), isNotEmpty);
    await submit(tester);
    expect(parse.asked, hasLength(1));
    expect(apply.saved, 1);
    // A space at the end makes no new telling.
    await tester.enterText(find.byType(TextField), '${field(tester)} ');
    await tester.pump();
    await submit(tester);
    expect(parse.asked, hasLength(1));
    expect(apply.saved, 1);
    // Changed words are a new telling.
    await tester.enterText(find.byType(TextField), 'spent 20 USD');
    await tester.pump();
    await submit(tester);
    expect(parse.asked, hasLength(2));
  });

  testWidgets('while the record search is off nothing of a photo is kept', (
    tester,
  ) async {
    await pump(tester, searchOn: false);
    await usePhoto(tester);
    await submit(tester);
    expect(find.byKey(_note), findsNothing);
    await approve(tester);
    expect(await notes(tester), ['']);
  });

  testWidgets('the account changes while typed words stand in the field: '
      'they are gone', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'a private thought');
    ScopeService.setCurrentUserId('user-a');
    await tester.pump(const Duration(seconds: 1));
    expect(field(tester), 'a private thought', reason: 'the same account');
    ScopeService.setCurrentUserId('user-b');
    await tester.pump();
    expect(field(tester), isEmpty);
    // Nor does the undo of the keyboard bring them back.
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(field(tester), isEmpty);
    // The next account's own words are its own.
    await tester.enterText(find.byType(TextField), 'mine');
    await tester.pump();
    expect(field(tester), 'mine');
  });

  testWidgets('words taken out before the account changes do not come back '
      'by the undo of the keyboard', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'a private thought');
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(seconds: 1));
    ScopeService.setCurrentUserId('user-b');
    await tester.pump();
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(field(tester), isEmpty);
  });

  testWidgets('the account changes under a page opened over the screen: the '
      'page stays, the words are gone', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'a private thought');
    final nav = Navigator.of(tester.element(find.byType(TextField)));
    unawaited(
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('another page')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ScopeService.setCurrentUserId('user-b');
    await tester.pumpAndSettle();
    expect(find.text('another page'), findsOneWidget);
    nav.pop();
    await tester.pumpAndSettle();
    expect(field(tester), isEmpty);
  });

  testWidgets('the account changes over the open card: the card closes and '
      'nothing is saved', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'spent 350 USD today');
    await submit(tester);
    expect(find.text(labels.aiConfirmApplyActions(1)), findsOneWidget);
    ScopeService.setCurrentUserId('user-b');
    await tester.pumpAndSettle();
    expect(find.text(labels.aiConfirmApplyActions(1)), findsNothing);
    expect(find.byType(AiJournalEntryScreen), findsOneWidget);
    expect(field(tester), isEmpty);
    expect(await notes(tester), isEmpty);
  });

  testWidgets('the account changes over the question before sending: it '
      'closes with the words it shows', (tester) async {
    await pump(tester);
    parse.requiresSharing = true;
    await tester.enterText(find.byType(TextField), 'a private thought');
    await submit(tester);
    expect(find.text(labels.aiShareSend), findsOneWidget);
    ScopeService.setCurrentUserId('user-b');
    await tester.pumpAndSettle();
    expect(find.text(labels.aiShareSend), findsNothing);
    expect(find.text('a private thought'), findsNothing);
    expect(find.byType(AiJournalEntryScreen), findsOneWidget);
    expect(parse.asked, isEmpty);
  });

  testWidgets('the account changes while the answer is awaited: no card for '
      'the next one, and the screen can be used', (tester) async {
    await pump(tester);
    parse.hold = Completer<void>();
    await tester.enterText(find.byType(TextField), 'spent 350 USD today');
    await tester.tap(find.text(labels.aiJournalSubmitButton));
    await tester.pump();
    ScopeService.setCurrentUserId('user-b');
    await tester.pump();
    parse.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text(labels.aiConfirmApplyActions(1)), findsNothing);
    expect(await notes(tester), isEmpty);
    expect(find.text(labels.aiJournalSubmitButton), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
  });
}
