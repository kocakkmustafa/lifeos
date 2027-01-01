// LIFE-UI-12 — eski giriş çubuğundan sohbete taşınan korumalar:
// (a) taslak koruma, (b) fiş tarama, ses/dikte, onay/yazım güvenceleri.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show todayDateProvider;
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/day_turn.dart';
import '../../support/in_memory_capture_candidate_store.dart';

class _Sinks implements QuickCaptureSinks {
  final calls = <String>[];
  final expenseDays = <DateTime>[];
  bool failAfterWrite = false;
  Completer<void>? gate;
  final entered = Completer<void>();
  @override
  Future<void> addExpense(double a, String? n, DateTime d) async {
    calls.add('expense:${a.toInt()}');
    expenseDays.add(d);
    if (failAfterWrite) throw StateError('sink down');
  }

  @override
  Future<void> addFinance(String t, double a, String? n, DateTime d) async =>
      calls.add('$t:${a.toInt()}');
  @override
  Future<void> addHealthEntry(String t, double v, String? u, DateTime d) async {
    calls.add('health:$t:${v.toInt()}');
    if (gate != null) {
      if (!entered.isCompleted) entered.complete();
      await gate!.future;
    }
  }

  @override
  Future<void> setMood(int m, DateTime d) async => calls.add('mood:$m');
  @override
  Future<void> brainIngest(CaptureType t, double a, DateTime d) async {}
}

class _Voice extends VoiceRecordingService {
  _Voice({this.available = true, this.transcript = ''});
  final bool available;
  final String transcript;
  final locales = <String>[];
  bool disposed = false;
  @override
  Future<bool> initialize() async => available;
  @override
  Future<SpeechListenResult> startListening({required String localeId}) async {
    locales.add(localeId);
    return available
        ? SpeechListenResult.requested
        : SpeechListenResult.unavailable;
  }

  @override
  Future<String> stopListening() async => transcript;
  @override
  Future<void> dispose() async => disposed = true;
}

/// The microphone question is still open until [gate] completes.
class _HeldVoice extends _Voice {
  _HeldVoice(this.gate);
  final Completer<bool> gate;
  bool asked = false;
  @override
  Future<bool> initialize() {
    asked = true;
    return gate.future;
  }
}

class _Source implements ReceiptImageSource {
  int captures = 0;
  @override
  Future<String?> capture() async {
    captures++;
    return '/tmp/does-not-matter.jpg';
  }
}

class _Reader implements ReceiptTextReader {
  _Reader(this.lines);
  final List<String> lines;
  @override
  Future<List<String>?> readLines(String imagePath) async => lines;
}

class _Env {
  _Env(this.container, this.sinks, this.source, this.voice);
  final ProviderContainer container;
  final _Sinks sinks;
  final _Source source;
  final _Voice voice;
}

Widget _app(ProviderContainer c, {Widget? home, GoRouter? router}) =>
    UncontrolledProviderScope(
      container: c,
      child: router != null
          ? MaterialApp.router(
              routerConfig: router,
              theme: buildAppTheme(),
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            )
          : MaterialApp(
              theme: buildAppTheme(),
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: home,
            ),
    );

ProviderContainer _container(
  _Sinks sinks,
  _Source source,
  List<String> lines, [
  DayTurn? turn,
]) {
  Object? mem;
  final c = ProviderContainer(
    overrides: [
      ...?turn?.overrides,
      aiAvailableProvider.overrideWith((ref) async {
        final g = _aiGate;
        if (g != null) {
          _aiGateEntered.complete();
          return g.future;
        }
        return false;
      }),
      chatPendingStoreProvider.overrideWithValue(
        ChatPendingStore(read: (_) => mem, write: (_, v) async => mem = v),
      ),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async {
        final g = _currencyGate;
        if (g != null) {
          if (!_currencyEntered.isCompleted) _currencyEntered.complete();
          await g.future;
        }
        return _profileCode;
      }),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: InMemoryCaptureCandidateStore(),
          legacy: QuickCaptureApplyService(sinks),
        ),
      ),
      receiptScanServiceProvider.overrideWith(
        (ref) =>
            ReceiptScanService(source, _Reader(lines), remove: (_) async {}),
      ),
      aiGatewayClientProvider.overrideWith(
        (ref) => throw StateError('ağ okunmamalı'),
      ),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

