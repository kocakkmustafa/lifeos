// L2-057 — the temporary chat: nothing of it is ever written (no raw draft,
// no kept field text, no pending note, no photo in the held folder, no
// shared draft copy, no day question after it), so leaving it or a cut of
// the app leaves nothing; a record the person saves stays; an AI request
// goes out marked temporary and the dialog says what the server keeps.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/chat_raw_drafts.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Parse implements AiParseService {
  _Parse({this.sharing = false});
  final bool sharing;
  final texts = <String>[];
  final grants = <AiTextGrant>[];
  @override
  bool get requiresSharing => sharing;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) async {
    grants.add(grant);
    return parse(input);
  }

  @override
  Future<AiParseResult> parse(AiInput input) async {
    texts.add(input.rawText);
    final c = input.createdAt;
    final day =
        '${c.year}-${'${c.month}'.padLeft(2, '0')}-${'${c.day}'.padLeft(2, '0')}';
    return AiParseResult(
      confidence: .9,
      actions: [
        AiAction(
          type: 'health_log',
          date: day,
          data: {'type': 'health_log', 'water_ml': 500},
        ),
      ],
    );
  }
}

class _Apply implements AiEntryApplyService {
  int applied = 0;
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    applied++;
    return 1;
  }
}

/// Keeps what the chat hands over to be written; every candidate written.
class _Commit extends Fake implements CaptureCommitService {
  final seen = <CaptureCandidate>[];
  @override
  Future<CaptureCommitResult> commit(
    List<CaptureCandidate> candidates, {
    required DateTime day,
    required String ownerRef,
    String? currencyCode,
    Set<int> allowTwinAt = const {},
    bool replaceMood = false,
    List<String?>? draftIds,
  }) async {
    seen.addAll(candidates);
    return CaptureCommitResult(
      outcomes: [for (final _ in candidates) CandidateWriteOutcome.written],
      written: candidates.length,
      ids: [for (final _ in candidates) 'row-${seen.length}'],
    );
  }
}

/// One device: the raw drafts and the pending notes in memory, every write
/// counted.
class _Device {
  final values = <String, Object?>{};
  int writes = 0;

  /// While set, a raw draft write waits for it.
  Completer<void>? hold;
  late final ChatRawDraftStore drafts = ChatRawDraftStore(
    read: (k) => values[k],
    write: (k, v) async {
      writes++;
      await hold?.future;
      v == null ? values.remove(k) : values[k] = v;
    },
    scope: () => 'guest',
  );
  late final notes = ChatPendingStore(
    read: (k) => values[k],
    write: (k, v) async {
      writes++;
      v == null ? values.remove(k) : values[k] = v;
    },
    scope: () => 'guest',
  );
  RawDraftState get state => drafts.load();
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _Paths(this.dir);
  final Directory dir;

  /// While set, the temporary folder is given only when it completes.
  Completer<void>? hold;
  @override
  Future<String?> getTemporaryPath() async {
    await hold?.future;
    return dir.path;
  }
}

class _Photos implements PhotoCaptureService {
  _Photos(this.path);
  final String path;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> takePhoto() async => path;
  @override
  Future<String?> pickFromGallery() async => path;
}

class _Voice extends VoiceRecordingService {
  @override
  Future<bool> initialize() async => true;
  @override
  Future<SpeechListenResult> startListening({required String localeId}) async =>
      SpeechListenResult.requested;
  @override
  Future<String> stopListening() async => 'söylenen söz';
  @override
  Future<void> dispose() async {}
}

