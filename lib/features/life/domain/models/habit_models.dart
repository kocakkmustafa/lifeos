import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── HabitFrequency ─────────────────────────────────────────────

/// v2 (araştırma turu 2026-07-29): `flexible` EKLENDİ.
///
/// Kullanıcı araştırmasının EN SIK bırakma nedeni: hayat araya giriyor,
/// gün kaçıyor, streak sıfırlanıyor, utanç → takibi tamamen bırakma.
/// Rakiplerin cezalandırıcı günlük-streak mantığı bu döngüyü besliyor;
/// "gün atlamayı affeden" sistemler (Way of Life vb.) kullanıcı yorumlarında
/// açıkça tercih ediliyor. `flexible` = "haftada X gün yeterli" — belirli
/// GÜNLERİ değil, haftalık SAYIYI hedefler.
enum HabitFrequency { daily, weekdays, weekends, custom, flexible }

// ─── Habit ──────────────────────────────────────────────────────

class Habit {
  final String id;
  final String name;
  final String? icon; // emoji
  final String? color; // hex color
  final HabitFrequency frequency;
  final int targetCount;

  /// `flexible` frekansında haftada kaç GÜN hedefleniyor (1-7).
  /// Diğer frekanslarda anlamsızdır ve okunmaz.
  final int weeklyTarget;
  final bool isActive;
  final String? stackedAfter; // habit stacking: ID of habit this follows
  final DateTime createdAt;

  Habit({
    String? id,
    required this.name,
    this.icon,
    this.color,
    this.frequency = HabitFrequency.daily,
    this.targetCount = 1,
    this.weeklyTarget = 4,
    this.isActive = true,
    this.stackedAfter,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Habit copyWith({
    String? name,
    String? icon,
    String? color,
    HabitFrequency? frequency,
    int? targetCount,
    int? weeklyTarget,
    bool? isActive,
    String? stackedAfter,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      frequency: frequency ?? this.frequency,
      targetCount: targetCount ?? this.targetCount,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      isActive: isActive ?? this.isActive,
      stackedAfter: stackedAfter ?? this.stackedAfter,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'frequency': frequency.name,
        'targetCount': targetCount,
        'weeklyTarget': weeklyTarget,
        'isActive': isActive,
        'stackedAfter': stackedAfter,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      frequency: HabitFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      targetCount: json['targetCount'] as int? ?? 1,
      // Eski kayıtlarda alan YOK → varsayılan 4. Mevcut alışkanlıkların
      // frekansı `flexible` olmadığı için bu değer okunmaz; kullanıcı
      // esnek moda geçerse anlam kazanır.
      weeklyTarget: (json['weeklyTarget'] as int? ?? 4).clamp(1, 7),
      isActive: json['isActive'] as bool? ?? true,
      stackedAfter: json['stackedAfter'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

// ─── HabitLog ───────────────────────────────────────────────────

class HabitLog {
  final String habitId;
  final DateTime date;
  final int count;
  final String? notes;

  HabitLog({
    required this.habitId,
    required this.date,
    this.count = 1,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'count': count,
        'notes': notes,
      };

  factory HabitLog.fromJson(Map<String, dynamic> json) {
    return HabitLog(
      habitId: json['habitId'] as String,
      date: DateTime.parse(json['date'] as String),
      count: json['count'] as int? ?? 1,
      notes: json['notes'] as String?,
    );
  }

  /// Composite key for Hive storage: habitId_YYYY-MM-DD
  String get storageKey {
    final d = DateTime(date.year, date.month, date.day);
    return '${habitId}_${d.toIso8601String().split('T').first}';
  }
}

// ─── HabitStats ─────────────────────────────────────────────────

class HabitStats {
  final Habit habit;
  final int currentStreak;
  final int longestStreak;
  final double completionRate; // last 30 days
  final int totalCompletions;

  /// v2 esnek hedef: BU haftanın tamamlama sayısı (Pazartesi başlangıçlı).
  final int weekCompletions;

  /// Hedefi tutturulan ARDIŞIK hafta sayısı — "af mekanizmalı streak".
  /// Bir gün kaçırmak bunu sıfırlamaz; hafta hedefi tutmadığında sıfırlanır.
  final int weeklyStreak;

  const HabitStats({
    required this.habit,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.completionRate = 0.0,
    this.totalCompletions = 0,
    this.weekCompletions = 0,
    this.weeklyStreak = 0,
  });
}
