import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/diagnostics/support_summary.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/diagnostics/presentation/support_summary_controller.dart';

SupportSummaryFields _fields() => SupportSummaryFields.fromMetadata(
  appMeta: {'appVersion': '1.6.1', 'buildNumber': '27', 'schemaVersion': 9},
  scopedMeta: {'syncEnabled': true, 'syncStatus': 'success'},
);

/// Gerçek denetleyici; kopyalama [gate] ile bekletilir.
SupportSummaryController _controller(Completer<void> gate, List<String> out) =>
    SupportSummaryController(
      read: _fields,
      osFamily: () => SupportOsFamily.ios,
      now: () => DateTime.utc(2026, 12, 13),
      copy: (text) async {
        await gate.future;
        out.add(text);
      },
    );

void main() {
  setUp(() => ScopeService.setCurrentUserId('A'));
  tearDown(() => ScopeService.setCurrentUserId(null));

  test('kapsam kimlik + nesil taşır; oturum yoksa guest', () {
    ScopeService.setCurrentUserId(null);
    expect(AccountScope.current().isGuest, isTrue);
    ScopeService.setCurrentUserId('A');
    final a1 = AccountScope.current();
    expect(a1.id, 'A');
    ScopeService.setCurrentUserId('B');
    ScopeService.setCurrentUserId('A');
    final a2 = AccountScope.current();
    expect(a2.id, a1.id);
    expect(a2, isNot(a1)); // A->B->A: kimlik eşit, nesil farklı
  });

  test('oturum değişince kapsama bağlı sağlayıcı yeniden kurulur', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var builds = 0;
    final dependent = Provider<String>((ref) {
      builds++;
      return ref.watch(accountScopeProvider).id;
    });
    final sub = container.listen(dependent, (_, _) {});
    addTearDown(sub.close);
    expect(container.read(dependent), 'A');
    ScopeService.setCurrentUserId('B');
    expect(container.read(dependent), 'B');
    expect(builds, 2);
  });

  test('kapsam await ÖNCESİ okunur (fetch başlarken kapsam A)', () async {
    final gate = Completer<void>();
    String? seenByFetch;
    var reads = 0;
    final future = runAccountScoped<int>(
      readScope: () {
        reads++;
        return AccountScope.current();
      },
      fetch: (scope) async {
        seenByFetch = scope.id;
        await gate.future;
        return 1;
      },
      write: (_, _) {},
    );
    expect(reads, 1); // fetch bitmeden, await'ten önce okundu
    expect(seenByFetch, 'A');
    ScopeService.setCurrentUserId('B'); // sonradan okunsaydı 'B' görünürdü
    gate.complete();
    expect(await future, isFalse);
    expect(reads, 2);
  });

  test('kapsam değişmediyse sonuç yazılır', () async {
    var written = '';
    final ok = await runAccountScoped<String>(
      fetch: (_) async => 'x',
      write: (scope, r) => written = '${scope.id}:$r',
    );
    expect(ok, isTrue);
    expect(written, 'A:x');
  });

  group('GERÇEK YOL: SupportSummaryController.copyPreview gecikmiş yanıt', () {
    Future<void> run(void Function() switchAccount) async {
      final gate = Completer<void>();
      final copied = <String>[];
      final c = _controller(gate, copied);
      addTearDown(c.dispose);
      expect(c.generatePreview(), isTrue);
      final pending = c.copyPreview(); // A başlatır, kopyalama bekler
      expect(c.state.isCopying, isTrue);
      switchAccount();
      gate.complete();
      expect(await pending, isNull); // eski sonuç atıldı
      // Yeni hesabın durumu A'nın önizlemesini İÇERMEZ ve meşgul değildir.
      expect(c.state.preview, isNull);
      expect(c.state.isCopying, isFalse);
    }

    test('A -> B', () => run(() => ScopeService.setCurrentUserId('B')));

    test('A -> B -> A (kimlik eşit, nesil farklı)', () {
      return run(() {
        ScopeService.setCurrentUserId('B');
        ScopeService.setCurrentUserId('A');
      });
    });

    test(
      'A -> çıkış (guest)',
      () => run(() => ScopeService.setCurrentUserId(null)),
    );

    test('hesap değişmediyse durum korunur ve kopya başarılı', () async {
      final gate = Completer<void>();
      final copied = <String>[];
      final c = _controller(gate, copied);
      addTearDown(c.dispose);
      c.generatePreview();
      final pending = c.copyPreview();
      gate.complete();
      expect(await pending, isTrue);
      expect(c.state.preview, isNotNull);
      expect(copied, hasLength(1));
    });
  });
}
