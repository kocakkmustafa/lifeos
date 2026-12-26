/// L2-080 — binds the study kind to the education family: its writes go
/// through the gate, its reads are the active owner's only. Bound whatever
/// the release switch says; the switch only decides whether the kind is
/// offered.
library;

import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/study_story_port.dart';
import 'package:lifeos/data/database/app_database.dart';

void bindStudyStoryPort(AppDatabase db) {
  StudyStoryPorts.current = GateStudyStoryPort(db);
}

void unbindStudyStoryPort() => StudyStoryPorts.current = null;
