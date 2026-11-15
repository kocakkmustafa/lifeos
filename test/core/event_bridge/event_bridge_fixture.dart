// CORE-P1-02 §4 sentetik koşu fikstürü (Dart karşılığı; seed=20261108).
// 20 sentetik kullanıcı: 12 opt-in (10 tam scope, 2 yalnız duration), 8 değil;
// kullanıcı başına 5 olay (toplam 100); süre 60-5400. Gerçek veri/PII yok.
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:lifeos/core/event_bridge/event_bridge_service.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';

import 'event_fixtures.dart';

const int kFixtureSeed = 20261108;
const int kUsers = 20;
const int kOptIn = 12;
const int kFullScopeUsers = 10;
const int kEventsPerUser = 5;

String synthSubject(int i) => sha256
    .convert(
      utf8.encode('synth-user-${i.toString().padLeft(3, '0')}|ostinato|lifeos'),
    )
    .toString()
    .substring(0, 32);

String consentIdFor(int seq) => 'cns_${seq.toRadixString(16).padLeft(16, '0')}';

class SyntheticEvent {
  SyntheticEvent(this.user, this.json);
  final int user;
  final Map<String, Object?> json;
}

String _uuid(Random r) {
  String h(int n) =>
      List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
  return '${h(8)}-${h(4)}-4${h(3)}-8${h(3)}-${h(12)}';
}

/// Opt-in kullanıcılar sırayla 0..11; consent_id = sıra numarası. Opt-out
/// kullanıcılar var olmayan bir consent_id kullanır.
List<SyntheticEvent> buildSyntheticEvents(
  DateTime now, {
  int seed = kFixtureSeed,
}) {
  final r = Random(seed);
  final out = <SyntheticEvent>[];
  for (var u = 0; u < kUsers; u++) {
    final optIn = u < kOptIn;
    final full = u < kFullScopeUsers;
    for (var e = 0; e < kEventsPerUser; e++) {
      out.add(
        SyntheticEvent(
          u,
          eventAt(
            now,
            eventId: _uuid(r),
            idempotencyKey: _uuid(r),
            consentId: optIn ? consentIdFor(u) : 'cns_ffffffffffffffff',
            subject: synthSubject(u),
            scope: full
                ? const [kScopeDuration, kScopeInstrumentCategory]
                : const [kScopeDuration],
            payload: {
              'duration_seconds': 60 + r.nextInt(5341),
              if (full) 'instrument_category': 'keys',
            },
          ),
        ),
      );
    }
  }
  return out;
}

/// Servisi fikstür rızalarıyla kurar (opt-in kullanıcılar sırayla verir).
void grantSyntheticConsents(EventBridgeService s) {
  for (var u = 0; u < kOptIn; u++) {
    s.grantConsent(
      userSubjectId: synthSubject(u),
      scope: u < kFullScopeUsers
          ? {kScopeDuration, kScopeInstrumentCategory}
          : {kScopeDuration},
    );
  }
}
