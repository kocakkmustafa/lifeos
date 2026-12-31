import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:lifeos/core/privacy/health_value_consent.dart';

/// The consent before a health value (L2-173) as one test answers it: every
/// question is written down, [yes] is the answer.
class FakeHealthValueGate implements HealthValueGate {
  FakeHealthValueGate({this.yes = false, this.open = false});

  bool yes;

  /// The consent stands already.
  bool open;
  final asked = <String>[];

  @override
  bool allows(String scope) => open;

  @override
  Future<bool> ask(String scope) async {
    asked.add(scope);
    return open = yes;
  }
}

/// Bound for this test only.
FakeHealthValueGate bindFakeHealthGate({bool yes = false, bool open = false}) {
  final gate = FakeHealthValueGate(yes: yes, open: open);
  HealthValueConsent.gate = gate;
  addTearDown(() => HealthValueConsent.gate = null);
  return gate;
}
