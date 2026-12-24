import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/cycle_sync.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// [fetchMenstruationDays] için sabit gün listesi döndüren sahte platform
/// servisi. Diğer tüm metodlar [HealthPlatformServiceStub]'dan miras alınır —
/// yalnız döngü-senkronu akışının dokunduğu iki metod override edilir.
class _FakeMenstruationHealth extends HealthPlatformServiceStub {
  _FakeMenstruationHealth(this._days, {this.permissionGranted = true});

  final List<DateTime> _days;
  final bool permissionGranted;

  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async => _days;

  @override
  Future<bool> requestMenstruationPermission() async => permissionGranted;
}

Widget _harness(Override override) => ProviderScope(
  overrides: [override],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: CycleSection(),
      ),
    ),
  ),
);

void main() {
  group('servis-katmanı akışı (fake HealthPlatformService)', () {
    test(
      'izin ver → günleri çek → son dönem başlangıcı doğru çıkarılır',
      () async {
        final _FakeMenstruationHealth fake = _FakeMenstruationHealth(<DateTime>[
          DateTime(2026, 7, 10),
          DateTime(2026, 7, 11),
          DateTime(2026, 7, 12),
        ]);

        expect(await fake.requestMenstruationPermission(), isTrue);

        final List<DateTime> days = await fake.fetchMenstruationDays(
          DateTime(2026, 4, 1),
          DateTime(2026, 7, 20),
        );
        expect(latestPeriodStart(days), DateTime(2026, 7, 10));
      },
    );

    test('sağlık verisinde kayıt yok → latestPeriodStart null', () async {
      final _FakeMenstruationHealth fake = _FakeMenstruationHealth(
        const <DateTime>[],
      );
      final List<DateTime> days = await fake.fetchMenstruationDays(
        DateTime(2026, 4, 1),
        DateTime(2026, 7, 20),
      );
      expect(latestPeriodStart(days), isNull);
    });

    test(
      'izin reddedilirse gün sorgusu hiç yapılmaz akışı doğru sinyaller',
      () async {
        final _FakeMenstruationHealth fake = _FakeMenstruationHealth(<DateTime>[
          DateTime(2026, 7, 10),
        ], permissionGranted: false);
        expect(await fake.requestMenstruationPermission(), isFalse);
      },
    );
  });

  group('senkron satırı görünürlüğü (widget)', () {
    testWidgets('profil var → senkron satırı (ikonu) görünür', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          cycleProfileProvider.overrideWith(
            (ref) async => CycleProfile(
              cycleLength: 28,
              lastPeriodStart: DateTime.now().subtract(const Duration(days: 2)),
              regularity: 'düzenli',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CycleStatusCard), findsOneWidget);
      expect(find.byIcon(Icons.sync), findsOneWidget);
    });

    testWidgets('opt-in yok + kapı kapalı → senkron satırı görünmez', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _harness(cycleProfileProvider.overrideWith((ref) async => null)),
      );
      await tester.pump();

      expect(find.byType(CycleStatusCard), findsNothing);
      expect(find.byIcon(Icons.sync), findsNothing);
    });
  });
}
