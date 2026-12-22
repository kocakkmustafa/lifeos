// LIFE-239 dilim 1: /lifeos/auth/... bağlantıları hata sayfasına düşmez;
// yabancı alan adı ve yol hileleri uygulama içi bir ekrana ulaşamaz. İşletim
// sistemi yönlendiriciye TAM adresi (şema + host) verir, bu yüzden ikisi de
// sınanır.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Future<RouteMatchList> _coz(WidgetTester t, GoRouter r, String yol) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  return r.routeInformationParser.parseRouteInformationWithDependencies(
    RouteInformation(uri: Uri.parse(yol)),
    ctx,
  );
}

void main() {
  for (final yol in const [
    '/lifeos/auth/confirm?token_hash=GIZLI&type=signup',
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=GIZLI&type=signup',
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=GIZLI&type=recovery',
    'https://LINKS.YULALAB.COM/lifeos/auth/confirm?token_hash=GIZLI&type=signup',
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=%FFGIZLI',
    'io.supabase.lifeos://login-callback?token_hash=GIZLI&type=signup',
    '/lifeos/auth/bilinmeyen',
    '/lifeos/auth/confirm',
  ]) {
    for (final nehir in [false, true]) {
      testWidgets('$yol (nehir=$nehir) bağlantı ekranına jetonsuz gider', (
        t,
      ) async {
        final kutu = AuthLinkInbox();
        final r = buildAppRouter(nehirEnabled: nehir, linkInbox: kutu);
        addTearDown(r.dispose);
        final m = await _coz(t, r, yol);
        expect(m.isError, isFalse);
        expect(m.uri.toString(), kAuthLinkOpenPath);
        // Jeton yalnız kutuda ve yalnız adres tam bizimse; geri kalanı bozuk.
        final gecerli = !yol.startsWith('/') && !yol.contains('%FF');
        expect(kutu.take()!.link?.tokenHash, gecerli ? 'GIZLI' : null);
      });
    }
  }

  for (final url in const [
    'https://evil.com/lifeos/auth/confirm?token_hash=GIZLI&type=signup',
    'https://evil.com/lifeos/auth/confirm#access_token=GIZLI',
    'https://links.yulalab.com./lifeos/auth/confirm?token_hash=GIZLI',
    'https://links.yulalab.com.evil.com/lifeos/auth/confirm?token_hash=GIZLI',
    'http://links.yulalab.com/lifeos/auth/confirm?token_hash=GIZLI',
    'https://links.yulalab.com//lifeos/auth/confirm?token_hash=GIZLI',
    'https://links.yulalab.com/lifeos/auth/../x?token_hash=GIZLI',
    'https://links.yulalab.com/lifeos/auth/../../settings?token_hash=GIZLI',
    'https://links.yulalab.com/lifeos/auth/%2e%2e/%2e%2e/home?token_hash=GIZLI',
  ]) {
    testWidgets('$url reddedilir, jeton taşınmaz', (t) async {
      final kutu = AuthLinkInbox();
      final r = buildAppRouter(linkInbox: kutu);
      addTearDown(r.dispose);
      final m = await _coz(t, r, url);
      expect(kutu.hasWaiting, isFalse);
      // Kayıtlı rota: eşleşme hatası olsaydı go_router gelen adresi (jetonla)
      // kendi durumunda tutardı.
      expect(m.isError, isFalse);
      expect(m.uri.toString(), kAuthLinkRefusedPath);
    });
  }

  testWidgets('ret ekranı iç yolu yazmaz, boş geri oku göstermez', (t) async {
    final r = buildAppRouter();
    addTearDown(r.dispose);
    r.go('https://evil.com/lifeos/auth/confirm?token_hash=GIZLI');
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('tr'),
          routerConfig: r,
        ),
      ),
    );
    await t.pump();
    expect(r.routeInformationProvider.value.uri.path, kAuthLinkRefusedPath);
    // L2-118: açık ileti ve yeni e-posta yolu.
    expect(find.text('Bu bağlantı çalışmadı'), findsOneWidget);
    expect(find.textContaining("LifeOS'a ait değil"), findsOneWidget);
    expect(find.text('Yeni onay e-postası gönder'), findsOneWidget);
    expect(find.text('Yeni sıfırlama e-postası gönder'), findsOneWidget);
    expect(find.textContaining('link-refused'), findsNothing);
    expect(find.textContaining('GIZLI'), findsNothing);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    expect(find.text('Ana sayfaya dön'), findsOneWidget);

    // Karşı örnek: dönülecek sayfa varken ok görünür, bilinmeyen yol yazılır.
    unawaited(r.push('/olmayan-yol?token_hash=GIZLI'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    expect(find.textContaining('/olmayan-yol'), findsOneWidget);
    expect(find.textContaining('GIZLI'), findsNothing);
  });

  testWidgets('benzer ama farklı yol hâlâ hata (kapsam sızmaz)', (t) async {
    final r = buildAppRouter();
    addTearDown(r.dispose);
    final m = await _coz(t, r, '/lifeos/authx/confirm');
    expect(m.isError, isTrue);
  });

  testWidgets('özel şema dönüşü bugünkü gibi köke gider', (t) async {
    final r = buildAppRouter();
    addTearDown(r.dispose);
    final m = await _coz(t, r, 'io.supabase.lifeos://reset-password');
    expect(m.isError, isFalse);
    expect(m.uri.path, '/home');
  });
}
