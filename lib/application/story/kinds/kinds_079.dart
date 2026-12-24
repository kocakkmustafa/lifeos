import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-079 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-079 writes this file. The portfolio kind is off;
/// its store is bound through [FinancePortfolioPorts] at start.
List<StoryKind> kinds079() => [PortfolioKind()];
