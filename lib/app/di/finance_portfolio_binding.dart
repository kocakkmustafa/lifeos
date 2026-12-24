/// L2-079 — the portfolio kind meets the assets table of the finance family.
/// Bound at start whatever the release switch says; the switch only decides
/// whether the story offers the kind.
library;

import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_portfolio_store.dart';

void bindFinancePortfolio(AppDatabase db) {
  FinancePortfolioPorts.current = DriftFinancePortfolioPort(db);
}

void unbindFinancePortfolio() {
  FinancePortfolioPorts.current = null;
}
