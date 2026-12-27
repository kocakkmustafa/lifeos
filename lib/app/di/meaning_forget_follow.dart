/// L2-190 — asks the outside meaning service again for every deletion it
/// still owes: at the start, when the app comes to the front, and after an
/// account change or an erasure. Null while no service is bound (switch
/// off). Watched once by the app root.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/meaning_consent_binding.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

final meaningForgetFollowProvider = Provider<MeaningForgetFollow?>((ref) {
  final control = ref.watch(meaningConsentControlProvider);
  if (control == null) return null;
  final follow = MeaningForgetFollow(control);
  final life = AppLifecycleListener(onResume: follow.ask);
  BackupLifecycle.changes.addListener(follow.ask);
  ref.onDispose(() {
    life.dispose();
    BackupLifecycle.changes.removeListener(follow.ask);
    follow.stop();
  });
  unawaited(StartNetworkGate.opened.then((_) => follow.ask()));
  return follow;
});

class MeaningForgetFollow {
  MeaningForgetFollow(this._control);

  final MeaningConsentControl _control;
  Future<void>? _running;
  bool _again = false;
  bool _stopped = false;

  void stop() => _stopped = true;

  /// One round at a time; asked for in between, one more follows.
  void ask() {
    if (_stopped || !StartNetworkGate.isOpen || BackupLifecycle.isWiping) {
      return;
    }
    if (_running != null) {
      _again = true;
      return;
    }
    _running = _control.settleOwed().whenComplete(() {
      _running = null;
      if (_again) {
        _again = false;
        ask();
      }
    });
  }
}
