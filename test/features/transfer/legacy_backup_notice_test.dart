// L2-026 · Eski açık yedekler kullanıcıya bildirilir: yedekleme ekranını hiç
// açmasa da, başka bir hesap silindikten sonra da. Karar kalan kişinindir;
// bildirim kendiliğinden hiçbir şeyi silmez.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/core/storage/legacy_backup_keep.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_card.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_notice.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/status_bar_style.dart';

/// Gerçek tarama ve silme, sahte belge klasöründe.
class _Folder implements LegacyBackupGateway {
  _Folder(this.documents);
  final Directory documents;

  @override
  Future<LegacyBackupSummary> scan() =>
      LegacyBackupCleanup.scan(documentsDir: documents);

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) =>
      LegacyBackupCleanup.deleteWithConsent(consent, documentsDir: documents);
}

/// Bekletmeyen sahte (ekran testleri).
class _Fake implements LegacyBackupGateway {
  _Fake({
    this.failDelete = false,
    this.failScan = false,
    this.unreadable,
    this.kept = false,
  });
  int count = 3;
  int scans = 0;
  final bool failDelete;
  final bool failScan;
  final String? unreadable;
  final bool kept;
  final consents = <bool>[];

  @override
  Future<LegacyBackupSummary> scan() async {
    scans++;
    if (failScan) throw const FileSystemException('synthetic', '/x/secret');
    return LegacyBackupSummary(
      fileCount: count,
      bytes: 10,
      unreadable: unreadable,
      keptSource: kept,
    );
  }

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {
    consents.add(consent.withOnlyCopy);
    if (failDelete) {
      count = 1; // bir kısmı silindi
      throw const FileSystemException('synthetic');
    }
    count = 0;
  }
}

