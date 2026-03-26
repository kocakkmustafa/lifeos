class LifeProfile {
  final String userId;
  final double lifeScore;
  final String? identityStatement;
  final String? identityTags;
  final String? primaryFocusThisYear;
  final String? whatMustChange;
  final String? alignmentRule;
  final String? domainWeights;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const LifeProfile({
    required this.userId,
    required this.lifeScore,
    this.identityStatement,
    this.identityTags,
    this.primaryFocusThisYear,
    this.whatMustChange,
    this.alignmentRule,
    this.domainWeights,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
