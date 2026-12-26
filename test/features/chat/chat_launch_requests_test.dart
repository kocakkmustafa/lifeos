// LIFE-UI-09c — paylaşım menüsü metni ve "anlat" isteği sohbet yoluna düşer.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/chat/chat_launch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _FakeVoice extends VoiceRecordingService {
  int starts = 0;
  @override
  Future<bool> initialize() async => true;
  @override
  Future<SpeechListenResult> startListening({required String localeId}) async {
    starts++;
    return SpeechListenResult.requested;
  }

  @override
  Future<String> stopListening() async => '';
  @override
  Future<void> dispose() async {}
}

/// L2-064: a voice whose stop waits until the test completes it.
class _SlowStopVoice extends VoiceRecordingService {
  final stops = <Completer<String>>[];
  Completer<String> get stopped => stops.first;
  int cancels = 0;
  @override
  Future<bool> initialize() async => true;
  @override
  Future<SpeechListenResult> startListening({required String localeId}) async =>
      SpeechListenResult.requested;
  @override
  Future<String> stopListening() {
    final c = Completer<String>();
    stops.add(c);
    return c.future;
  }

  Completer<void>? cancelGate;
  @override
  Future<void> cancel() async {
    cancels++;
    if (cancelGate != null) await cancelGate!.future;
  }

  @override
  Future<void> dispose() async {}
}

class _Harness {
  _Harness(this.container, this.voice, this.tickers);
  final ProviderContainer container;
  final _FakeVoice voice;
  final ValueNotifier<bool> tickers;
}

Future<_Harness> _pump(
  WidgetTester tester, {
  bool unlocked = true,
  VoiceRecordingService? voiceService,
}) async {
  Object? mem;
  final store = ChatPendingStore(
    read: (_) => mem,
    write: (_, v) async => mem = v,
  );
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiGatewayClientProvider.overrideWith(
        (ref) => throw StateError('ağ okunmamalı'),
      ),
    ],
  );
  addTearDown(container.dispose);
  final voice = _FakeVoice();
  final tickers = ValueNotifier<bool>(unlocked);
  addTearDown(tickers.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ValueListenableBuilder<bool>(
          valueListenable: tickers,
          builder: (_, on, _) => TickerMode(
            enabled: on,
            child: ChatPage(createVoiceService: () => voiceService ?? voice),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(container, voice, tickers);
}

String _field(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const ValueKey('chat-input')))
    .controller!
    .text;

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));
  extraTests();

  testWidgets('paylaşılan metin giriş alanına taslak düşer, gönderilmez', (
    tester,
  ) async {
    final h = await _pump(tester);
    h.container
        .read(sharedCaptureInboxProvider.notifier)
        .receive('kahve 45\nsu 500');
    await tester.pumpAndSettle();
    expect(_field(tester), 'kahve 45\nsu 500');
    expect(h.container.read(sharedCaptureInboxProvider), isEmpty);
    // Otomatik gönderim yok: kullanıcı mesajı/ekranda mesaj balonu yok.
    expect(find.text('kahve 45\nsu 500'), findsOneWidget); // yalnız alan
  });

  testWidgets('dolu alana eklenir; kilitliyken bekler, açılınca tüketilir', (
    tester,
  ) async {
    final h = await _pump(tester, unlocked: false);
    h.container.read(sharedCaptureInboxProvider.notifier).receive('paylaşım');
    await tester.pumpAndSettle();
    expect(_field(tester), '');
    expect(h.container.read(sharedCaptureInboxProvider), ['paylaşım']);
    h.tickers.value = true;
    await tester.pumpAndSettle();
    expect(_field(tester), 'paylaşım');
    expect(h.container.read(sharedCaptureInboxProvider), isEmpty);
  });

  testWidgets('anlat isteği mikrofonu bir kez başlatır', (tester) async {
    final h = await _pump(tester);
    h.container.read(voiceCaptureRequestProvider.notifier).request();
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
    expect(
      h.container.read(voiceCaptureRequestProvider.notifier).pending,
      isFalse,
    );
  });

  testWidgets('anlat isteği kilitliyken mikrofon açmaz', (tester) async {
    final h = await _pump(tester, unlocked: false);
    h.container.read(voiceCaptureRequestProvider.notifier).request();
    await tester.pumpAndSettle();
    expect(h.voice.starts, 0);
    h.tickers.value = true;
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
  });

  testWidgets('hesap değişince alan ve bekleyen istekler temizlenir', (
    tester,
  ) async {
    final h = await _pump(tester);
    h.container
        .read(sharedCaptureInboxProvider.notifier)
        .receive('A hesabı notu');
    await tester.pumpAndSettle();
    expect(_field(tester), 'A hesabı notu');
    h.tickers.value = false;
    await tester.pumpAndSettle();
    h.container.read(sharedCaptureInboxProvider.notifier).receive('bekleyen');
    h.container.read(voiceCaptureRequestProvider.notifier).request();
    ScopeService.setCurrentUserId('user-b');
    await tester.pump();
    h.tickers.value = true;
    await tester.pumpAndSettle();
    expect(_field(tester), '');
    expect(h.container.read(sharedCaptureInboxProvider), isEmpty);
    expect(h.voice.starts, 0);
  });
}

