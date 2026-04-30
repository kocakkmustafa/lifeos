import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// Persisted user preferences from Settings → İnce ayar.
///
/// Dark mode lives in `themeModeProvider`. Everything else is captured
/// here so a relaunch doesn't lose the user's tuning.
class TweaksState {
  final int accentArgb;
  final String warmth; // warm | neutral | cool
  final String density; // compact | regular | comfy
  final String font; // fraunces | newsreader
  final bool reducedMotion;
  final bool largerText;

  const TweaksState({
    required this.accentArgb,
    required this.warmth,
    required this.density,
    required this.font,
    required this.reducedMotion,
    required this.largerText,
  });

  static final TweaksState defaults = TweaksState(
    accentArgb: AppColors.accent.toARGB32(),
    warmth: 'warm',
    density: 'regular',
    font: 'fraunces',
    reducedMotion: false,
    largerText: false,
  );

  Color get accent => Color(accentArgb);

  TweaksState copyWith({
    int? accentArgb,
    String? warmth,
    String? density,
    String? font,
    bool? reducedMotion,
    bool? largerText,
  }) =>
      TweaksState(
        accentArgb: accentArgb ?? this.accentArgb,
        warmth: warmth ?? this.warmth,
        density: density ?? this.density,
        font: font ?? this.font,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        largerText: largerText ?? this.largerText,
      );

  Map<String, dynamic> toJson() => {
        'accentArgb': accentArgb,
        'warmth': warmth,
        'density': density,
        'font': font,
        'reducedMotion': reducedMotion,
        'largerText': largerText,
      };

  static TweaksState fromJson(Map<String, dynamic> json) => TweaksState(
        accentArgb: (json['accentArgb'] as num?)?.toInt() ??
            defaults.accentArgb,
        warmth: (json['warmth'] as String?) ?? defaults.warmth,
        density: (json['density'] as String?) ?? defaults.density,
        font: (json['font'] as String?) ?? defaults.font,
        reducedMotion:
            (json['reducedMotion'] as bool?) ?? defaults.reducedMotion,
        largerText: (json['largerText'] as bool?) ?? defaults.largerText,
      );
}

final tweaksProvider =
    NotifierProvider<TweaksNotifier, TweaksState>(TweaksNotifier.new);

class TweaksNotifier extends Notifier<TweaksState> {
  @override
  TweaksState build() {
    try {
      final meta = HiveService.readAppMeta() ?? {};
      final raw = meta['tweaks'];
      if (raw is Map) {
        return TweaksState.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (_) {}
    return TweaksState.defaults;
  }

  Future<void> _persist(TweaksState next) async {
    state = next;
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'tweaks': next.toJson(),
    });
  }

  Future<void> setAccent(Color c) =>
      _persist(state.copyWith(accentArgb: c.toARGB32()));
  Future<void> setWarmth(String v) => _persist(state.copyWith(warmth: v));
  Future<void> setDensity(String v) => _persist(state.copyWith(density: v));
  Future<void> setFont(String v) => _persist(state.copyWith(font: v));
  Future<void> setReducedMotion(bool v) =>
      _persist(state.copyWith(reducedMotion: v));
  Future<void> setLargerText(bool v) =>
      _persist(state.copyWith(largerText: v));
}
