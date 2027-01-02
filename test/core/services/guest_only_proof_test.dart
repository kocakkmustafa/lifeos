// L2-225 — the closed rule of GuestOnlyProof: only "nothing" from every trace
// is a proof. The traces themselves: guest_erasure_complete_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/guest_only_proof.dart';

void main() {
  Future<bool> holds(TraceReader last) => GuestOnlyProof.holds({
    'a': () => TraceAnswer.nothing,
    'b': () async => TraceAnswer.nothing,
    'last': last,
  }, within: const Duration(milliseconds: 20));

  test('every trace says nothing: proved', () async {
    expect(await holds(() => TraceAnswer.nothing), isTrue);
  });

  final others = <String, TraceReader>{
    'names an account': () => TraceAnswer.something,
    'does not read': () => TraceAnswer.unreadable,
    'throws': () => throw StateError('synthetic'),
    'fails later': () async => throw StateError('synthetic'),
    'never answers': () => Completer<TraceAnswer>().future,
  };
  for (final MapEntry(key: what, value: read) in others.entries) {
    test('one trace $what: not proved', () async {
      expect(await holds(read), isFalse);
    });
  }

  test('no trace at all: not proved', () async {
    expect(await GuestOnlyProof.holds(const {}), isFalse);
  });
}
