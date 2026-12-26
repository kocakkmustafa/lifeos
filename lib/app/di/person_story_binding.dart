/// L2-083 — binds the person kind to the people cards: one journaled write
/// per chosen person through the gate (its executor joins the gate's chain
/// in `WriteGateRuntime.forDatabase`), reads of the active owner's cards
/// only. Bound whatever the release switch says; the switch only decides
/// whether the kind is offered. Until the answers of memory are read the
/// port offers nobody.
library;

import 'dart:async';

import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/person_story_port.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;
import 'package:shared_preferences/shared_preferences.dart';

void bindPersonStoryPort() {
  final port = GatePersonStoryPort(
    told: (owner) async =>
        (await StoryHistoryIndexes.current?.entriesOf(owner))?.values ??
        const [],
  );
  PersonStoryPorts.current = port;
  unawaited(_loadAnswers(port));
}

/// No store of answers (a test without one, a broken store): nobody is
/// offered, nothing fails.
Future<void> _loadAnswers(GatePersonStoryPort port) async {
  try {
    port.prefs = await SharedPreferences.getInstance();
  } on Object {
    return;
  }
}
