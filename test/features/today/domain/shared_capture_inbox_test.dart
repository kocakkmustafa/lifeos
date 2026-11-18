// LIFE-P1-04a — paylaşım alıcısı: ayrıştırma, kuyruk, köprü, gizlilik.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeBridge implements SharedCaptureBridge {
  _FakeBridge(this.initial);
  String? initial;
  int takes = 0;
  final controller = StreamController<String>.broadcast();

  @override
  Future<String?> takeInitial() async {
    takes++;
    final v = initial;
    initial = null;
    return v;
  }

  @override
  Stream<String> get onShared => controller.stream;
}

Widget _harness(ProviderContainer c, {bool tickers = true}) =>
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TickerMode(enabled: tickers, child: const CaptureBar()),
        ),
      ),
    );

String _field(WidgetTester t) =>
    t.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  group('ayrıştırma', () {
    test('boş yok sayılır, kontrol karakterleri ayıklanır', () {
      expect(normalizeSharedText(null), isNull);
      expect(normalizeSharedText('  \n\t '), isNull);
      expect(
        normalizeSharedText(' kahve\u0000 45\r\nsu 500 '),
        'kahve 45\nsu 500',
      );
    });

    test('uzunluk 4000 karakterle sınırlanır', () {
      expect(normalizeSharedText('a' * 9000)!.length, kSharedCaptureMaxChars);
    });

    test('URL tespiti: yalnız tek başına http(s) adresi', () {
      expect(isSharedUrlOnly('https://example.com/a?b=1'), isTrue);
      expect(isSharedUrlOnly('kahve https://example.com'), isFalse);
      expect(isSharedUrlOnly('ftp://example.com'), isFalse);
      expect(isSharedUrlOnly('not bir metin'), isFalse);
    });
  });

  group('kuyruk ve köprü', () {
    test('sıra korunur, boş eklenmez, tek seferlik tüketim', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(sharedCaptureInboxProvider.notifier);
      expect(n.receive(''), isFalse);
      expect(n.receive('bir'), isTrue);
      expect(n.receive('iki'), isTrue);
      expect(n.consume(), 'bir');
      expect(n.consume(), 'iki');
      expect(n.consume(), isNull);
      expect(n.pending, isFalse);
    });

    test('soğuk başlangıç + çalışırken paylaşım kuyruğa düşer', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final inbox = c.read(sharedCaptureInboxProvider.notifier);
      final bridge = _FakeBridge('soğuk https://example.com');
      var received = 0;
      final detach = await attachSharedCapture(
        bridge,
        inbox,
        onReceived: () => received++,
      );
      expect(bridge.takes, 1);
      expect(c.read(sharedCaptureInboxProvider), ['soğuk https://example.com']);
      bridge.controller.add('sıcak');
      bridge.controller.add('   ');
      await Future<void>.delayed(Duration.zero);
      expect(c.read(sharedCaptureInboxProvider), [
        'soğuk https://example.com',
        'sıcak',
      ]);
      expect(received, 2);
      detach();
    });
  });

  group('kayıt çubuğu', () {
    testWidgets('paylaşım taslak olur; onay sayfası kendiliğinden açılmaz', (
      tester,
    ) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(_harness(c));
      c
          .read(sharedCaptureInboxProvider.notifier)
          .receive('kahve 45 tl\nsu 500');
      await tester.pump();
      await tester.pump();
      expect(_field(tester), 'kahve 45 tl su 500');
      expect(c.read(sharedCaptureInboxProvider), isEmpty);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('mevcut taslak korunur, paylaşım eklenir', (tester) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(_harness(c));
      await tester.enterText(find.byType(TextField), 'su 250');
      c
          .read(sharedCaptureInboxProvider.notifier)
          .receive('https://example.com');
      await tester.pump();
      await tester.pump();
      expect(_field(tester), 'su 250, https://example.com');
    });

    testWidgets('kilitliyken tüketilmez, açılınca tüketilir', (tester) async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(sharedCaptureInboxProvider.notifier).receive('kilit arkası');
      await tester.pumpWidget(_harness(c, tickers: false));
      await tester.pump();
      await tester.pump();
      expect(_field(tester), isEmpty);
      expect(c.read(sharedCaptureInboxProvider), ['kilit arkası']);

      await tester.pumpWidget(_harness(c));
      await tester.pump();
      await tester.pump();
      expect(_field(tester), 'kilit arkası');
      expect(c.read(sharedCaptureInboxProvider), isEmpty);
    });
  });

  group('gizlilik / native', () {
    test('alıcı dosyası ağ/AI içe aktarmaz', () {
      final src = File(
        'lib/features/today/domain/shared_capture_inbox.dart',
      ).readAsStringSync();
      final imports = RegExp(
        r"import '([^']+)'",
      ).allMatches(src).map((m) => m[1]!).toList();
      expect(imports, [
        'dart:async',
        'package:flutter/services.dart',
        'package:flutter_riverpod/flutter_riverpod.dart',
        // LIFE-UI-09c: yalnız yerel silme sinyali (ağ/AI değil).
        'package:lifeos/core/storage/backup_lifecycle.dart',
      ]);
    });

    test('Android: yalnız text/plain ACTION_SEND; görsel/çoklu yok', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains('android.intent.action.SEND"'));
      expect(manifest, contains('android:mimeType="text/plain"'));
      expect(manifest, isNot(contains('SEND_MULTIPLE')));
      expect(manifest, isNot(contains('image/')));
      final kotlin = File(
        'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/MainActivity.kt',
      ).readAsStringSync();
      expect(kotlin, contains('"lifeos.share"'));
      expect(kotlin, contains('onNewIntent'));
      expect(kotlin, contains('"takeInitial"'));
    });

    test('pubspec: paylaşım paketi yok', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, isNot(contains('receive_sharing_intent')));
      expect(pubspec, isNot(contains('share_handler')));
    });
  });
}
