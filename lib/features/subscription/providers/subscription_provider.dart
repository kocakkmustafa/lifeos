import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/subscription_state.dart';

class SubscriptionNotifier extends Notifier<SubscriptionState> {
  @override
  SubscriptionState build() {
    return const SubscriptionState(status: SubscriptionStatus.free); // Default to Free for testing
  }

  void upgradeToPremium() {
    state = const SubscriptionState(status: SubscriptionStatus.premium);
  }

  void downgradeToFree() {
    state = const SubscriptionState(status: SubscriptionStatus.free);
  }
}

final subscriptionProvider = NotifierProvider<SubscriptionNotifier, SubscriptionState>(() {
  return SubscriptionNotifier();
});
