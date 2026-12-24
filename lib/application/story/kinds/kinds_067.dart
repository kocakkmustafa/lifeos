import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-067 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-067 writes this file.
List<StoryKind> kinds067() => [AssetKind()];