Future<ProviderContainer> _pump(
  WidgetTester t,
  _Device d, {
  _Parse? parse,
  _Apply? apply,
  List<Override> extra = const [],
  bool ai = true,
  ProviderContainer? keep,
  VoiceRecordingService? voice,
}) async {
  final container =
      keep ??
      ProviderContainer(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => ai),
          chatPendingStoreProvider.overrideWithValue(d.notes),
          chatRawDraftStoreProvider.overrideWithValue(d.drafts),
          currencySymbolProvider.overrideWith((ref) async => '₺'),
          aiParseServiceProvider.overrideWithValue(parse ?? _Parse()),
          aiEntryApplyServiceProvider.overrideWithValue(apply ?? _Apply()),
          ...extra,
        ],
      );
  if (keep == null) addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChatPage(createVoiceService: voice == null ? null : () => voice),
      ),
    ),
  );
  await t.pumpAndSettle();
  return container;
}

Future<void> _temporary(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('chat-temporary')));
  await t.pumpAndSettle();
}

Future<void> _send(WidgetTester t, String text) async {
  await t.enterText(find.byType(TextField), text);
  await t.pump(const Duration(milliseconds: 400));
  await t.testTextInput.receiveAction(TextInputAction.send);
  await t.pumpAndSettle();
}

/// The app is cut: the page goes without a word to the store.
Future<void> _cut(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pumpAndSettle();
}

