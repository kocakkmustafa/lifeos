// LIFE-239 dilim 1: platform yapılandırması ile Dart sabitleri kaymasın.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/auth/auth_link.dart';

void main() {
  final entitlements = File(
    'ios/Runner/Runner.entitlements',
  ).readAsStringSync();
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('iOS: tek applinks satırı ve host Dart sabitiyle aynı', () {
    final key = RegExp(
      r'<key>com\.apple\.developer\.associated-domains</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).allMatches(entitlements).toList();
    expect(key, hasLength(1));
    final strings = RegExp(
      r'<string>(.*?)</string>',
    ).allMatches(key.single.group(1)!).map((m) => m.group(1)).toList();
    expect(strings, ['applinks:$kAuthLinkHost']);
  });

  // Yorumlar atlanır: yalnız gerçek etiketler sınanır.
  final xml = manifest.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
  final filters = RegExp(
    r'<intent-filter\b([^>]*)>(.*?)</intent-filter>',
    dotAll: true,
  ).allMatches(xml).toList();

  test('Android: autoVerify https App Link süzgeci host/yol ile', () {
    final f = filters.where(
      (m) => m.group(2)!.contains('android:host="$kAuthLinkHost"'),
    );
    expect(f, hasLength(1));
    final m = f.single;
    expect(m.group(1), contains('android:autoVerify="true"'));
    final body = m.group(2)!;
    expect(body, contains('android.intent.action.VIEW'));
    expect(body, contains('android.intent.category.DEFAULT'));
    expect(body, contains('android.intent.category.BROWSABLE'));
    expect(body, contains('android:scheme="https"'));
    expect(body, contains('android:pathPrefix="$kAuthLinkPathPrefix"'));
  });

  test('Android: özel şema süzgeci hâlâ var (1.6.1 ve eski e-postalar)', () {
    expect(
      filters.any(
        (m) => m.group(2)!.contains('android:scheme="io.supabase.lifeos"'),
      ),
      isTrue,
    );
  });

  test('Dart sabitleri tutarlı', () {
    expect(kAuthLinkConfirmPath.startsWith(kAuthLinkPathPrefix), isTrue);
  });
}
