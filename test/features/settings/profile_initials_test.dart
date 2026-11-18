// LIFE-UI-09a: avatar harfi dile duyarlı büyütülür (i -> İ yalnız tr/az).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  test('tr/az: i -> İ, ı -> I', () {
    expect(profileInitials('ilker ışık', const Locale('tr')), 'İI');
    expect(profileInitials('ilker', const Locale('az')), 'İ');
  });

  test('diğer diller: standart büyük harf (i -> I)', () {
    expect(profileInitials('ilker ismail', const Locale('en')), 'II');
    expect(profileInitials('ida', const Locale('de')), 'I');
    expect(LifeType.upper('title', const Locale('fr')), 'TITLE');
  });

  test('ilk iki kelime, boşluk kırpılır, boş ad güvenli', () {
    expect(profileInitials('  ayşe fatma yıldız ', const Locale('tr')), 'AF');
    expect(profileInitials('', const Locale('en')), '');
  });
}
