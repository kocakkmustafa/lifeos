/// Device desk 19, point C: counts strip writes and undos. A widget that
/// reads a store directly (not through a provider), like the Today task
/// card, listens to it and reads again. Bumped by the chat after a strip
/// save or undo.
library;

import 'package:flutter/foundation.dart';

final storyWrites = ValueNotifier<int>(0);
