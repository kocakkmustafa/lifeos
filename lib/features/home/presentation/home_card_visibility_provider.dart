import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';

class HomeCardVisibility {
  final bool finance;
  final bool health;
  final bool education;
  final bool life;

  const HomeCardVisibility({
    required this.finance,
    required this.health,
    required this.education,
    required this.life,
  });

  HomeCardVisibility copyWith({
    bool? finance,
    bool? health,
    bool? education,
    bool? life,
  }) {
    return HomeCardVisibility(
      finance: finance ?? this.finance,
      health: health ?? this.health,
      education: education ?? this.education,
      life: life ?? this.life,
    );
  }

  Map<String, dynamic> toMap() => {
        'finance': finance,
        'health': health,
        'education': education,
        'life': life,
      };

  static HomeCardVisibility fromMap(Map<String, dynamic>? map) {
    return HomeCardVisibility(
      finance: map?['finance'] as bool? ?? true,
      health: map?['health'] as bool? ?? true,
      education: map?['education'] as bool? ?? true,
      life: map?['life'] as bool? ?? true,
    );
  }
}

final homeCardVisibilityProvider =
    NotifierProvider<HomeCardVisibilityNotifier, HomeCardVisibility>(
  HomeCardVisibilityNotifier.new,
);

class HomeCardVisibilityNotifier extends Notifier<HomeCardVisibility> {
  @override
  HomeCardVisibility build() {
    try {
      final meta = HiveService.readAppMeta() ?? {};
      final map = meta['homeCardVisibility'];
      return HomeCardVisibility.fromMap(
        map is Map ? Map<String, dynamic>.from(map) : null,
      );
    } catch (_) {
      return const HomeCardVisibility(
          finance: true, health: true, education: true, life: true);
    }
  }

  Future<void> update(HomeCardVisibility next) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'homeCardVisibility': next.toMap(),
    });
    state = next;
  }
}
