/// Data models for the Finch-inspired gamification system.
///
/// These models are intentionally kept as plain Dart classes (no code-gen)
/// so they serialise trivially to/from JSON maps stored in Hive.
library;

// ── XP Event ────────────────────────────────────────────────────────────────

class XpEvent {
  final String action;
  final int xpAmount;
  final String description;
  final DateTime timestamp;

  const XpEvent({
    required this.action,
    required this.xpAmount,
    required this.description,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'action': action,
        'xpAmount': xpAmount,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
      };

  factory XpEvent.fromMap(Map<String, dynamic> map) => XpEvent(
        action: map['action'] as String? ?? '',
        xpAmount: map['xpAmount'] as int? ?? 0,
        description: map['description'] as String? ?? '',
        timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

// ── Badge ───────────────────────────────────────────────────────────────────

class GamificationBadge {
  final String id;
  final String name;
  final String description;
  final String icon; // emoji or icon name
  final int xpReward;
  final DateTime? earnedAt;

  const GamificationBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.xpReward,
    this.earnedAt,
  });

  GamificationBadge copyWith({DateTime? earnedAt}) => GamificationBadge(
        id: id,
        name: name,
        description: description,
        icon: icon,
        xpReward: xpReward,
        earnedAt: earnedAt ?? this.earnedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'icon': icon,
        'xpReward': xpReward,
        'earnedAt': earnedAt?.toIso8601String(),
      };

  factory GamificationBadge.fromMap(Map<String, dynamic> map) =>
      GamificationBadge(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        icon: map['icon'] as String? ?? '',
        xpReward: map['xpReward'] as int? ?? 0,
        earnedAt: map['earnedAt'] != null
            ? DateTime.tryParse(map['earnedAt'] as String)
            : null,
      );
}

// ── Profile ─────────────────────────────────────────────────────────────────

class GamificationProfile {
  final int totalXp;
  final int level;
  final int currentStreak;
  final int longestStreak;
  final List<GamificationBadge> badges;
  final int xpToNextLevel;
  final List<XpEvent> recentEvents;

  const GamificationProfile({
    required this.totalXp,
    required this.level,
    required this.currentStreak,
    required this.longestStreak,
    required this.badges,
    required this.xpToNextLevel,
    this.recentEvents = const [],
  });

  GamificationProfile copyWith({
    int? totalXp,
    int? level,
    int? currentStreak,
    int? longestStreak,
    List<GamificationBadge>? badges,
    int? xpToNextLevel,
    List<XpEvent>? recentEvents,
  }) =>
      GamificationProfile(
        totalXp: totalXp ?? this.totalXp,
        level: level ?? this.level,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        badges: badges ?? this.badges,
        xpToNextLevel: xpToNextLevel ?? this.xpToNextLevel,
        recentEvents: recentEvents ?? this.recentEvents,
      );

  Map<String, dynamic> toMap() => {
        'totalXp': totalXp,
        'level': level,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'badges': badges.map((b) => b.toMap()).toList(),
        'xpToNextLevel': xpToNextLevel,
        'recentEvents': recentEvents.map((e) => e.toMap()).toList(),
      };

  factory GamificationProfile.fromMap(Map<String, dynamic> map) {
    final badgesList = (map['badges'] as List<dynamic>?)
            ?.map((b) =>
                GamificationBadge.fromMap(Map<String, dynamic>.from(b as Map)))
            .toList() ??
        [];
    final eventsList = (map['recentEvents'] as List<dynamic>?)
            ?.map(
                (e) => XpEvent.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
    return GamificationProfile(
      totalXp: map['totalXp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      currentStreak: map['currentStreak'] as int? ?? 0,
      longestStreak: map['longestStreak'] as int? ?? 0,
      badges: badgesList,
      xpToNextLevel: map['xpToNextLevel'] as int? ?? 100,
      recentEvents: eventsList,
    );
  }

  static const GamificationProfile empty = GamificationProfile(
    totalXp: 0,
    level: 1,
    currentStreak: 0,
    longestStreak: 0,
    badges: [],
    xpToNextLevel: 100,
  );
}
