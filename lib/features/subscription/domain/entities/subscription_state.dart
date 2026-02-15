import 'package:equatable/equatable.dart';

enum SubscriptionStatus { free, premium }

class SubscriptionState extends Equatable {
  final SubscriptionStatus status;
  final DateTime? expiryDate;

  const SubscriptionState({
    this.status = SubscriptionStatus.free,
    this.expiryDate,
  });

  bool get isPremium => status == SubscriptionStatus.premium;

  @override
  List<Object?> get props => [status, expiryDate];
}
