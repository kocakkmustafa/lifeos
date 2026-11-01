// UNRUN candidate for test/features/privacy/boundary_theme_regression_test.dart.
// Requires boundary-theme-candidate.patch; no SDK execution is claimed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/private_data_boundary.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  for (final selected in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets(
      'erasure shell retains ${selected.name}, high contrast and private detach across provider reset',
      (tester) async {
        AccountErasureUi.resetForTesting();
        addTearDown(AccountErasureUi.resetForTesting);
        final oppositeOs = selected == ThemeMode.dark
            ? Brightness.light
            : Brightness.dark;
        var incomingMode = selected;
        Widget tree() => MediaQuery(
          data: MediaQueryData(
            platformBrightness: oppositeOs,
            highContrast: true,
            disableAnimations: true,
          ),
          child: PrivateDataBoundary(
            themeMode: incomingMode,
            child: const Text(
              'private-draft',
              textDirection: TextDirection.ltr,
            ),
          ),
        );
        await tester.pumpWidget(tree());
        expect(find.text('private-draft'), findsOneWidget);
        final expected = selected == ThemeMode.dark
            ? Brightness.dark
            : Brightness.light;
        for (final phase in [
          const AccountErasureUiState(busy: true, generation: 1),
          const AccountErasureUiState(failed: true, generation: 1),
          const AccountErasureUiState(
            remoteDeletionUnconfirmed: true,
            generation: 1,
          ),
        ]) {
          AccountErasureUi.state.value = phase;
          await tester.pump();
          // Simulate provider invalidation after private storage is removed.
          incomingMode = ThemeMode.system;
          await tester.pumpWidget(tree());
          await tester.pump();
          expect(find.text('private-draft'), findsNothing);
          final scaffold = tester.element(find.byType(Scaffold));
          expect(Theme.of(scaffold).brightness, expected);
          expect(LifePalette.of(scaffold).highContrast, isTrue);
          expect(
            tester
                .widget<MaterialApp>(find.byType(MaterialApp))
                .themeAnimationDuration,
            Duration.zero,
          );
          expect(tester.takeException(), isNull);
        }
        AccountErasureUi.state.value = const AccountErasureUiState(
          generation: 1,
        );
        await tester.pump();
        expect(find.text('private-draft'), findsOneWidget);
        // Existing erasure tests must additionally retain closeForErasure's
        // frame acknowledgement, provider invalidation and no-private-paint.
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
