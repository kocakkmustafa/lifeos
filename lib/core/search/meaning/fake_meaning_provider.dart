import 'dart:typed_data';

import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/search_fold.dart';

/// L2-190 — a stand-in for the outside meaning service until the real one
/// (contract, cost, call) exists. It runs on the phone and sends nothing:
/// each word of a small table of same-meaning words is replaced by the
/// table's word, then the letter-piece vector of L2-149 is made. So
/// `otomobil` lies next to `araba`, which letter pieces alone cannot do.
///
/// It keeps no text: only how many calls and texts it had per account, and
/// which accounts asked to be forgotten, so tests can see what would have
/// been sent.
class FakeMeaningProvider implements MeaningProvider {
  FakeMeaningProvider({Map<String, String> sameMeaning = kFakeSameMeaning})
    : _same = {
        for (final MapEntry(:key, :value) in sameMeaning.entries)
          searchTokens(key).join(' '): searchTokens(value).join(' '),
      };

  static const String id = 'fake-remote-1';

  final Map<String, String> _same;
  final Map<String, int> _calls = {};
  final Map<String, int> _texts = {};
  final Set<String> _forgotten = {};

  @override
  String get modelId => id;

  @override
  int get dimensions => kLocalGramDimensions;

  @override
  String get recipient => 'Test service';

  @override
  String get country => 'Test country';

  /// Calls made for [account].
  int callsFor(String account) => _calls[account] ?? 0;

  /// Texts handed over for [account] (a count, never the texts).
  int textsFor(String account) => _texts[account] ?? 0;

  /// Calls made for any account.
  int get totalCalls => _calls.values.fold(0, (a, b) => a + b);

  /// Accounts that asked to be forgotten, in no order.
  Set<String> get forgotten => Set.unmodifiable(_forgotten);

  @override
  Future<List<Float32List>> embed(
    List<String> texts, {
    required String account,
  }) async {
    _calls[account] = callsFor(account) + 1;
    _texts[account] = textsFor(account) + texts.length;
    _forgotten.remove(account);
    return [
      for (final text in texts)
        localGramVector(
          [for (final t in searchTokens(text)) _same[t] ?? t].join(' '),
        ),
    ];
  }

  @override
  Future<void> forget(String account) async {
    _calls.remove(account);
    _texts.remove(account);
    _forgotten.add(account);
  }
}

/// Same-meaning words of the stand-in (word to the table's word). Small on
/// purpose: it shows the path, not the quality of a real service.
const Map<String, String> kFakeSameMeaning = {
  'otomobil': 'araba',
  'oto': 'araba',
  'car': 'araba',
  'tahlil': 'test',
  'tahlili': 'test',
  'kan': 'blood',
  'jogging': 'run',
  'koşu': 'run',
  'pills': 'ilaç',
  'medicine': 'ilaç',
  'paycheck': 'maaş',
  'salary': 'maaş',
  'water': 'su',
  'drink': 'içtim',
  'drank': 'içtim',
};
