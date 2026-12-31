/// Büyük/küçük harf ve Türkçe karakter farkını yok sayan karşılaştırma
/// biçimi ("Uykum" ~ "uyku", "Ruh hali" ~ "ruh hâli").
library;

import 'package:lifeos/domain/text/circumflex_mark.dart';

String normalizeSafetyText(String s) {
  final lowered = joinedCircumflex(s).text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .toLowerCase()
      .replaceAll('̇', '');
  const map = {
    'ı': 'i',
    'ş': 's',
    'ğ': 'g',
    'ü': 'u',
    'ö': 'o',
    'ç': 'c',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final b = StringBuffer();
  for (final ch in lowered.split('')) {
    b.write(map[ch] ?? ch);
  }
  return b.toString().trim();
}
