import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-073 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-073 writes this file. The subscription kind is
/// off; its store is bound through [FinanceSubscriptionPorts] at start.
List<StoryKind> kinds073() => [SubscriptionKind()];
