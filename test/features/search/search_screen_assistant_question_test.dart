// L2-164 — the search screen takes a question the assistant handed over for
// this owner into its field and its query, once; a normal open is as before.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/search/presentation/assistant_question.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => ScopeService.setCurrentUserId('user-a'));
  tearDown(() => ScopeService.setCurrentUserId(null));

  Future<ProviderContainer> open(WidgetTester t, {String? handed}) async {
    final c = ProviderContainer(
      overrides: [
        searchDataProvider.overrideWith(
          (ref) async => const SearchData(categories: [], entries: []),
        ),
      ],
    );
    addTearDown(c.dispose);
    if (handed != null) {
      c.read(assistantQuestionProvider.notifier).hand(handed);
    }
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SearchScreen(recordSearch: false),
        ),
      ),
    );
    await t.pumpAndSettle();
    return c;
  }

  String field(WidgetTester t) =>
      t.widget<TextField>(find.byType(TextField).first).controller!.text;

  testWidgets('a handed question stands in the field and is searched', (
    t,
  ) async {
    final c = await open(t, handed: 'coffee');
    expect(field(t), 'coffee');
    expect(c.read(searchQueryProvider), 'coffee');
    expect(c.read(assistantQuestionProvider), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a normal open starts empty', (t) async {
    final c = await open(t);
    expect(field(t), '');
    expect(c.read(searchQueryProvider), '');
    await t.pumpWidget(const SizedBox());
  });
}
