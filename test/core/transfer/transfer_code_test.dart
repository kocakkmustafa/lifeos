import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';

// LIFE-142: İnsan Kodu v1 (TC1). Vektörler vault notundaki belirtimden birebir.
void main() {
  final seq = Uint8List.fromList(List<int>.generate(16, (i) => i));
  final ff = Uint8List.fromList(List<int>.filled(16, 0xff));
  final zero = Uint8List(16);

  const seqCode = 'TC1-000G-40R4-0M30-E209-185G-R38E-1W91-BGSJ';
  const ffCode = 'TC1-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZWHK-W25J';
  const zeroCode = 'TC1-0000-0000-0000-0000-0000-0000-008S-K07X';
  const rk1SeqCode = 'RK1-000G-40R4-0M30-E209-185G-R38E-1WY9-PD5X';

  test('test vectors encode exactly', () {
    expect(TransferCode.encode(seq), seqCode);
    expect(TransferCode.encode(ff), ffCode);
    expect(TransferCode.encode(zero), zeroCode);
    expect(
      seqCode.length,
      43,
    ); // TC1 + 8 tire + 32 simge (belirtimdeki "41" yanlış sayım)
  });

  test('test vectors parse back to the same bytes', () {
    expect(TransferCode.parse(seqCode), seq);
    expect(TransferCode.parse(ffCode), ff);
    expect(TransferCode.parse(zeroCode), zero);
  });

  test('random round trip', () {
    final rng = Random(7);
    for (var i = 0; i < 200; i++) {
      final bytes = TransferCode.generate(rng);
      expect(TransferCode.parse(TransferCode.encode(bytes)), bytes);
    }
  });

  test('generate uses 16 fresh bytes each time', () {
    final a = TransferCode.generate();
    final b = TransferCode.generate();
    expect(a, hasLength(16));
    expect(a, isNot(b));
  });

  test('encode refuses a wrong byte length', () {
    expect(() => TransferCode.encode(Uint8List(15)), throwsArgumentError);
    expect(() => TransferCode.encode(Uint8List(32)), throwsArgumentError);
  });

  group('tolerant paste → same bytes', () {
    final accepted = <String, String>{
      'lower case': seqCode.toLowerCase(),
      'spaces instead of dashes': seqCode.replaceAll('-', ' '),
      'no separators': seqCode.replaceAll('-', ''),
      'line breaks between groups': seqCode.replaceAll('-', '\n'),
      'surrounding space and newline': '  \n$seqCode\n ',
      'surrounding quotes and punctuation': '"($seqCode)."',
      'en dash': seqCode.replaceAll('-', '–'),
      'minus sign': seqCode.replaceAll('-', '−'),
      'non-breaking space': seqCode.replaceAll('-', ' '),
      'zero-width characters': seqCode.replaceAll('-', '-​'),
      // O→0, I/L→1 (0 and 1 appear in the vector's first group "000G")
      'letter O for zero': seqCode.replaceFirst('000G', 'OOOG'),
      'letter I / L for one': seqCode.replaceFirst('1W91', 'IW9L'),
    };
    for (final entry in accepted.entries) {
      test(entry.key, () => expect(TransferCode.parse(entry.value), seq));
    }
  });

  group('rejected (parse returns null)', () {
    test('a single changed symbol', () {
      for (var i = 4; i < seqCode.length; i++) {
        if (seqCode[i] == '-') continue;
        final other = seqCode[i] == 'Z' ? 'Y' : 'Z';
        final mutated =
            seqCode.substring(0, i) + other + seqCode.substring(i + 1);
        expect(TransferCode.parse(mutated), isNull, reason: 'index $i');
      }
    });

    test('two groups swapped', () {
      const swapped = 'TC1-40R4-000G-0M30-E209-185G-R38E-1W91-BGSJ';
      expect(TransferCode.parse(swapped), isNull);
    });

    test('RK1 recovery code is not a transfer code (prefix and checksum)', () {
      expect(TransferCode.parse(rk1SeqCode), isNull);
      // Even with the prefix swapped by hand, the checksum belongs to the
      // other kind.
      expect(TransferCode.parse(rk1SeqCode.replaceFirst('RK1', 'TC1')), isNull);
    });

    test('missing or extra groups', () {
      expect(
        TransferCode.parse('TC1-000G-40R4-0M30-E209-185G-R38E-1W91'),
        isNull,
      );
      expect(TransferCode.parse('$seqCode-0000'), isNull);
      expect(TransferCode.parse('TC1'), isNull);
      expect(TransferCode.parse(''), isNull);
      expect(TransferCode.parse('   '), isNull);
    });

    test('non-zero padding bits are refused (single canonical spelling)', () {
      // Symbol 26 (2nd of group 7) carries 3 data bits + 2 padding bits.
      // Flipping a padding bit leaves the bytes (and so the checksum) intact:
      // only the canonical-spelling rule can reject it.
      const alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
      final plain = seqCode.replaceAll('-', '');
      final symbolIndex = 'TC1'.length + 25;
      final flipped = alphabet[alphabet.indexOf(plain[symbolIndex]) ^ 1];
      final mutated =
          plain.substring(0, symbolIndex) +
          flipped +
          plain.substring(symbolIndex + 1);
      expect(mutated, isNot(plain));
      expect(TransferCode.parse(mutated), isNull);
    });

    test('the code inside free text is not extracted', () {
      expect(TransferCode.parse('Kodum şu: $seqCode kolay gelsin'), isNull);
      expect(TransferCode.parse('code=$seqCode'), isNull);
      expect(TransferCode.parse('$seqCode $seqCode'), isNull);
    });

    test('letter U is not in the alphabet', () {
      expect(TransferCode.parse(seqCode.replaceFirst('000G', '000U')), isNull);
    });
  });

  test('1000 wrong tries lock nothing: the right code is still accepted', () {
    final rng = Random(11);
    var rejected = 0;
    var attempts = 0;
    for (var i = 0; i < 1000; i++) {
      final wrong = TransferCode.encode(TransferCode.generate(rng));
      // Almost-right input: one symbol changed.
      final at = 4 + rng.nextInt(wrong.length - 4);
      if (wrong[at] == '-') continue;
      attempts++;
      final changed =
          wrong.substring(0, at) +
          (wrong[at] == '0' ? '1' : '0') +
          wrong.substring(at + 1);
      if (TransferCode.parse(changed) == null) rejected++;
    }
    expect(attempts, greaterThan(700));
    // One changed symbol is always caught: no attempt slips through.
    expect(rejected, attempts);
    expect(TransferCode.parse(seqCode), seq);
  });
}
