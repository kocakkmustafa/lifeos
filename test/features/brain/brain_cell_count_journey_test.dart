import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_setup_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  testWidgets('settings count follows setup and deletion in one app session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = InMemoryBrainRepository();
    final router = GoRouter(
      initialLocation: '/brain/settings',
      routes: [
        GoRoute(
          path: '/brain/settings',
          builder: (_, _) => const BrainSettingsScreen(),
        ),
        GoRoute(
          path: '/brain/setup',
          builder: (_, _) => const BrainSetupScreen(),
        ),
        GoRoute(
          path: '/today',
          builder: (_, _) => const Scaffold(body: Text('TODAY_FIXTURE')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          brainStoreProvider.overrideWithValue(
            BrainStore.memory(repository: repo),
          ),
          localAiServiceProvider.overrideWithValue(const LocalAiServiceStub()),
          // UI fixture only: no native encryption or real model claim.
          brainStorageModeProvider.overrideWithValue(
            BrainStorageMode.encrypted,
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('henüz bilgi hücresi yok'), findsOneWidget);

    // Keep the same ProviderScope/repository while visiting the real setup UI.
    router.go('/brain/setup');
    await tester.pumpAndSettle();
    final currentSelf = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.minLines == 3,
    );
    await tester.enterText(currentSelf.first, 'SYNTHETIC_ACCEPTANCE_20261016');
    await tester.tap(find.widgetWithText(LifeButton, 'Beynimi oluştur'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final count = await repo.cellCount();
    expect(count, greaterThan(0));
    final syntheticCell = (await repo.queryCells()).singleWhere(
      (cell) => cell.label == 'SYNTHETIC_ACCEPTANCE_20261016',
    );
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();
    expect(find.text('TODAY_FIXTURE'), findsOneWidget);

    router.go('/brain/settings');
    await tester.pumpAndSettle();
    expect(find.textContaining('$count bilgi hücresi'), findsOneWidget);
    expect(find.textContaining('henüz bilgi hücresi yok'), findsNothing);

    // Any writer can change the repository while settings is closed.
    router.go('/today');
    await tester.pumpAndSettle();
    await repo.removeCell(syntheticCell.id);
    router.go('/brain/settings');
    await tester.pumpAndSettle();
    expect(find.textContaining('${count - 1} bilgi hücresi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
