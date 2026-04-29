// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';

enum BadgeType {
  streak_3,
  streak_7,
  streak_30,
  scholar_10h,
  scholar_50h,
  scholar_100h,
  focus_master,
  weekend_warrior,
  early_bird,
  night_owl,
  polymath
}

class EducationBadge {
  final String id;
  final BadgeType type;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const EducationBadge({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  EducationBadge copyWith({
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) {
    return EducationBadge(
      id: id,
      type: type,
      name: name,
      description: description,
      icon: icon,
      color: color,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}
