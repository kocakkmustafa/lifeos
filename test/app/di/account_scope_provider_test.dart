import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/services/auth_service.dart';

class _FakeAuth implements AuthService {
  _FakeAuth(this._current);
  AuthUser? _current;
  final _ctrl = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> get onAuthStateChange => _ctrl.stream;

  void switchTo(String? id) {
    _current = id == null ? null : AuthUser(id: id, email: '$id@x.test');
    _ctrl.add(_current);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  late _FakeAuth auth;
  late ProviderContainer container;

  setUp(() {
    auth = _FakeAuth(const AuthUser(id: 'A', email: 'a@x.test'));
    container = ProviderContainer(
      overrides: [authServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
  });

  test('ilk değer servisin o anki kullanıcısıdır; çıkış guest verir', () async {
    final sub = container.listen(accountScopeProvider, (_, _) {});
    addTearDown(sub.close);
    expect(container.read(accountScopeProvider), AccountScope.forUser('A'));
    auth.switchTo(null);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(accountScopeProvider).isGuest, isTrue);
  });

  test('oturum değişince kapsama bağlı sağlayıcı yeniden kurulur', () async {
    var builds = 0;
    final dependent = Provider<String>((ref) {
      builds++;
      return ref.watch(accountScopeProvider).id;
    });
    final sub = container.listen(dependent, (_, _) {});
    addTearDown(sub.close);
    expect(container.read(dependent), 'A');
    auth.switchTo('B');
    await Future<void>.delayed(Duration.zero);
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
        return container.read(accountScopeProvider);
      },
      fetch: (scope) async {
        seenByFetch = scope.id;
        await gate.future;
        return 1;
      },
      write: (_, _) async {},
    );
    // fetch henüz bitmedi; kapsam bir kez okunmuş olmalı (await'ten önce).
    expect(reads, 1);
    expect(seenByFetch, 'A');
    gate.complete();
    await future;
    expect(reads, 2);
  });

  test(
    'gecikmiş yanıt: A isteği, oturum B, A yanıtı B durumuna/depoya yazılmaz',
    () async {
      final gate = Completer<List<String>>();
      final store = <String, List<String>>{};
      final state = <String>[];

      final sub = container.listen(accountScopeProvider, (_, _) {});
      addTearDown(sub.close);

      final pending = runAccountScoped<List<String>>(
        readScope: () => container.read(accountScopeProvider),
        fetch: (_) => gate.future,
        write: (scope, data) async {
          store[scope.id] = data;
          state
            ..clear()
            ..addAll(data);
        },
      );

      auth.switchTo('B');
      await Future<void>.delayed(Duration.zero);
      expect(container.read(accountScopeProvider).id, 'B');

      gate.complete(['A-verisi']);
      expect(await pending, isFalse);
      expect(state, isEmpty);
      expect(store, isEmpty);
    },
  );

  test('kapsam değişmediyse sonuç yazılır', () async {
    var written = '';
    final ok = await runAccountScoped<String>(
      readScope: () => container.read(accountScopeProvider),
      fetch: (_) async => 'x',
      write: (scope, r) async => written = '${scope.id}:$r',
    );
    expect(ok, isTrue);
    expect(written, 'A:x');
  });
}