void extraTests() {
  testWidgets('L2-064: hesap durdurma beklenirken değişirse sözler yeni '
      'hesabın alanına düşmez', (tester) async {
    final slow = _SlowStopVoice();
    await _pump(tester, voiceService: slow);
    await tester.tap(find.byKey(const ValueKey('chat-voice')));
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    // Stop: the words have not come yet.
    await tester.tap(find.byKey(const ValueKey('chat-voice')));
    await tester.pump();
    ScopeService.setCurrentUserId('user-d');
    await tester.pump();
    slow.stopped.complete('A hesabının sözleri');
    await tester.pumpAndSettle();
    expect(_field(tester), '');
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
    expect(slow.cancels, greaterThanOrEqualTo(1));
  });

  testWidgets('L2-064: eski durdurma geç dönse de yeni hesabın dinlemesi '
      'açık kalır ve durdurulabilir', (tester) async {
    final slow = _SlowStopVoice();
    await _pump(tester, voiceService: slow);
    final mic = find.byKey(const ValueKey('chat-voice'));
    await tester.tap(mic);
    await tester.pump();
    await tester.tap(mic);
    await tester.pump();
    ScopeService.setCurrentUserId('user-e');
    await tester.pump();
    // The new account starts its own turn before the old stop returns.
    await tester.tap(mic);
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    slow.stops.first.complete('A hesabının sözleri');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    expect(_field(tester), '');
    await tester.tap(mic);
    await tester.pump();
    slow.stops.last.complete('B hesabının sözleri');
    await tester.pumpAndSettle();
    expect(slow.stops, hasLength(2));
    expect(_field(tester), 'B hesabının sözleri');
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
  });

  testWidgets('L2-064: geç sonuçtan sonra mikrofon kapanırken gelen '
      'dokunuşlar dinlemeyi takılı bırakmaz', (tester) async {
    final slow = _SlowStopVoice();
    await _pump(tester, voiceService: slow);
    final mic = find.byKey(const ValueKey('chat-voice'));
    await tester.tap(mic);
    await tester.pump();
    slow.cancelGate = Completer<void>();
    await tester.tap(mic);
    await tester.pump();
    // The words do not come within the wait; the microphone is closing.
    await tester.pump(const Duration(seconds: 16));
    await tester.tap(mic);
    await tester.pump();
    await tester.tap(mic);
    await tester.pump();
    slow.cancelGate!.complete();
    slow.cancelGate = null;
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
    expect(_field(tester), '');
    // The next tap starts a new turn that can be stopped.
    await tester.tap(mic);
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    await tester.tap(mic);
    await tester.pump();
    slow.stops.last.complete('yeni tur');
    await tester.pumpAndSettle();
    expect(_field(tester), 'yeni tur');
  });

  testWidgets('L2-064: durdurma beklerken ikinci dokunuş bir şey değiştirmez', (
    tester,
  ) async {
    final slow = _SlowStopVoice();
    await _pump(tester, voiceService: slow);
    final mic = find.byKey(const ValueKey('chat-voice'));
    await tester.tap(mic);
    await tester.pump();
    await tester.tap(mic);
    await tester.pump();
    await tester.tap(mic);
    await tester.pump();
    expect(slow.stops, hasLength(1));
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    slow.stops.single.complete('tek tur');
    await tester.pumpAndSettle();
    expect(_field(tester), 'tek tur');
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
  });

  testWidgets('dinleme sürerken gelen anlat isteği düşer, yeniden açmaz', (
    tester,
  ) async {
    final h = await _pump(tester);
    final n = h.container.read(voiceCaptureRequestProvider.notifier);
    n.request();
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
    n.request();
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
    expect(n.pending, isFalse);
    await tester.tap(find.byIcon(Icons.stop_circle_outlined));
    await tester.pumpAndSettle();
    expect(h.voice.starts, 1);
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
  });

  testWidgets('hesap değişince sürmekte olan dikte kapatılır', (tester) async {
    final h = await _pump(tester);
    h.container.read(voiceCaptureRequestProvider.notifier).request();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    ScopeService.setCurrentUserId('user-c');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
    expect(_field(tester), '');
  });

  test('sohbet bağlı değilken hesap değişince bekleyenler boşalır', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.read(sharedCaptureInboxProvider.notifier).receive('gizli');
    c.read(voiceCaptureRequestProvider.notifier).request();
    expect(c.read(sharedCaptureInboxProvider), ['gizli']);
    ScopeService.setCurrentUserId('user-d');
    expect(c.read(sharedCaptureInboxProvider), isEmpty);
    expect(c.read(voiceCaptureRequestProvider.notifier).pending, isFalse);
  });

  testWidgets('sohbet açıkken ikinci istek rotayı ve taslağı bozmaz', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        aiAvailableProvider.overrideWith((ref) async => false),
        chatPendingStoreProvider.overrideWithValue(
          ChatPendingStore(read: (_) => null, write: (_, _) async {}),
        ),
        currencySymbolProvider.overrideWith((ref) async => '₺'),
        aiGatewayClientProvider.overrideWith(
          (ref) => throw StateError('ağ okunmamalı'),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: '/today',
      routes: [
        GoRoute(path: '/today', builder: (_, _) => const Text('bugun')),
        GoRoute(path: '/chat', builder: (_, _) => const ChatPage()),
        GoRoute(path: '/other', builder: (_, _) => const Text('diger')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    openChatForLaunch(router, container: container);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-input')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('chat-input')), 'yarım');
    // Sohbetin üstüne başka rota gelse de ikinci istek rotayı değiştirmez.
    unawaited(router.push<void>('/other'));
    await tester.pumpAndSettle();
    container.read(sharedCaptureInboxProvider.notifier).receive('ikinci');
    openChatForLaunch(router, container: container);
    await tester.pumpAndSettle();
    expect(find.text('diger'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(_field(tester), 'yarım\nikinci');
  });
}
