// LIFE-UI-05 Varlık-A: Yaşam merkezi ve Arama. Yaşam merkezi'nde giriş formu
// yok; arama kutusu ekranda kalır. Dürüstlük: yaşam merkezi kayıtları sohbetin
// yazdığı veriyle bağlı değil, bu yüzden "Sohbette sor".
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/lifecenter/presentation/screens/lifecenter_screen.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

final _date = DateTime(2026, 11, 18);

class _FakeRepo implements LifeCenterRepository {
  _FakeRepo(this.entries);
  final List<LifeCenterEntry> entries;

  @override
  List<LifeCenterEntry> listEntriesByDate(DateTime date) => entries;

  @override
  Future<void> ensureBoxOpen() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

AlignmentResult _result(int? score) => AlignmentResult(
  score: score,
  educationScore: 0.67,
  healthScore: 0.78,
  financeScore: 0.7,
  lifeCenterScore: 0.5,
  sleepScore: 0.82,
  suggestion: '',
  countedDomains: score == null ? 0 : 5,
);

void _expectMinFont(WidgetTester t) {
  for (final p in t.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    final size = p.text.style?.fontSize;
    if (size != null && p.text.toPlainText().trim().isNotEmpty) {
      expect(size, greaterThanOrEqualTo(12), reason: p.text.toPlainText());
    }
  }
}

Widget _app(
  Widget home,
  List<Override> overrides, {
  String language = 'tr',
  double scale = 1,
  Brightness brightness = Brightness.light,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('chat-page')),
      ),
    ],
  );
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      routerConfig: router,
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAppTheme(brightness: brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
    ),
  );
}

List<Override> _lifeCenterOverrides(
  int? score,
  List<LifeCenterEntry> entries,
) => [
  lifeCenterDateProvider.overrideWith((ref) => _date),
  alignmentScoreProvider(_date).overrideWithValue(_result(score)),
  lifeCenterEntriesProvider(
    _date,
  ).overrideWith((ref) => LifeCenterEntriesNotifier(_FakeRepo(entries), _date)),
];

void main() {
  void setView(WidgetTester t, {double w = 390}) {
    t.view.physicalSize = Size(w, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('Yaşam merkezi: kahraman, alanlar, form yok, Sohbette sor', (
    t,
  ) async {
    setView(t);
    await t.pumpWidget(
      _app(const LifeCenterScreen(), _lifeCenterOverrides(72, [])),
    );
    await t.pumpAndSettle();
    expect(find.text('72'), findsOneWidget);
    expect(find.text('72 / 100'), findsOneWidget);
    expect(find.text('%78'), findsOneWidget);
    expect(find.text('Bugün için kayıt yok.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.text('Sohbette sor'), findsOneWidget);
    expect(find.text('Sohbette ekle'), findsNothing);
    expect(find.text('Kayıt ekle'), findsNothing);
    _expectMinFont(t);
    await t.tap(find.byKey(const ValueKey('life-chat-link')));
    await t.pumpAndSettle();
    expect(find.text('chat-page'), findsOneWidget);
  });

  testWidgets('Yaşam merkezi: veri yok → tire, eski kayıt satırı okunur', (
    t,
  ) async {
    setView(t);
    await t.pumpWidget(
      _app(
        const LifeCenterScreen(),
        _lifeCenterOverrides(null, [
          LifeCenterEntry(
            date: _date,
            text: 'İki saat sınav çalıştım',
            category: 'learning',
            createdAt: DateTime(2026, 11, 18, 15, 10),
          ),
        ]),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('—'), findsOneWidget);
    expect(find.text('İki saat sınav çalıştım'), findsOneWidget);
    expect(find.text('15:10'), findsOneWidget);
  });

  for (final language in ['tr', 'en']) {
    for (final scale in [1.0, 2.0]) {
      for (final brightness in Brightness.values) {
        testWidgets('Yaşam merkezi taşmaz $language x$scale $brightness', (
          t,
        ) async {
          setView(t, w: 320);
          await t.pumpWidget(
            _app(
              const LifeCenterScreen(),
              _lifeCenterOverrides(72, [
                LifeCenterEntry(
                  date: _date,
                  text:
                      'Uzun vadeli hedefim için bugün çok uzun bir not yazdım '
                      've ayrıntıları ekledim',
                  category: 'career',
                  createdAt: DateTime(2026, 11, 18, 9, 5),
                ),
              ]),
              language: language,
              scale: scale,
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          _expectMinFont(t);
        });
      }
    }
  }

  testWidgets('Arama: arama kutusu kalır, ipucu ve form dışı öğe yok', (
    t,
  ) async {
    setView(t);
    await t.pumpWidget(
      _app(const SearchScreen(), [
        searchDataProvider.overrideWith(
          (ref) async => const SearchData(categories: [], entries: []),
        ),
      ]),
    );
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Sohbette ekle'), findsNothing);
    expect(find.text('Sohbette değiştir'), findsNothing);
    expect(find.byType(FilterChip), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    _expectMinFont(t);
    expect(t.takeException(), isNull);
  });
}