class _Withdrawal extends PendingWithdrawalNoticeNotifier {
  @override
  PendingWithdrawalNotice build() => PendingWithdrawalNotice.permissionsClosed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('kime, ne zaman bildirilir', () {
    late Directory root;
    late File backup;
    late ProviderContainer container;

    Future<int> reported() async =>
        (await container.read(legacyBackupNoticeProvider.future)).fileCount;

    Future<void> keep([Duration ago = Duration.zero]) async {
      await HiveService.updateScopedMeta({
        LegacyBackupKeep.metaKey: DateTime.now()
            .subtract(ago)
            .millisecondsSinceEpoch,
      });
      container.invalidate(legacyBackupNoticeProvider);
    }

    setUp(() async {
      BackupLifecycle.debugResetForTesting();
      root = Directory.systemTemp.createTempSync('lifeos_l2_026_');
      final documents = Directory('${root.path}/documents');
      backup = File(
        '${documents.path}/lifeos_backups/export_a/'
        'lifeos_backup_20261101_101010.json',
      )..createSync(recursive: true);
      backup.writeAsStringSync('{"data":{}}');
      final support = Directory('${root.path}/support')..createSync();
      await HiveService.initForTesting(
        support.path,
        cipher: HiveAesCipher(List.generate(32, (i) => 200 - i)),
      );
      for (final scope in ['hesap-a', 'hesap-b']) {
        ScopeService.setCurrentUserId(scope);
        await HiveService.updateScopedMeta({'locale': 'tr'});
      }
      container = ProviderContainer(
        overrides: [
          legacyBackupGatewayProvider.overrideWithValue(_Folder(documents)),
        ],
      )..listen(legacyBackupNoticeProvider, (_, _) {});
    });

    tearDown(() async {
      container.dispose();
      ScopeService.setCurrentUserId(null);
      await Hive.close();
      root.deleteSync(recursive: true);
    });

    test('bulunan dosya bildirilir, dosyaya dokunulmaz', () async {
      expect(await reported(), 1);
      expect(backup.readAsStringSync(), '{"data":{}}');
    });

    test('"kalsın" yalnız kararı veren hesabı susturur', () async {
      await keep();
      expect(await reported(), 0);
      ScopeService.setCurrentUserId('hesap-a');
      expect(await reported(), 1);
      ScopeService.setCurrentUserId(null);
      expect(await reported(), 1);
      ScopeService.setCurrentUserId('hesap-b');
      expect(await reported(), 0);
      expect(backup.existsSync(), isTrue);
    });

    test('hesap silindi, dosyalar kaldı: "kalsın" demiş olan kalan kişiye '
        'yeniden sorulur', () async {
      await keep();
      expect(await reported(), 0);
      await BackupLifecycle.wipe(() => HiveService.clearScopeData('hesap-a'));
      expect(await reported(), 1);
      expect(backup.existsSync(), isTrue);
      // Yeni karar yeni durumla geçerlidir.
      await keep();
      expect(await reported(), 0);
    });

    test('ilk kaydını bu kararla açan misafir de sonraki silmede yeniden '
        'sorulur', () async {
      ScopeService.setCurrentUserId(null);
      await keep();
      expect(await reported(), 0);
      await BackupLifecycle.wipe(() => HiveService.clearScopeData('hesap-a'));
      expect(await reported(), 1);
    });

    test('karardan sonra yeni hesap geldi, eskisi silindi: hesap sayısı aynı '
        'olsa da yeniden sorulur', () async {
      await keep();
      ScopeService.setCurrentUserId('hesap-c');
      await HiveService.updateScopedMeta({'locale': 'tr'});
      ScopeService.setCurrentUserId('hesap-b');
      expect(await reported(), 0);
      await BackupLifecycle.wipe(() => HiveService.clearScopeData('hesap-a'));
      expect(await reported(), 1);
      expect(HiveService.readScopedMeta()['locale'], 'tr');
    });

    test('silinen hesabın hiç ayarı yoksa da yeniden sorulur', () async {
      await keep();
      await BackupLifecycle.wipe(() => HiveService.clearScopeData('hesap-x'));
      expect(await reported(), 1);
    });

    test('karar okunamıyorsa susulmaz, sorulur', () async {
      await keep();
      await Hive.close();
      container.invalidate(legacyBackupNoticeProvider);
      expect(await reported(), 1);
    });

    test('karar süresi dolunca ya da saat geri alınınca yeniden '
        'sorulur', () async {
      await keep(LegacyBackupKeep.period - const Duration(minutes: 1));
      expect(await reported(), 0);
      await keep(LegacyBackupKeep.period + const Duration(minutes: 1));
      expect(await reported(), 1);
      await keep(const Duration(days: -2));
      expect(await reported(), 1);
    });

    test('silme sürerken bildirim yok, bitince yeniden bakılır', () async {
      expect(await reported(), 1);
      await BackupLifecycle.wipe(() async {
        expect(await reported(), 0);
        backup.parent.parent.deleteSync(recursive: true);
      });
      expect(await reported(), 0);
    });
  });

