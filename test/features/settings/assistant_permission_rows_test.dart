// L2-164 — the two assistant permissions: stored per owner, both off until
// turned on, each its own switch in Settings.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/assistant_permission_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';
import 'package:lifeos/features/settings/assistant_permission_rows.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late Map<String, Map<String, dynamic>> meta;
  late AssistantPermissionStore store;

  setUp(() {
    meta = {};
    store = AssistantPermissionStore(
      read: ({String? scope}) => {...?meta[scope]},
      write: (data, {String? scope}) async {
        (meta[scope!] ??= {}).addAll(data);
      },
      isOpen: () => true,
    );
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() => ScopeService.setCurrentUserId(null));

  group('store', () {
    test('absent, unreadable, a non-bool or a closed box mean off', () {
      expect(store.allowed(AssistantPermission.save, scope: 's'), isFalse);
      meta['s'] = {assistantSaveKey: 'yes'};
      expect(store.allowed(AssistantPermission.save, scope: 's'), isFalse);
      final broken = AssistantPermissionStore(
        read: ({String? scope}) => throw StateError('x'),
        isOpen: () => true,
      );
      expect(broken.allowed(AssistantPermission.save, scope: 's'), isFalse);
      final closed = AssistantPermissionStore(
        read: ({String? scope}) => {assistantSaveKey: true},
        isOpen: () => false,
      );
      expect(closed.allowed(AssistantPermission.save, scope: 's'), isFalse);
      expect(
        () => closed.set(AssistantPermission.save, true, scope: 's'),
        throwsStateError,
      );
    });

    test('two keys, per scope', () async {
      await store.set(AssistantPermission.save, true, scope: 'a');
      expect(store.allowed(AssistantPermission.save, scope: 'a'), isTrue);
      expect(store.allowed(AssistantPermission.memory, scope: 'a'), isFalse);
      expect(store.allowed(AssistantPermission.save, scope: 'b'), isFalse);
      expect(meta['a'], {assistantSaveKey: true});
      expect(AssistantPermission.memory.key, assistantMemoryKey);
      expect(assistantSaveKey, isNot(assistantMemoryKey));
    });
  });

  Widget app() => ProviderScope(
    overrides: [assistantPermissionStoreProvider.overrideWithValue(store)],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Column(
          children: [
            AssistantPermissionRow(permission: AssistantPermission.save),
            AssistantPermissionRow(permission: AssistantPermission.memory),
          ],
        ),
      ),
    ),
  );

  List<bool> values(WidgetTester t) => [
    for (final s in t.widgetList<SwitchListTile>(find.byType(SwitchListTile)))
      s.value,
  ];

  testWidgets('both rows start off; each switch stores only its own key '
      'for the signed-in owner', (t) async {
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(values(t), [false, false]);
    await t.tap(find.byType(SwitchListTile).last);
    await t.pumpAndSettle();
    expect(values(t), [false, true]);
    final scope = ScopeService.currentScope();
    expect(store.allowed(AssistantPermission.memory, scope: scope), isTrue);
    expect(store.allowed(AssistantPermission.save, scope: scope), isFalse);
  });

  testWidgets('an account change shows the next owner\'s choice', (t) async {
    await store.set(
      AssistantPermission.save,
      true,
      scope: ScopeService.currentScope(),
    );
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(values(t), [true, false]);
    ScopeService.setCurrentUserId('user-b');
    await t.pumpAndSettle();
    expect(values(t), [false, false]);
  });

  test('Settings shows the rows only while the switch is on', () {
    expect(showAssistantPermissions, isFalse);
  });
}
