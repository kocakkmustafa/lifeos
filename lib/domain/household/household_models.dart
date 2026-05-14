/// Domain models for the couples / shared-household feature. Plain Dart —
/// no Supabase or Flutter dependency — so they can be unit-tested without
/// network access.
library;

enum HouseholdRole { owner, partner, guest }

extension HouseholdRoleCodec on HouseholdRole {
  String get id => switch (this) {
        HouseholdRole.owner => 'owner',
        HouseholdRole.partner => 'partner',
        HouseholdRole.guest => 'guest',
      };

  static HouseholdRole fromId(String? id) {
    return switch (id) {
      'owner' => HouseholdRole.owner,
      'guest' => HouseholdRole.guest,
      _ => HouseholdRole.partner,
    };
  }
}

class Household {
  final String id;
  final String ownerId;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Household({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Household.fromRow(Map<String, dynamic> row) {
    return Household(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      name: row['name'] as String? ?? 'Home',
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
      deletedAt: row['deleted_at'] == null
          ? null
          : DateTime.parse(row['deleted_at'] as String),
    );
  }
}

/// Per-user, per-domain share toggles for a household. `false` means the
/// member's data in that domain stays private; `true` means it's visible
/// to other members in this household scope (subject to RLS).
class HouseholdMember {
  final String id;
  final String householdId;
  final String userId;
  final HouseholdRole role;

  final bool shareFinance;
  final bool shareCalendar;
  final bool shareLife;
  final bool shareHealth;

  final DateTime joinedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const HouseholdMember({
    required this.id,
    required this.householdId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.updatedAt,
    this.shareFinance = false,
    this.shareCalendar = false,
    this.shareLife = false,
    this.shareHealth = false,
    this.deletedAt,
  });

  factory HouseholdMember.fromRow(Map<String, dynamic> row) {
    return HouseholdMember(
      id: row['id'] as String,
      householdId: row['household_id'] as String,
      userId: row['user_id'] as String,
      role: HouseholdRoleCodec.fromId(row['role'] as String?),
      shareFinance: (row['share_finance'] as bool?) ?? false,
      shareCalendar: (row['share_calendar'] as bool?) ?? false,
      shareLife: (row['share_life'] as bool?) ?? false,
      shareHealth: (row['share_health'] as bool?) ?? false,
      joinedAt: DateTime.parse(row['joined_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
      deletedAt: row['deleted_at'] == null
          ? null
          : DateTime.parse(row['deleted_at'] as String),
    );
  }

  Map<String, dynamic> toShareUpdate() => {
        'share_finance': shareFinance,
        'share_calendar': shareCalendar,
        'share_life': shareLife,
        'share_health': shareHealth,
      };

  HouseholdMember copyWith({
    HouseholdRole? role,
    bool? shareFinance,
    bool? shareCalendar,
    bool? shareLife,
    bool? shareHealth,
  }) {
    return HouseholdMember(
      id: id,
      householdId: householdId,
      userId: userId,
      role: role ?? this.role,
      shareFinance: shareFinance ?? this.shareFinance,
      shareCalendar: shareCalendar ?? this.shareCalendar,
      shareLife: shareLife ?? this.shareLife,
      shareHealth: shareHealth ?? this.shareHealth,
      joinedAt: joinedAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

class HouseholdInvitation {
  final String id;
  final String householdId;
  final String code;
  final String invitedBy;
  final HouseholdRole intendedRole;
  final DateTime expiresAt;
  final DateTime? consumedAt;
  final DateTime createdAt;

  const HouseholdInvitation({
    required this.id,
    required this.householdId,
    required this.code,
    required this.invitedBy,
    required this.intendedRole,
    required this.expiresAt,
    required this.createdAt,
    this.consumedAt,
  });

  bool get isActive => consumedAt == null && DateTime.now().isBefore(expiresAt);

  factory HouseholdInvitation.fromRow(Map<String, dynamic> row) {
    return HouseholdInvitation(
      id: row['id'] as String,
      householdId: row['household_id'] as String,
      code: row['code'] as String,
      invitedBy: row['invited_by'] as String,
      intendedRole:
          HouseholdRoleCodec.fromId(row['intended_role'] as String?),
      expiresAt: DateTime.parse(row['expires_at'] as String),
      consumedAt: row['consumed_at'] == null
          ? null
          : DateTime.parse(row['consumed_at'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