  group('kabuk afişi', () {
    const banner = ValueKey('legacy-backup-banner');

    Widget app({
      required _Fake gateway,
      String at = '/today',
      bool withdrawal = false,
      String language = 'tr',
      Brightness brightness = Brightness.light,
    }) => ProviderScope(
      overrides: [
        legacyBackupGatewayProvider.overrideWithValue(gateway),
        if (withdrawal)
          pendingWithdrawalNoticeProvider.overrideWith(_Withdrawal.new),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: at,
          routes: [
            // Like the app's chat: a full screen route outside the shell.
            GoRoute(
              path: '/chat',
              builder: (_, _) => const Scaffold(body: Text('SOHBET')),
            ),
            ShellRoute(
              builder: (_, state, child) =>
                  AppShell(location: state.uri.path, child: child),
              routes: [
                GoRoute(
                  path: '/today',
                  builder: (_, _) => const Scaffold(body: Text('BUGUN')),
                ),
                GoRoute(
                  path: '/settings/backup',
                  builder: (_, _) => const Scaffold(body: LegacyBackupCard()),
                ),
              ],
            ),
          ],
        ),
        theme: buildAppTheme(brightness: brightness),
        builder: (_, child) => StatusBarBase(child: child!),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );

    testWidgets('dosya varsa her ekranda görünür, içeriği iter; dosya yoksa '
        'yoktur', (t) async {
      final gateway = _Fake();
      await t.pumpWidget(app(gateway: gateway));
      await t.pumpAndSettle();
      expect(find.byKey(banner), findsOneWidget);
      expect(
        t.getRect(find.byKey(banner)).bottom,
        lessThanOrEqualTo(t.getRect(find.text('BUGUN')).top + 1),
      );
      await t.pumpWidget(const SizedBox());
      gateway.count = 0;
      await t.pumpWidget(app(gateway: gateway));
      await t.pumpAndSettle();
      expect(find.byKey(banner), findsNothing);
    });

    testWidgets('"Göz at" kararın verildiği ekrana götürür; orada afiş yok, '
        'kart başkasının kaydı olabileceğini söyler', (t) async {
      await t.pumpWidget(app(gateway: _Fake()));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-banner-review')));
      await t.pumpAndSettle();
      expect(find.byKey(banner), findsNothing);
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsOneWidget);
      expect(find.textContaining('başka kişilerin'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('legacy-delete')));
      await t.pumpAndSettle();
      // Onay penceresi de söyler.
      expect(find.textContaining('başka kişilerin'), findsNWidgets(2));
    });

    testWidgets('bakılamazsa: afiş yok, hata günlüğe yazılır (yolsuz), '
        'kendiliğinden yinelenmez', (t) async {
      final gateway = _Fake(failScan: true);
      final log = AppHealthLogger();
      final container = ProviderContainer(
        overrides: [
          legacyBackupGatewayProvider.overrideWithValue(gateway),
          appHealthLoggerProvider.overrideWithValue(log),
        ],
      )..listen(legacyBackupNoticeProvider, (_, _) {});
      addTearDown(container.dispose);
      await t.pump(const Duration(minutes: 1));
      expect(container.read(legacyBackupNoticeProvider).value?.fileCount, 0);
      expect(gateway.scans, 1);
      expect(log.entries.single.error, contains('FileSystemException'));
      expect('${log.entries.single.toMap()}', isNot(contains('secret')));
    });

    testWidgets('klasör yarıda okunamadıysa: afiş en az sayıyla çıkar, hatanın '
        'türü günlüğe yazılır', (t) async {
      final log = AppHealthLogger();
      final container = ProviderContainer(
        overrides: [
          legacyBackupGatewayProvider.overrideWithValue(
            _Fake(unreadable: 'PathAccessException')..count = 1,
          ),
          appHealthLoggerProvider.overrideWithValue(log),
        ],
      )..listen(legacyBackupNoticeProvider, (_, _) {});
      addTearDown(container.dispose);
      await t.pump(const Duration(minutes: 1));
      expect(container.read(legacyBackupNoticeProvider).value?.fileCount, 1);
      expect(log.entries.single.error, contains('PathAccessException'));
    });

    testWidgets('tek kopya olabilecek kaynak afişte sayılır ve hata '
        'günlüğüne yazılır', (t) async {
      final log = AppHealthLogger();
      final container = ProviderContainer(
        overrides: [
          legacyBackupGatewayProvider.overrideWithValue(
            _Fake(kept: true)..count = 1,
          ),
          appHealthLoggerProvider.overrideWithValue(log),
        ],
      )..listen(legacyBackupNoticeProvider, (_, _) {});
      addTearDown(container.dispose);
      await t.pump(const Duration(minutes: 1));
      expect(container.read(legacyBackupNoticeProvider).value?.fileCount, 1);
      expect(log.entries.single.error, contains('NotProvenCopied'));
    });

    testWidgets('uygulamada olmayan kayıtlar olabilir: kart ve onay penceresi '
        'söyler, onay bunu kapsar', (t) async {
      for (final kept in [true, false]) {
        final gateway = _Fake(kept: kept);
        await t.pumpWidget(app(gateway: gateway));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('legacy-banner-review')));
        await t.pumpAndSettle();
        final card = find.byKey(const ValueKey('legacy-backup-card'));
        final l10n = AppLocalizations.of(t.element(card))!;
        final note = l10n.xferLegacyOnlyCopy;
        final hint = find.text(l10n.xferLegacyHint(l10n.xferFeatureName));
        expect(hint, kept ? findsNothing : findsOneWidget);
        expect(find.text(note), kept ? findsOneWidget : findsNothing);
        await t.tap(find.byKey(const ValueKey('legacy-delete')));
        await t.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.textContaining(note),
          ),
          kept ? findsOneWidget : findsNothing,
        );
        await t.tap(find.byKey(const ValueKey('legacy-confirm-delete')));
        await t.pumpAndSettle();
        expect(gateway.consents, [kept]);
        await t.pumpWidget(const SizedBox.shrink());
        await t.pumpAndSettle();
      }
    });

    testWidgets('silinince afiş de gider', (t) async {
      await t.pumpWidget(app(gateway: _Fake()));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-banner-review')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-delete')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-confirm-delete')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsNothing);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/today');
      await t.pumpAndSettle();
      expect(find.text('BUGUN'), findsOneWidget);
      expect(find.byKey(banner), findsNothing);
    });

    testWidgets('silinemezse söylenir ve kart kalan sayıyı gösterir', (
      t,
    ) async {
      await t.pumpWidget(
        app(gateway: _Fake(failDelete: true), at: '/settings/backup'),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-delete')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('legacy-confirm-delete')));
      await t.pumpAndSettle();
      final l10n = AppLocalizations.of(
        t.element(find.byType(LegacyBackupCard)),
      )!;
      expect(find.text(l10n.xferLegacyDeleteFailed), findsOneWidget);
      expect(find.text(l10n.xferLegacyBody(1)), findsOneWidget);
      // Afiş de eski sayıda kalmaz.
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/today');
      await t.pumpAndSettle();
      expect(find.text('${l10n.xferLegacyTitle}: 1'), findsOneWidget);
    });

    testWidgets('afişteki "Şimdilik kalsın" afişi kapatır, dosya kalır', (
      t,
    ) async {
      late Directory dir;
      await t.runAsync(() async {
        dir = Directory.systemTemp.createTempSync('lifeos_l2_026_keep_');
        await HiveService.initForTesting(
          dir.path,
          cipher: HiveAesCipher(List.generate(32, (i) => 200 - i)),
        );
      });
      final gateway = _Fake();
      await t.pumpWidget(app(gateway: gateway));
      await t.pumpAndSettle();
      await t.runAsync(() async {
        await t.tap(find.byKey(const ValueKey('legacy-banner-keep')));
        for (var i = 0; i < 200; i++) {
          if (HiveService.readScopedMeta().containsKey(
            LegacyBackupKeep.metaKey,
          )) {
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await t.pumpAndSettle();
      expect(find.byKey(banner), findsNothing);
      expect(gateway.count, 3);
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() async {
        await Hive.close();
        dir.deleteSync(recursive: true);
      });
    });

    testWidgets('izin afişi varken beklenir: aynı anda tek afiş', (t) async {
      await t.pumpWidget(app(gateway: _Fake(), withdrawal: true));
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('pending-withdrawal-banner')),
        findsOneWidget,
      );
      expect(find.byKey(banner), findsNothing);
    });

    for (final language in ['tr', 'de', 'fr']) {
      testWidgets('dar ekran, büyük yazı ($language): taşma yok, düğmeler '
          'görünür', (t) async {
        t.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(app(gateway: _Fake(), language: language));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        for (final button in ['legacy-banner-review', 'legacy-banner-keep']) {
          expect(find.byKey(ValueKey(button)).hitTestable(), findsOneWidget);
        }
        expect(find.text('BUGUN').hitTestable(), findsOneWidget);
      });
    }

    // L2-026 dönüşü: iPhone'da afiş durum çubuğunun üstünde dar bir şerit
    // olarak çizildi, iki yanı siyah kaldı, saat görünmedi. Afiş ekranın tam
    // genişliğini kaplar, yazısı durum çubuğunun altında başlar, durum
    // çubuğu simgeleri afişin renginde okunur.
    final phones = {
      // mantıksal boyut, üst pay, alt pay
      'çentikli iPhone': (const Size(430, 932), 59.0, 34.0),
      'Android telefon': (const Size(412, 915), 24.0, 0.0),
    };
    for (final MapEntry(key: phone, value: (size, top, bottom))
        in phones.entries) {
      for (final language in ['en', 'ar']) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('$phone, $language, yazı x$scale: tam genişlik, yazı '
              'durum çubuğunun altında, simgeler okunur', (t) async {
            t.view
              ..physicalSize = size * 3
              ..devicePixelRatio = 3
              ..padding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
            t.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(t.view.reset);
            addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
            await t.pumpWidget(app(gateway: _Fake(), language: language));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull);

            final rect = t.getRect(find.byKey(banner));
            expect(rect.left, 0);
            expect(rect.top, 0);
            expect(rect.width, size.width);

            final label = find.descendant(
              of: find.byKey(banner),
              matching: find.byType(Text),
            );
            expect(t.getRect(label.first).top, greaterThanOrEqualTo(top));
            for (final key in ['legacy-banner-review', 'legacy-banner-keep']) {
              expect(find.byKey(ValueKey(key)).hitTestable(), findsOneWidget);
            }
            // The start padding (16) is on the side where the text begins.
            if (language == 'ar') {
              expect(t.getRect(label.first).right, size.width - 16);
            } else {
              expect(t.getRect(label.first).left, 16);
            }

            final region = t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find
                  .ancestor(
                    of: find.byKey(banner),
                    matching: find.byType(
                      AnnotatedRegion<SystemUiOverlayStyle>,
                    ),
                  )
                  .first, // en yakın: afişin kendi bölgesi
            );
            final material = t.widget<Material>(find.byKey(banner));
            final dark =
                ThemeData.estimateBrightnessForColor(material.color!) ==
                Brightness.dark;
            // Koyu afişte açık simge (Android) ve koyu çubuk (iOS) beklenir.
            expect(
              region.value.statusBarIconBrightness,
              dark ? Brightness.light : Brightness.dark,
            );
            expect(
              region.value.statusBarBrightness,
              dark ? Brightness.dark : Brightness.light,
            );
            // Sayfanın içeriği afişin altında kalır.
            expect(
              t.getRect(find.text('BUGUN')).top,
              greaterThanOrEqualTo(rect.bottom),
            );
          });
        }
      }
    }
    // L2-026 dönüşü, ikinci tur: platforma giden biçim. Afiş varken simgeler
    // afişin renginde; afiş gidince (burada "Göz at" ile) kabuk zemininin
    // biçimi döner, eski biçim kalmaz. Gezinme çubuğuna dokunulmaz.
    for (final brightness in Brightness.values) {
      testWidgets('durum çubuğu biçimi afişle gelir, afişle gider '
          '($brightness)', (t) async {
        await t.pumpWidget(app(gateway: _Fake(), brightness: brightness));
        await t.pumpAndSettle();
        Brightness iconsOn(Color c) =>
            ThemeData.estimateBrightnessForColor(c) == Brightness.dark
            ? Brightness.light
            : Brightness.dark;
        final bannerColor = t.widget<Material>(find.byKey(banner)).color!;
        final page = Theme.of(
          t.element(find.text('BUGUN')),
        ).scaffoldBackgroundColor;
        // Aynı biçim olsaydı test bir şey ölçmezdi.
        expect(iconsOn(bannerColor), isNot(iconsOn(page)));
        await t.pump();
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          iconsOn(bannerColor),
        );
        expect(SystemChrome.latestStyle?.systemNavigationBarColor, isNull);
        await t.tap(find.byKey(const ValueKey('legacy-banner-review')));
        await t.pumpAndSettle();
        expect(find.byKey(banner), findsNothing);
        await t.pump();
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          iconsOn(page),
        );
      });

      testWidgets('a full screen route over the banner gets the page style '
          '($brightness)', (t) async {
        await t.pumpWidget(app(gateway: _Fake(), brightness: brightness));
        await t.pumpAndSettle();
        Brightness iconsOn(Color c) =>
            ThemeData.estimateBrightnessForColor(c) == Brightness.dark
            ? Brightness.light
            : Brightness.dark;
        final bannerColor = t.widget<Material>(find.byKey(banner)).color!;
        final page = Theme.of(
          t.element(find.text('BUGUN')),
        ).scaffoldBackgroundColor;
        expect(iconsOn(bannerColor), isNot(iconsOn(page)));
        await t.pump();
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          iconsOn(bannerColor),
        );
        GoRouter.of(t.element(find.text('BUGUN'))).push('/chat');
        await t.pumpAndSettle();
        expect(find.text('SOHBET'), findsOneWidget);
        await t.pump();
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          iconsOn(page),
        );
      });
    }
  });
}
