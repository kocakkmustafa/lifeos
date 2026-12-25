// LIFEOS-P0-05 — the paywall may only show a price the STORE gave it.
//
// Roadmap §9: "Paywall'da yalnız queryProductDetails sonucu … hard-coded
// display price yok", with a hard-coded-currency scan expected to return zero.
//
// This property holds today — the paywall renders `product.price`, the
// localized string the store returns — and that is exactly why it is worth
// pinning. A hard-coded price is not a cosmetic bug: App Store Review 2.3.1
// and Play's subscription disclosure rules both require the price shown to
// match the SKU, prices differ by storefront, tax and promotion, and a literal
// that was right when it was typed silently becomes a false claim about money
// the day anything changes in the console.
//
// Scanned rather than rendered on purpose. A widget test only proves the price
// is right in the ONE state it builds; the failure mode here is a literal
// added somewhere the test does not happen to render. Comments are stripped
// first, because the source legitimately DISCUSSES prices ("$8.99/$15.99") in
// explaining that they come from the store.
//
// Only STRING LITERALS are scanned. The first version matched raw source lines
// and flagged Dart record accessors — `rows[i].\$1`, `nodes[i].\$2` — as
// currency, which is the kind of noise that gets a check deleted rather than
// fixed. A price that reaches the user has to be inside a string, so that is
// the only place worth looking.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final paywallFiles = Directory('lib/features/paywall')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  String stripComments(String source) {
    final withoutBlock = source.replaceAll(
      RegExp(r'/\*.*?\*/', dotAll: true),
      '',
    );
    return withoutBlock
        .split('\n')
        .map((line) {
          final idx = line.indexOf('//');
          return idx == -1 ? line : line.substring(0, idx);
        })
        .join('\n');
  }

  /// Every single- and double-quoted literal in [code].
  Iterable<String> stringLiterals(String code) sync* {
    final pattern = RegExp(
      r"'(?:\\.|[^'\\])*'"
      r'|"(?:\\.|[^"\\])*"',
    );
    for (final m in pattern.allMatches(code)) {
      yield m.group(0)!;
    }
  }

  test('the paywall source has files to scan', () {
    // Without this the scan below passes by iterating nothing — the failure
    // mode if the directory is ever moved or renamed.
    expect(paywallFiles, isNotEmpty);
    expect(
      paywallFiles.map((f) => f.path.split('/').last),
      contains('paywall_screen.dart'),
    );
  });

  test('no hard-coded price or currency literal reaches the paywall UI', () {
    // Money-shaped literals: "$8.99", "8,99 TL", "₺129", "129.99 USD".
    final moneyPatterns = <RegExp>[
      RegExp(r'[\$€£₺]\s*\d'),
      RegExp(r'\d+[.,]\d{2}\s*(TL|USD|EUR|GBP|TRY)', caseSensitive: false),
      RegExp(r'\b\d+[.,]\d{2}\s*[\$€£₺]'),
    ];

    final offenders = <String>[];
    for (final file in paywallFiles) {
      final code = stripComments(file.readAsStringSync());
      for (final literal in stringLiterals(code)) {
        for (final pattern in moneyPatterns) {
          if (pattern.hasMatch(literal)) {
            offenders.add('${file.path}: $literal');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'the paywall must render the store\'s localized price string '
          '(SubscriptionProduct.price from queryProductDetails), never a '
          'literal. Offending lines:\n${offenders.join('\n')}',
    );
  });

  test('the scan actually detects a hard-coded price (positive control)', () {
    // Proves the patterns above match what they claim to. Without it the scan
    // passes on a build where the regexes match nothing at all — which is
    // indistinguishable from a clean codebase.
    const planted = [
      r'''      Text('\$8.99/ay'),''',
      r"""      Text('129,99 TL'),""",
      r"""      const price = '₺15.99';""",
    ];
    final moneyPatterns = <RegExp>[
      RegExp(r'[\$€£₺]\s*\d'),
      RegExp(r'\d+[.,]\d{2}\s*(TL|USD|EUR|GBP|TRY)', caseSensitive: false),
      RegExp(r'\b\d+[.,]\d{2}\s*[\$€£₺]'),
    ];

    for (final line in planted) {
      final literals = stringLiterals(stripComments(line)).toList();
      expect(literals, isNotEmpty, reason: 'no literal extracted from: $line');
      expect(
        literals.any((l) => moneyPatterns.any((p) => p.hasMatch(l))),
        isTrue,
        reason: 'the scan would not have caught: $line',
      );
    }
  });

  test('comment stripping does not hide code on the same line', () {
    // The stripper keeps everything before `//`, so a literal followed by a
    // comment is still scanned. If it dropped whole lines, a price with a
    // trailing comment would slip through.
    const line = r"""      Text('\$8.99'), // store'dan gelmeli""";
    final kept = stripComments(line);
    expect(kept, contains(r'\$8.99'));
  });
}