Future<_Env> _pump(
  WidgetTester tester, {
  List<String> lines = const [],
  _Voice? voice,
  DayTurn? turn,
}) async {
  final sinks = _Sinks();
  final source = _Source();
  final v = voice ?? _Voice();
  final c = _container(sinks, source, lines, turn);
  await tester.pumpWidget(_app(c, home: ChatPage(createVoiceService: () => v)));
  await tester.pumpAndSettle();
  return _Env(c, sinks, source, v);
}

GoRouter _router() {
  final router = GoRouter(
    initialLocation: '/chat',
    routes: [
      GoRoute(path: '/chat', builder: (_, _) => const ChatPage()),
      GoRoute(path: '/other', builder: (_, _) => const Text('diger')),
    ],
  );
  addTearDown(router.dispose);
  return router;
}

String _profileCode = 'TRY';
Completer<bool>? _aiGate;
var _aiGateEntered = Completer<void>();
Completer<void>? _currencyGate;
var _currencyEntered = Completer<void>();
final _input = find.byKey(const ValueKey('chat-input'));
String _field(WidgetTester t) => t.widget<TextField>(_input).controller!.text;

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(_input, text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _openReceipt(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('chat-plus')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Fiş'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _profileCode = 'TRY';
    _currencyGate = null;
    _aiGate = null;
    _currencyEntered = Completer<void>();
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  group('(a) taslak koruma', () {
    testWidgets('sohbetten çıkınca yarım metin korunur, dönünce gelir', (
      tester,
    ) async {
      final c = _container(_Sinks(), _Source(), const []);
      final router = _router();
      await tester.pumpWidget(_app(c, router: router));
      await tester.pumpAndSettle();
      await tester.enterText(_input, 'kahve 45, su 500');
      router.go('/other');
      await tester.pumpAndSettle();
      expect(find.text('diger'), findsOneWidget);
      expect(_input, findsNothing);
      router.go('/chat');
      await tester.pumpAndSettle();
      expect(_field(tester), 'kahve 45, su 500');
      expect(tester.takeException(), isNull);
    });

    testWidgets('uygulama arka plana alınıp dönünce taslak durur', (
      tester,
    ) async {
      await _pump(tester);
      await tester.enterText(_input, 'yarım kalan not');
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(_field(tester), 'yarım kalan not');
    });

    testWidgets('gönderilen metin taslakta kalmaz', (tester) async {
      final e = await _pump(tester);
      await tester.enterText(_input, '500 ml su içtim');
      await tester.pump();
      expect(e.container.read(chatDraftProvider), '500 ml su içtim');
      await tester.tap(find.byKey(const ValueKey('chat-send')));
      await tester.pumpAndSettle();
      expect(e.container.read(chatDraftProvider), isEmpty);
    });

    testWidgets(
      'hesap değişince (sohbet kapalıyken de) taslak sonraki hesaba geçmez',
      (tester) async {
        final c = _container(_Sinks(), _Source(), const []);
        final router = _router();
        await tester.pumpWidget(_app(c, router: router));
        await tester.pumpAndSettle();
        await tester.enterText(_input, 'gizli taslak');
        router.go('/other');
        await tester.pumpAndSettle();
        ScopeService.setCurrentUserId('user-z');
        expect(c.read(chatDraftProvider), isEmpty);
        router.go('/chat');
        await tester.pumpAndSettle();
        expect(_field(tester), isEmpty);
      },
    );
  });

  group('(b) fiş tarama', () {
    final receipt = ['MİGROS', 'TARİH: 28.10.2026', 'TOPLAM *245,90 TL'];

    testWidgets('ilk dokunuş: açıklama; Vazgeç → kamera açılmaz, sonra yine '
        'sorulur', (tester) async {
      final e = await _pump(tester, lines: receipt);
      await _openReceipt(tester);
      expect(find.text('Fişi tara'), findsOneWidget);
      expect(find.textContaining('görüntü saklanmaz'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(e.source.captures, 0);
      await _openReceipt(tester);
      expect(find.text('Fişi tara'), findsOneWidget);
    });

    testWidgets('Devam → tarama → kart: tutar, satıcı, fiş tarihi notu; '
        'onaysız yazım yok; Onayla → tek kayıt', (tester) async {
      final e = await _pump(tester, lines: receipt);
      await _openReceipt(tester);
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
      expect(e.source.captures, 1);
      expect(find.textContaining('MİGROS'), findsWidgets);
      expect(find.textContaining('245,9'), findsWidgets);
      expect(find.textContaining('Fiş tarihi:'), findsOneWidget);
      expect(find.textContaining('saklanmadı'), findsOneWidget);
      expect(e.sinks.calls, isEmpty, reason: 'onaysız yazma YOK');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['expense:245']);
      // Açıklama yalnız ilk kez: ikinci dokunuş doğrudan kameraya gider.
      await _openReceipt(tester);
      expect(find.text('Fişi tara'), findsNothing);
      expect(e.source.captures, 2);
    });

    for (final (name, turnDay) in <(String, void Function(DayTurn, DateTime))>[
      ('midnight while open', (d, at) => d.midnight(at)),
      ('back from the background', (d, at) => d.comeBack(at)),
    ]) {
      testWidgets('$name: a receipt without a date is of the new day', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          kReceiptScanRationaleSeenKey: true,
        });
        final turn = DayTurn(DateTime(2026, 11, 18, 23, 50));
        final e = await _pump(
          tester,
          lines: const ['MİGROS', 'TOPLAM *245,90 TL'],
          turn: turn,
        );
        // The day was already asked for once, as the open app does.
        e.container.listen(todayDateProvider, (_, _) {});
        turnDay(turn, DateTime(2026, 11, 19, 0, 0, 1));
        await tester.pumpAndSettle();
        await _openReceipt(tester);
        await tester.tap(find.text('Onayla'));
        await tester.pumpAndSettle();
        expect(e.sinks.expenseDays, [DateTime(2026, 11, 19)]);
      });
    }

    testWidgets('a total that the payment line contradicts arrives '
        'unselected: one look at the amount, then it can be saved', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        kReceiptScanRationaleSeenKey: true,
      });
      final e = await _pump(
        tester,
        lines: const [
          'MİGROS',
          'TARİH: 28.10.2026',
          'TOPLAM 7188,41',
          'KREDİ KARTI 188,41',
        ],
      );
      await _openReceipt(tester);
      expect(find.textContaining('kontrol et'), findsOneWidget);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty, reason: 'the amount was not looked at');
      final look = find.textContaining('Onayla, Tutar: ₺');
      expect(look, findsOneWidget);
      await tester.tap(look);
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty, reason: 'looking saves nothing');
      expect(find.textContaining('kontrol et'), findsNothing);
      expect(look, findsNothing);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['expense:7188']);
    });

    testWidgets('a certain total asks nothing more', (tester) async {
      SharedPreferences.setMockInitialValues({
        kReceiptScanRationaleSeenKey: true,
      });
      final e = await _pump(
        tester,
        lines: const ['MİGROS', 'TOPLAM 188,41', 'KREDİ KARTI 188,41'],
      );
      await _openReceipt(tester);
      expect(find.textContaining('kontrol et'), findsNothing);
      expect(find.textContaining('Onayla, Tutar'), findsNothing);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['expense:188']);
    });

    testWidgets('Düzelt: fiş kartı yazım yapmadan kapanır', (tester) async {
      SharedPreferences.setMockInitialValues({
        kReceiptScanRationaleSeenKey: true,
      });
      final e = await _pump(tester, lines: receipt);
      await _openReceipt(tester);
      expect(find.text('Onayla'), findsOneWidget);
      await tester.tap(find.text('Düzelt'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
      expect(find.text('Onayla'), findsNothing);
    });

    testWidgets('toplam yoksa nazik bilgi, kart açılmaz', (tester) async {
      SharedPreferences.setMockInitialValues({
        kReceiptScanRationaleSeenKey: true,
      });
      final e = await _pump(tester, lines: const ['Merhaba']);
      await _openReceipt(tester);
      expect(find.textContaining('toplam bulunamadı'), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(e.sinks.calls, isEmpty);
    });
  });

  group('ses (dikte)', () {
    testWidgets('konuş → durdur: metin alana eklenir, kendiliğinden '
        'gönderilmez', (tester) async {
      final v = _Voice(transcript: '7 saat uyudum, su 500 ml');
      final e = await _pump(tester, voice: v);
      await tester.tap(find.byKey(const ValueKey('chat-voice')));
      await tester.pump();
      expect(v.locales.single, 'tr');
      expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('chat-voice')));
      await tester.pump();
      expect(_field(tester), '7 saat uyudum, su 500 ml');
      expect(find.text('Onayla'), findsNothing);
      expect(e.sinks.calls, isEmpty);
    });

    testWidgets('L2-177: where the voice goes is said from the one table '
        'on the start button and while it listens', (tester) async {
      final l = lookupAppLocalizations(const Locale('tr'));
      final line = dataFlowLine(l, DataFlow.voice);
      await _pump(tester, voice: _Voice(transcript: 'x'));
      final button = find.byKey(const ValueKey('chat-voice'));
      expect(tester.widget<IconButton>(button).tooltip, contains(line));
      expect(
        find.byKey(const ValueKey('chat-voice-destination')),
        findsNothing,
      );
      await tester.tap(button);
      await tester.pump();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('chat-voice-destination')))
            .data,
        line,
      );
      await tester.tap(button);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('chat-voice-destination')),
        findsNothing,
      );
    });

    testWidgets('L2-177: the voice line shows while the microphone is still '
        'being asked for', (tester) async {
      final gate = Completer<bool>();
      final v = _HeldVoice(gate);
      await _pump(tester, voice: v);
      await tester.tap(find.byKey(const ValueKey('chat-voice')));
      await tester.pump();
      expect(v.asked, isTrue);
      expect(
        find.byKey(const ValueKey('chat-voice-destination')),
        findsOneWidget,
      );
      gate.complete(false);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('chat-voice-destination')),
        findsNothing,
      );
    });

    testWidgets('ses kullanılamıyorsa nazik bilgi, metin korunur', (
      tester,
    ) async {
      await _pump(tester, voice: _Voice(available: false));
      await tester.tap(find.byKey(const ValueKey('chat-voice')));
      await tester.pump();
      expect(find.textContaining('Sesli giriş'), findsOneWidget);
      expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
      expect(_field(tester), isEmpty);
    });

    testWidgets('sohbet kapanınca ses servisi kapatılır', (tester) async {
      final v = _Voice();
      await _pump(tester, voice: v);
      await tester.tap(find.byKey(const ValueKey('chat-voice')));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(v.disposed, isTrue);
    });
  });

  group('onay / yazım güvenceleri', () {
    testWidgets('Onayla art arda iki kez basılsa da tek kayıt', (tester) async {
      final e = await _pump(tester);
      await _send(tester, '500 ml su içtim');
      final approve = find.text('Onayla');
      await tester.tap(approve);
      await tester.tap(approve, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:500']);
    });

    testWidgets('Düzelt sonrası düzeltilmiş metin yazılır, eskisi yazılmaz', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, '500 ml su içtim');
      await tester.tap(find.text('Düzelt'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
      expect(_field(tester), '500 ml su içtim');
      await _send(tester, '750 ml su içtim');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:750']);
    });

    testWidgets('yazım hatası sonrası yeniden Onayla çift kayıt üretmez', (
      tester,
    ) async {
      final e = await _pump(tester);
      e.sinks.failAfterWrite = true;
      await _send(tester, '120 TL market');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls.length, 1);
      expect(find.text('1 kayıt işlendi.'), findsNothing);
      expect(find.textContaining('Bazı kayıtlar'), findsOneWidget);
      e.sinks.failAfterWrite = false;
      // Kart kapanır: yeniden Onayla yok.
      expect(find.text('Onayla'), findsNothing);
      expect(
        e.sinks.calls.where((x) => x == 'expense:120').length,
        1,
        reason: 'kısmi hatadan sonra aynı aday ikinci kez yazılmaz',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('hesap ömrü', () {
    for (final transition in ['sign-out', 'a-to-b', 'a-to-b-to-a']) {
      testWidgets('açık onay kartı iptal olur: $transition', (tester) async {
        ScopeService.setCurrentUserId('chat-user-a');
        final e = await _pump(tester);
        await _send(tester, '500 ml su içtim');
        expect(find.text('Onayla'), findsOneWidget);
        ScopeService.setCurrentUserId(
          transition == 'sign-out' ? null : 'chat-user-b',
        );
        if (transition == 'a-to-b-to-a') {
          ScopeService.setCurrentUserId('chat-user-a');
        }
        await tester.pumpAndSettle();
        expect(find.text('Onayla'), findsNothing);
        expect(e.sinks.calls, isEmpty);
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('yazım sürerken hesap değişirse geç sonuç arayüze sızmaz', (
      tester,
    ) async {
      ScopeService.setCurrentUserId('chat-user-a');
      final e = await _pump(tester);
      e.sinks.gate = Completer<void>();
      await _send(tester, '500 ml su içtim');
      await tester.runAsync(() => tester.tap(find.text('Onayla')));
      await tester.runAsync(
        () => e.sinks.entered.future.timeout(const Duration(seconds: 5)),
      );
      ScopeService.setCurrentUserId('chat-user-b');
      e.sinks.gate!.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 kayıt işlendi.'), findsNothing);
      expect(find.text('Onayla'), findsNothing);
      expect(_field(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('(c) kur', () {
    testWidgets('onay ile yazım arasında profil kuru değişirse hiçbir şey '
        'yazılmaz (ADR-0001)', (tester) async {
      final e = await _pump(tester);
      await _send(tester, '120 TL market');
      expect(find.text('Onayla'), findsOneWidget);
      _profileCode = 'USD';
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
      expect(find.text('1 kayıt işlendi.'), findsNothing);
    });

    testWidgets('profil dışı para birimi yazılmaz, dönüştürülmez', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, '50 dolar market');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
    });

    testWidgets('profil kuruyla aynı birim yazılır', (tester) async {
      final e = await _pump(tester);
      await _send(tester, '120 TL market');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['expense:120']);
    });
  });

  group('hesap değişimi: konuşma ve yarım akışlar', () {
    testWidgets('kur yenilemesi sürerken hesap değişirse hiçbir depoya '
        'yazılmaz', (tester) async {
      ScopeService.setCurrentUserId('chat-user-a');
      final e = await _pump(tester);
      await _send(tester, '120 TL market');
      _currencyGate = Completer<void>();
      await tester.runAsync(() => tester.tap(find.text('Onayla')));
      await tester.runAsync(
        () => _currencyEntered.future.timeout(const Duration(seconds: 5)),
      );
      ScopeService.setCurrentUserId('chat-user-b');
      _currencyGate!.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
      expect(find.text('1 kayıt işlendi.'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('balonlar ve yarım PSS-10 temizlenir; B yeni konuşma görür', (
      tester,
    ) async {
      ScopeService.setCurrentUserId('chat-user-a');
      final e = await _pump(tester);
      await _send(tester, '300 ml su içtim');
      await _send(tester, 'pss10');
      expect(find.text('Onayla'), findsOneWidget);
      expect(find.textContaining('300 ml'), findsWidgets);
      ScopeService.setCurrentUserId('chat-user-b');
      await tester.pumpAndSettle();
      expect(find.textContaining('300 ml'), findsNothing);
      expect(find.text('Onayla'), findsNothing);
      // Yarım PSS B adına sürmez: normal metin normal akıştan geçer.
      await _send(tester, '500 ml su içtim');
      expect(find.text('Onayla'), findsOneWidget);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:500']);
    });
  });

  group('uçuştaki akışlar hesap değişiminden sonra atılır', () {
    testWidgets('yazım sürerken hesap değişirse A kaydı B silme akışında '
        'aday olmaz', (tester) async {
      ScopeService.setCurrentUserId('chat-user-a');
      final e = await _pump(tester);
      e.sinks.gate = Completer<void>();
      await _send(tester, '250 ml su içtim');
      await tester.runAsync(() => tester.tap(find.text('Onayla')));
      await tester.runAsync(
        () => e.sinks.entered.future.timeout(const Duration(seconds: 5)),
      );
      ScopeService.setCurrentUserId('chat-user-b');
      e.sinks.gate!.complete();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      await _send(tester, 'son su kaydını sil');
      expect(find.text('Sil'), findsNothing);
      expect(find.textContaining('bulamadım'), findsWidgets);
    });

    testWidgets('gönderim beklerken hesap değişirse geç gelen kart B '
        'konuşmasına eklenmez', (tester) async {
      ScopeService.setCurrentUserId('chat-user-a');
      await _pump(tester);
      final gate = Completer<bool>();
      // AI kullanılabilirliği bekletilir: _handle uçuşta kalır.
      final c = ProviderScope.containerOf(
        tester.element(find.byType(ChatPage)),
      );
      _aiGate = gate;
      _aiGateEntered = Completer<void>();
      c.invalidate(aiAvailableProvider);
      await tester.pump();
      await tester.enterText(_input, '500 ml su içtim');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('chat-send')));
      await tester.pump();
      await tester.runAsync(
        () => _aiGateEntered.future.timeout(const Duration(seconds: 5)),
      );
      ScopeService.setCurrentUserId('chat-user-b');
      gate.complete(false);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('500 ml'), findsNothing);
    });
  });
}
