import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;

/// "İnsan Kodu v1" · taşıma kodu (TC1) — LIFE-142.
///
/// Belirtim: vault notu "İnsan Kodu Biçimi v1 — Kurtarma ve Taşıma Kodu"
/// (2026-12-03). 16 rastgele bayt (128 bit) → Crockford Base32, 26 veri + 6
/// sağlama simgesi = 32 simge = 8 grup: `TC1-XXXX-XXXX-…` (41 karakter).
/// main'deki aynı biçim ayrı uygulanır; eşleşme ortak test vektörleriyle
/// sınanır.
///
/// Sağlama yalnız yazım hatasını yakalar; asıl doğrulama paket etiketidir.
/// Yanlış/eksik kod hiçbir şeyi kilitlemez, geciktirmez, silmez (deneme sınırı
/// YOK); hata iletisi kodu ya da sağlamayı içermez.
final class TransferCode {
  TransferCode._();

  static const String prefix = 'TC1';
  static const int byteLength = 16;
  static const String _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const int _dataSymbols = 26; // ceil(128 / 5)
  static const int _checkSymbols = 6; // 4 + ((-26) mod 4)
  static const int _totalSymbols = _dataSymbols + _checkSymbols; // 32
  static const String _kind = 'transfer';

  /// Uygulamanın ürettiği yeni taşıma kodu baytları (CSPRNG).
  static Uint8List generate([Random? random]) {
    final rng = random ?? Random.secure();
    return Uint8List.fromList(
      List<int>.generate(byteLength, (_) => rng.nextInt(256)),
    );
  }

  /// Görünen biçim: `TC1-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX`.
  static String encode(List<int> bytes) {
    if (bytes.length != byteLength) {
      throw ArgumentError('transfer code needs exactly $byteLength bytes');
    }
    final full = _symbols('${_bits(bytes)}00') + _checkOf(bytes);
    assert(full.length == _totalSymbols);
    final groups = <String>[
      for (var i = 0; i < full.length; i += 4) full.substring(i, i + 4),
    ];
    return '$prefix-${groups.join('-')}';
  }

  /// Yapıştırılan metni ayrıştırır; geçersizse `null` (neden söylenmez).
  ///
  /// Tolerans: baştaki/sondaki boşluk ve `"'()[]<>.,;:` kırpılır; büyük harfe
  /// çevrilir, `O→0`, `I,L→1`; boşluk, satır sonu, `-`, Unicode tireleri,
  /// NBSP ve sıfır genişlikli karakterler atılır. Serbest metin İÇİNDEN kod
  /// ayıklanmaz.
  static Uint8List? parse(String input) {
    final normalized = _normalize(input);
    if (normalized == null) return null;
    if (!normalized.startsWith(prefix)) return null;
    final symbols = normalized.substring(prefix.length);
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
    // Tek kanonik yazım: dolgu bitleri 0 olmalı.
    if (dataBits.substring(byteLength * 8) != '00') return null;
    final bytes = Uint8List(byteLength);
    for (var i = 0; i < byteLength; i++) {
      bytes[i] = int.parse(dataBits.substring(i * 8, i * 8 + 8), radix: 2);
    }
    final expected = _checkOf(bytes);
    final actual = symbols.substring(_dataSymbols);
    if (!_constantTimeEquals(expected, actual)) return null;
    return bytes;
  }

  // ── iç ────────────────────────────────────────────────────────────────

  static String _checkOf(List<int> bytes) {
    final hash = digest.sha256.convert([
      ...utf8.encode('lifeos.human-code.v1.$_kind'),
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
  // Boşluklar (U+0085 dahil; JS `\s` içermez, Rust `is_whitespace` içerir),
  // Unicode tireleri, eksi, NBSP, sıfır genişlikli/biçim karakterleri.
  static final RegExp _dropped = RegExp(
    '[\\s\\u0085\\- ‐-―−﹘﹣－'
    '​-‍⁠﻿]',
  );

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
    final body = input
        .substring(start, end)
        .replaceAllMapped(_small, (m) => m[0]!.toUpperCase())
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll(_dropped, '');
    return body;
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