void main() {
  testWidgets('nothing of a temporary chat is ever written; a record the '
      'person saves stays; leaving lets the conversation go', (t) async {
    final d = _Device();
    final apply = _Apply();
    final parse = _Parse();
    await _pump(t, d, parse: parse, apply: apply);
    await _temporary(t);
    expect(find.byKey(const ValueKey('chat-temporary-banner')), findsOne);
    expect(find.textContaining('kimseye gitmez'), findsNothing);
    expect(
      find.textContaining('çevrimiçi yapay zekâya'),
      findsOne,
      reason: 'AI is on: the banner names who may receive the words',
    );
    await _send(t, '500 ml su içtim');
    expect(parse.texts, ['500 ml su içtim']);
    expect(d.writes, 0, reason: 'no raw draft, no kept field text');
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1, reason: 'the person chose it: it is saved');
    expect(d.writes, 0);
    await _temporary(t);
    expect(find.text('500 ml su içtim'), findsNothing);
    expect(find.byKey(const ValueKey('chat-temporary-banner')), findsNothing);
    expect(d.writes, 0);
    expect(d.values, isEmpty);
  });

  testWidgets('R2: a record saved from a temporary chat with AI off keeps '
      'none of the words (row text, twin fingerprint, source key, note); '
      'the normal chat keeps them', (t) async {
    final d = _Device();
    final commit = _Commit();
    await _pump(
      t,
      d,
      ai: false,
      extra: [captureCommitProvider.overrideWithValue(commit)],
    );
    await _temporary(t);
    await _send(t, '500 ml su içtim');
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    final saved = commit.seen.single;
    expect(saved.kind, CandidateKind.water);
    expect(saved.amount, 500);
    expect(saved.raw, isEmpty, reason: 'the words are not written');
    expect(saved.fingerprint, isNot(contains('su')));
    expect(d.writes, 0);
    await _temporary(t);
    await _send(t, '400 ml su içtim');
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(commit.seen.last.raw, isNotEmpty, reason: 'normal chat unchanged');
  });

  testWidgets('R2: a normal "may already be saved" draft worked off when a '
      'temporary chat begins is not said inside it', (t) async {
    final d = _Device();
    await d.drafts.add(
      RawDraft(
        id: 'm',
        origin: RawDraftOrigin.typed,
        ownerRef: 'guest',
        at: DateTime.now(),
        text: '500 ml su içtim',
        startedAt: DateTime.now(),
      ),
    );
    d.hold = Completer<void>();
    await _pump(t, d);
    await _temporary(t);
    d.hold!.complete();
    d.hold = null;
    await t.pumpAndSettle();
    expect(find.textContaining('kaydedilmiş olabilir'), findsNothing);
    expect(d.state.drafts, isEmpty, reason: 'it became a pending note');
  });

  testWidgets('L2-177: a card the online AI made is marked as such; a card '
      'read on the phone is not', (t) async {
    final d = _Device();
    await _pump(t, d);
    await _send(t, '500 ml su içtim');
    expect(find.text('Onayla'), findsOne);
    expect(find.byKey(const ValueKey('ai-made-tag')), findsOne);
    expect(find.text('Yapay zekâ yaptı'), findsOne);
  });

  testWidgets('L2-177: a card read on the phone (AI off) has no AI mark', (
    t,
  ) async {
    final d = _Device();
    await _pump(t, d, ai: false);
    await _send(t, '500 ml su içtim');
    expect(find.text('Onayla'), findsOne);
    expect(find.byKey(const ValueKey('ai-made-tag')), findsNothing);
  });

  testWidgets('R1: sent drafts of the normal chat are not lost '
      'by a temporary chat: they come back when it ends', (t) async {
    final d = _Device();
    final parse = _Parse();
    await _pump(t, d, parse: parse);
    await _send(t, '500 ml su içtim');
    expect(find.text('Onayla'), findsOne);
    final kept = d.state.drafts.single.id;
    await _temporary(t);
    await t.pump();
    expect(d.state.drafts.map((x) => x.id), [kept]);
    await _temporary(t);
    expect(find.text('Onayla'), findsOne, reason: 'worked off again');
    expect(parse.texts, hasLength(2));
    expect(d.state.drafts.map((x) => x.id), [kept]);
  });

  testWidgets('R1: the switch does nothing while dictation runs', (t) async {
    final d = _Device();
    await _pump(t, d, voice: _Voice());
    await _temporary(t);
    await t.tap(find.byKey(const ValueKey('chat-voice')));
    await t.pumpAndSettle();
    await _temporary(t);
    expect(find.byKey(const ValueKey('chat-temporary-banner')), findsOne);
  });

  testWidgets('AI off: the banner says the words stay on the phone; a text '
      'that would wait as a note is not kept', (t) async {
    final d = _Device();
    await _pump(t, d, ai: false);
    await _temporary(t);
    expect(find.textContaining('kimseye gitmez'), findsOne);
    await _send(t, 'bugün hava çok güzeldi');
    expect(d.notes.load(), isEmpty);
    expect(find.textContaining('Saklanmadı'), findsOne);
    // A record read from it, the rest would wait as a note: not kept.
    await _send(t, '500 ml su içtim, hava da çok güzeldi');
    expect(d.notes.load(), isEmpty);
    expect(find.textContaining('Saklanmadı'), findsWidgets);
    expect(d.writes, 0);
  });

  testWidgets('the normal chat keeps its own field text: a temporary chat '
      'neither keeps nor shares its own, and it comes back after', (t) async {
    final d = _Device();
    await d.drafts.setComposer('normal taslak');
    final c = await _pump(t, d);
    expect(find.text('normal taslak'), findsOne);
    await _temporary(t);
    expect(find.text('normal taslak'), findsNothing);
    await t.enterText(find.byType(TextField), 'geçici yazı');
    await t.pump(const Duration(milliseconds: 400));
    expect(d.state.composer, 'normal taslak');
    expect(c.read(chatDraftProvider), 'normal taslak');
    // Closed in the temporary chat: the next chat shows the normal text.
    await _cut(t);
    await _pump(t, d, keep: c);
    expect(find.text('geçici yazı'), findsNothing);
    expect(find.text('normal taslak'), findsOne);
    await _temporary(t);
    await t.enterText(find.byType(TextField), 'geçici yazı');
    await _temporary(t);
    expect(find.text('geçici yazı'), findsNothing);
    expect(find.text('normal taslak'), findsOne);
  });

  testWidgets('a cut in a temporary chat leaves nothing at the next start', (
    t,
  ) async {
    final d = _Device();
    final parse = _Parse();
    final c = await _pump(t, d, parse: parse);
    await _temporary(t);
    await t.enterText(find.byType(TextField), 'yarım kalan');
    await t.pump(const Duration(milliseconds: 400));
    await _send(t, '500 ml su içtim');
    await _cut(t);
    await _pump(t, d, parse: parse, keep: c);
    expect(parse.texts, hasLength(1), reason: 'never worked off again');
    expect(find.text('Onayla'), findsNothing);
    expect(find.text('yarım kalan'), findsNothing);
    expect(d.values, isEmpty);
    expect(d.writes, 0);
  });

  testWidgets('day questions of a temporary chat go when it is closed', (
    t,
  ) async {
    final d = _Device();
    final c = await _pump(t, d, ai: false);
    await _temporary(t);
    await _send(t, 'dün su içtim');
    expect(
      c.read(chatOpenDaysProvider).kinds,
      isNotEmpty,
      reason: 'the day or amount is asked',
    );
    await _cut(t);
    expect(c.read(chatOpenDaysProvider).kinds, isEmpty);
  });

  testWidgets('AI sharing from a temporary chat: the dialog says what the '
      'server keeps and the grant is marked', (t) async {
    final d = _Device();
    final parse = _Parse(sharing: true);
    final transport = MockClient((r) async {
      if (r.method == 'GET') {
        return http.Response(
          jsonEncode({
            'policyVersion': '30000000-0000-4000-8000-000000000001',
            'provider': 'anthropic',
            'model': 'fixture',
            'consentVersion': 'ai-text-v2',
            'dailyRequests': 2,
            'maxInputBytes': 1000,
            'temporaryRequests': true,
          }),
          200,
        );
      }
      return http.Response('{}', 500);
    });
    addTearDown(transport.close);
    final gateway = AiGatewayClient(
      enabled: true,
      endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
      publishableKey: 'public-fixture',
      client: transport,
      session: () => const AiGatewaySession(
        '10000000-0000-4000-8000-000000000001',
        '20000000-0000-4000-8000-000000000001',
        'synthetic-access-token',
      ),
      epoch: () => 1,
      isWiping: () => false,
      consentAllows: (_, _) => true,
    );
    await _pump(
      t,
      d,
      parse: parse,
      extra: [aiGatewayClientProvider.overrideWithValue(gateway)],
    );
    await _temporary(t);
    await t.enterText(find.byType(TextField), '500 ml su içtim');
    await t.testTextInput.receiveAction(TextInputAction.send);
    for (var i = 0; i < 5; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-share-temporary-note')), findsOne);
    await t.tap(
      find.text(lookupAppLocalizations(const Locale('tr')).aiShareSend),
    );
    await t.pumpAndSettle();
    expect(parse.grants.single.temporary, isTrue);
    expect(d.writes, 0);
  });

  group('photo', () {
    late Directory tmp;
    late PathProviderPlatform before;
    late _Paths paths;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('l2057');
      before = PathProviderPlatform.instance;
      PathProviderPlatform.instance = paths = _Paths(tmp);
    });

    /// [until] first waits for a step of the real file system (a slow machine
    /// takes longer than the fixed rounds); the rounds after it stay, so what
    /// happens later is still seen.
    Future<void> settle(WidgetTester t, {bool Function()? until}) async {
      for (var i = 0; until != null && !until() && i < 200; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pump();
      }
      for (var i = 0; i < 5; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
    }

    testWidgets('R2: a normal photo kept before a temporary chat is not '
        'deleted by the switch and comes back after it', (t) async {
      final d = _Device();
      final f = File('${tmp.path}/image_picker_z.jpg')..writeAsBytesSync([1]);
      await _pump(
        t,
        d,
        extra: [photoCaptureServiceProvider.overrideWithValue(_Photos(f.path))],
      );
      await t.tap(find.byKey(const ValueKey('chat-plus')));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.photo_library_outlined));
      await settle(t, until: () => !f.existsSync());
      expect(find.textContaining('Fotoğrafı aldım'), findsOne);
      final draft = d.state.drafts.single;
      final held = File('${tmp.path}/lifeos_sohbet_taslak/${draft.file}');
      await _temporary(t);
      await settle(t);
      expect(held.existsSync(), isTrue, reason: 'the switch deletes nothing');
      await _temporary(t);
      await settle(t);
      expect(find.textContaining('Fotoğrafı aldım'), findsOne);
      expect(d.state.drafts.map((x) => x.id), [draft.id]);
    });

    testWidgets('R2: a normal photo still being kept when a temporary chat '
        'begins stays a draft and comes back with the normal chat', (t) async {
      final d = _Device();
      final f = File('${tmp.path}/image_picker_y.jpg')..writeAsBytesSync([1]);
      await _pump(
        t,
        d,
        extra: [photoCaptureServiceProvider.overrideWithValue(_Photos(f.path))],
      );
      d.hold = Completer<void>();
      await t.tap(find.byKey(const ValueKey('chat-plus')));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.photo_library_outlined));
      await settle(t);
      expect(d.writes, 1, reason: 'the photo draft is being written');
      await _temporary(t);
      d.hold!.complete();
      d.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(find.textContaining('Fotoğrafı aldım'), findsNothing);
      final draft = d.state.drafts.single;
      final held = File('${tmp.path}/lifeos_sohbet_taslak/${draft.file}');
      expect(held.existsSync(), isTrue, reason: 'not deleted by the switch');
      await _temporary(t);
      await settle(t);
      expect(find.textContaining('Fotoğrafı aldım'), findsOne);
      expect(held.existsSync(), isTrue);
      expect(d.state.drafts.map((x) => x.id), [draft.id]);
    });

    testWidgets('R2: a normal photo being shown again when a temporary chat '
        'begins does not enter it and is not deleted by leaving it', (t) async {
      final d = _Device();
      final dir = Directory('${tmp.path}/lifeos_sohbet_taslak')..createSync();
      final held = File('${dir.path}/p.jpg')..writeAsBytesSync([1, 2]);
      await d.drafts.add(
        RawDraft(
          id: 'p',
          origin: RawDraftOrigin.photo,
          ownerRef: 'guest',
          at: DateTime(2026, 11, 18),
          file: 'p.jpg',
        ),
      );
      paths.hold = Completer<void>();
      await _pump(
        t,
        d,
        extra: [photoCaptureServiceProvider.overrideWithValue(_Photos(''))],
      );
      await _temporary(t);
      paths.hold!.complete();
      paths.hold = null;
      await settle(t);
      expect(find.textContaining('Fotoğrafı aldım'), findsNothing);
      await _temporary(t);
      await settle(t);
      expect(held.existsSync(), isTrue, reason: 'leaving deleted nothing');
      expect(d.state.drafts.map((x) => x.id), ['p']);
      expect(find.textContaining('Fotoğrafı aldım'), findsOne);
    });
    tearDown(() {
      PathProviderPlatform.instance = before;
      tmp.deleteSync(recursive: true);
    });

    testWidgets('a photo of a temporary chat is not kept and goes when the '
        'chat is left', (t) async {
      final d = _Device();
      final f = File('${tmp.path}/image_picker_x.jpg')..writeAsBytesSync([1]);
      await _pump(
        t,
        d,
        extra: [photoCaptureServiceProvider.overrideWithValue(_Photos(f.path))],
      );
      await _temporary(t);
      await t.tap(find.byKey(const ValueKey('chat-plus')));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.photo_library_outlined));
      for (var i = 0; i < 5; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.textContaining('Fotoğrafı aldım'), findsOne);
      expect(d.writes, 0, reason: 'no photo draft');
      expect(f.existsSync(), isTrue, reason: 'not moved to the held folder');
      expect(
        Directory('${tmp.path}/lifeos_sohbet_taslak').existsSync() &&
            Directory('${tmp.path}/lifeos_sohbet_taslak').listSync().isNotEmpty,
        isFalse,
      );
      await _temporary(t);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      expect(f.existsSync(), isFalse, reason: 'leaving deletes it');
    });
  });
}
