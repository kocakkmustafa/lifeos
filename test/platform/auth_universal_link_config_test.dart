// LIFE-239 dilim 1: platform yapılandırması ile Dart sabitleri kaymasın.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/auth/auth_link.dart';

void main() {
  // Yorumlar atlanır: yalnız gerçek etiketler sınanır.
  String etiketler(String yol) => File(
    yol,
  ).readAsStringSync().replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

  final filters = RegExp(
    r'<intent-filter\b([^>]*)>(.*?)</intent-filter>',
    dotAll: true,
  ).allMatches(etiketler('android/app/src/main/AndroidManifest.xml')).toList();

  // iOS yetkisi L2-119'dur: App ID'de Associated Domains yeteneği açılmadan
  // eklenen satır imzalı derlemeyi bozar. O iş bu beklentiyi
  // `applinks:$kAuthLinkHost` ile değiştirir.
  test('iOS: applinks yetkisi henüz yok (L2-119)', () {
    final entitlements = etiketler('ios/Runner/Runner.entitlements');
    expect(entitlements, isNot(contains('associated-domains')));
    expect(entitlements, isNot(contains('applinks:')));
  });

  test('Android: autoVerify https App Link süzgeci tek <data> ile', () {
    final f = filters.where((m) => m.group(2)!.contains(kAuthLinkHost));
    expect(f, hasLength(1));
    expect(f.single.group(1), contains('android:autoVerify="true"'));
    final body = f.single.group(2)!;
    expect(body, contains('android.intent.action.VIEW'));
    expect(body, contains('android.intent.category.DEFAULT'));
    expect(body, contains('android.intent.category.BROWSABLE'));

    // Android aynı süzgeçteki <data> özniteliklerini çaprazlar; bu yüzden tek
    // öğe olmalı ve üç öznitelik onun üzerinde durmalıdır.
    final data = RegExp(r'<data\b([^>]*)/>').allMatches(body).toList();
    expect(data, hasLength(1));
    final attributes = {
      for (final a in RegExp(
        r'(android:\w+)="([^"]*)"',
      ).allMatches(data.single.group(1)!))
        a.group(1): a.group(2),
    };
    expect(attributes, {
      'android:scheme': 'https',
      'android:host': kAuthLinkHost,
      'android:pathPrefix': kAuthLinkPathPrefix,
    });
  });

  test('Android: başka http(s) süzgeci yok', () {
    expect(
      filters.where((m) => m.group(2)!.contains('android:scheme="http')),
      hasLength(1),
    );
  });

  test(
    'Android: özel şema süzgeci hâlâ var (bugünkü e-postalar onu kullanır)',
    () {
      expect(
        filters.any(
          (m) => m.group(2)!.contains('android:scheme="io.supabase.lifeos"'),
        ),
        isTrue,
      );
    },
  );

  test('Android: yeniden verilen eski bağlantı Flutter okumadan silinir', () {
    final kod = File(
      'android/app/src/main/kotlin/com/mustafakaankocak/lifeos/MainActivity.kt',
    ).readAsStringSync();
    final sil = kod.indexOf('dropReplayedLink(savedInstanceState) //');
    expect(sil, greaterThan(0));
    expect(sil, lessThan(kod.indexOf('super.onCreate(savedInstanceState)')));
    // Bağlantının iki biçimi: https adresi ve sayfa düğmesinin şeması.
    expect(
      kod,
      contains('intent.data?.scheme in setOf("https", "$kAuthLinkAppScheme")'),
    );
  });

  test('Dart sabitleri tutarlı', () {
    expect(kAuthLinkConfirmPath.startsWith(kAuthLinkPathPrefix), isTrue);
  });
}
