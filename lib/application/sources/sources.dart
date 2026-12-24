/// L2-151 — the sources given to the strip. While [kSourceStrip] is false
/// nothing is given, so no adapter runs in the app. The adapter lists of the
/// rows (152 to 160) join here when the story slice (L2-062) is in.
library;

import 'package:lifeos/domain/sources/source_switch.dart';

/// [all] when the strip is on, else nothing.
List<T> liveSources<T>(List<T> all, {bool on = kSourceStrip}) =>
    on ? List.unmodifiable(all) : List<T>.unmodifiable(const []);
