/// L2-073 — the subscription kind meets the subscriptions table. Bound at
/// start whatever the release switch says; the switch only decides whether
/// the story offers the kind.
library;

import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_subscription_store.dart';

void bindFinanceSubscription(AppDatabase db) {
  FinanceSubscriptionPorts.current = DriftFinanceSubscriptionPort(db);
}

void unbindFinanceSubscription() {
  FinanceSubscriptionPorts.current = null;
}
