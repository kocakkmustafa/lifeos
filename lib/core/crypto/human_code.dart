import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;

/// İnsan Kodu v1 türü. Önek ve sağlama alan adı türe bağlıdır; yanlış türün
/// kodu önek silinse bile sağlamayı geçmez.
enum HumanCodeKind {
  recovery('RK1', 'recovery'),
  transfer('TC1', 'transfer');

  const HumanCodeKind(this.prefix, this.domainKind);

  final String prefix;
  final String domainKind;
}

/// "İnsan Kodu Biçimi v1" (2026-12-03) · yalnız biçim: 16 bayt ↔ insan kodu.
///
/// Crockford Base32, 26 veri + 6 sağlama simgesi = 8 grup. Kriptografi yok;
/// sağlama yalnız yazım hatasını yakalar. Taşıma kodunun mevcut uygulaması
/// (`TransferCode`) olduğu gibi kalır; bu sınıf aynı biçimi iki tür için
/// ortak sunar ve Rust eşiyle `test/fixtures/human_code/vectors.json`
/// dosyasını paylaşır.
final class HumanCode {
  HumanCode._();

  static const int byteLength = 16;
  static const String _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const int _dataSymbols = 26; // ceil(128 / 5)
  static const int _checkSymbols = 6; // 4 + ((-26) mod 4)
  static const int _totalSymbols = _dataSymbols + _checkSymbols; // 32

  /// `PREFIX-XXXX-…-XXXX` (43 karakter). Uzunluk 16 bayt değilse [ArgumentError].
  static String encode(HumanCodeKind kind, List<int> bytes) {
    if (bytes.length != byteLength) {
      throw ArgumentError('human code needs exactly $byteLength bytes');
    }
    final full = _symbols('${_bits(bytes)}00') + _checkOf(kind, bytes);
    final groups = <String>[
      for (var i = 0; i < full.length; i += 4) full.substring(i, i + 4),
    ];
    return '${kind.prefix}-${groups.join('-')}';
  }

  /// Yapıştırılan metni ayrıştırır; geçersizse `null` (neden söylenmez).
  static Uint8List? parse(HumanCodeKind kind, String input) {
    final normalized = _normalize(input);
    if (normalized == null || !normalized.startsWith(kind.prefix)) return null;
    final symbols = normalized.substring(kind.prefix.length);
    if (symbols.length != _totalSymbols) return null;
    final values = <int>[];
    for (final unit in symbols.codeUnits) {
      final index = _alphabet.indexOf(String.fromCharCode(unit));
      if (index < 0) return null;
      values.add(index);
    }
    final bits = StringBuffer();
    for (var i = 0; i < _dataSymbols; i++) {
      bits.write(values[i].toRadixString(2).padLeft(5, '0'));
    }
    final dataBits = bits.toString(); // 130 bit
    if (dataBits.substring(byteLength * 8) != '00') return null;
    final bytes = Uint8List(byteLength);
    for (var i = 0; i < byteLength; i++) {
      bytes[i] = int.parse(dataBits.substring(i * 8, i * 8 + 8), radix: 2);
    }
    final expected = _checkOf(kind, bytes);
    if (!_constantTimeEquals(expected, symbols.substring(_dataSymbols))) {
      return null;
    }
    return bytes;
  }

  /// Kod bu türün DAHA YENİ bir biçimine mi benziyor (`TC2-…`, `RK3-…`)?
  ///
  /// Yalnız doğru iletiyi seçmek içindir ("uygulamayı güncelle"); kod yine
  /// açılmaz ve [parse] `null` verir. Sürüm hanesi yanlış yazılmış geçerli bir
  /// v1 kodu yeni sayılmaz. v2–v9 için uzunluk bağlayıcı değildir.
  static bool looksNewer(HumanCodeKind kind, String input) {
    final normalized = _normalize(input);
    if (normalized == null || normalized.length < 3) return false;
    if (!normalized.startsWith(kind.prefix.substring(0, 2))) return false;
    final version = normalized.codeUnitAt(2);
    if (version < 0x32 || version > 0x39) return false; // '2'..'9'
    final symbols = normalized.substring(3);
    if (symbols.length < _minNewerSymbols ||
        !symbols.split('').every(_alphabet.contains)) {
      return false;
    }
    return parse(kind, '${kind.prefix}$symbols') == null;
  }

  static const int _minNewerSymbols = 16;

  static String _checkOf(HumanCodeKind kind, List<int> bytes) {
    final hash = digest.sha256.convert([
      ...utf8.encode('lifeos.human-code.v1.${kind.domainKind}'),
      0,
      ...bytes,
    ]).bytes;
    return _symbols(_bits(hash).substring(0, 5 * _checkSymbols));
  }

  static String _bits(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join();

  static String _symbols(String bits) {
    final out = StringBuffer();
    for (var i = 0; i < bits.length; i += 5) {
      out.write(_alphabet[int.parse(bits.substring(i, i + 5), radix: 2)]);
    }
    return out.toString();
  }

  static const String _trimChars = '"\'()[]<>.,;:';
  // Boşluklar (Unicode White_Space; JS `\s` U+0085'i içermez, Rust
  // `char::is_whitespace` ile eşlik için eklendi), '-', Unicode tireleri,
  // eksi, NBSP, sıfır genişlikli karakterler.
  static final RegExp _dropped = RegExp(r'[\s\u0085\- ‐-―−﹘﹣－​-‍⁠﻿]');

  // Yalnız ASCII harfler, `ı` ve `ſ` büyütülür: `ß` gibi harflerin büyüğü
  // Dart'ta ve Rust'ta farklıdır, kod da farklı okunurdu.
  static final RegExp _small = RegExp('[a-zıſ]');

  static String? _normalize(String input) {
    var start = 0;
    var end = input.length;
    bool trimmable(String ch) =>
        _trimChars.contains(ch) || _dropped.hasMatch(ch);
    while (start < end && trimmable(input[start])) {
      start++;
    }
    while (end > start && trimmable(input[end - 1])) {
      end--;
    }
    if (start >= end) return null;
    return input
        .substring(start, end)
        .replaceAllMapped(_small, (m) => m[0]!.toUpperCase())
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll(_dropped, '');
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

/// RK1 kurtarma kodu: kök anahtar kurtarma baytları ↔ insan kodu.
final class RecoveryCode {
  RecoveryCode._();

  static const String prefix = 'RK1';
  static const int byteLength = HumanCode.byteLength;

  static String encode(List<int> bytes) =>
      HumanCode.encode(HumanCodeKind.recovery, bytes);

  /// Geçersizse `null` (neden söylenmez; kod ya da sağlama ifşa edilmez).
  static Uint8List? parse(String input) =>
      HumanCode.parse(HumanCodeKind.recovery, input);
}
