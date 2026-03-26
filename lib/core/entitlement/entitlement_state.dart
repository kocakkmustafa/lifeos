enum Tier { free, premium }

class EntitlementState {
  final Tier currentTier;
  final String? source;
  final DateTime? expiresAt;

  const EntitlementState({
    required this.currentTier,
    this.source,
    this.expiresAt,
  });

  bool get isValid {
    if (currentTier == Tier.free) return true;
    if (expiresAt == null) return true; // Lifetime or local override
    return expiresAt!.isAfter(DateTime.now());
  }

  EntitlementState copyWith({
    Tier? currentTier,
    String? source,
    DateTime? expiresAt,
  }) {
    return EntitlementState(
      currentTier: currentTier ?? this.currentTier,
      source: source ?? this.source,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
