import 'sources.dart';

class MetricBlock {
  final Map<String, dynamic> manual;
  final Map<String, dynamic> auto;
  final Map<String, dynamic> ai;
  final Map<String, dynamic> effective;

  const MetricBlock({
    required this.manual,
    required this.auto,
    required this.ai,
    required this.effective,
  });

  factory MetricBlock.empty() {
    return const MetricBlock(
      manual: {},
      auto: {},
      ai: {},
      effective: {'source': 'none'},
    );
  }

  /// Creates a new MetricBlock with a patch applied to the specific source.
  /// Then automatically recomputes effective.
  MetricBlock withPatch(
    ValueSource source,
    Map<String, dynamic> patch, {
    bool replace = false,
  }) {
    Map<String, dynamic> updatedSourceMap;

    if (replace) {
      updatedSourceMap = Map<String, dynamic>.from(patch);
    } else {
      updatedSourceMap = _deepMerge(
        _getSourceMap(source),
        patch,
      );
    }

    // Clean up nulls (if using null to delete keys)
    updatedSourceMap.removeWhere((key, value) => value == null);

    final newBlock = _copyWithSource(source, updatedSourceMap);
    return newBlock.recomputeEffective();
  }

  /// Clears a specific source bucket completely.
  MetricBlock clearSource(ValueSource source) {
    final newBlock = _copyWithSource(source, {});
    return newBlock.recomputeEffective();
  }

  /// Recomputes the effective map based on priority: Manual > Auto > AI.
  MetricBlock recomputeEffective() {
    Map<String, dynamic> newEffective;

    if (manual.isNotEmpty) {
      newEffective = Map<String, dynamic>.from(manual);
      newEffective['source'] = ValueSource.manual.name;
    } else if (auto.isNotEmpty) {
      newEffective = Map<String, dynamic>.from(auto);
      newEffective['source'] = ValueSource.auto.name;
    } else if (ai.isNotEmpty) {
      newEffective = Map<String, dynamic>.from(ai);
      newEffective['source'] = ValueSource.ai.name;
    } else {
      newEffective = {'source': 'none'};
    }

    return MetricBlock(
      manual: manual,
      auto: auto,
      ai: ai,
      effective: newEffective,
    );
  }

  Map<String, dynamic> _getSourceMap(ValueSource source) {
    switch (source) {
      case ValueSource.manual:
        return manual;
      case ValueSource.auto:
        return auto;
      case ValueSource.ai:
        return ai;
    }
  }

  MetricBlock _copyWithSource(
      ValueSource source, Map<String, dynamic> newMap) {
    switch (source) {
      case ValueSource.manual:
        return MetricBlock(
            manual: newMap, auto: auto, ai: ai, effective: effective);
      case ValueSource.auto:
        return MetricBlock(
            manual: manual, auto: newMap, ai: ai, effective: effective);
      case ValueSource.ai:
        return MetricBlock(
            manual: manual, auto: auto, ai: newMap, effective: effective);
    }
  }

  // --- Serialization ---

  Map<String, dynamic> toJson() {
    return {
      'manual': manual,
      'auto': auto,
      'ai': ai,
      'effective': effective,
    };
  }

  factory MetricBlock.fromJson(Map<String, dynamic> json) {
    return MetricBlock(
      manual: json['manual'] as Map<String, dynamic>? ?? {},
      auto: json['auto'] as Map<String, dynamic>? ?? {},
      ai: json['ai'] as Map<String, dynamic>? ?? {},
      effective: json['effective'] as Map<String, dynamic>? ?? {'source': 'none'},
    );
  }

  // --- Helpers ---

  /// Deep merge two maps.
  /// - If value is Map and patch value is Map -> recurse.
  /// - If patch value is null -> keep key with null value (caller handles removal).
  static Map<String, dynamic> _deepMerge(
      Map<String, dynamic> original, Map<String, dynamic> patch) {
    final result = Map<String, dynamic>.from(original);

    patch.forEach((key, value) {
      final originalValue = result[key];
      if (value is Map && originalValue is Map) {
        // Safe cast to Map<String, dynamic> for recursion
        // This handles cases where runtime type isn't strictly Map<String, dynamic>
        // but content is compatible.
        final nestedOriginal = Map<String, dynamic>.from(originalValue);
        final nestedPatch = Map<String, dynamic>.from(value);
        result[key] = _deepMerge(nestedOriginal, nestedPatch);
      } else {
        result[key] = value;
      }
    });

    return result;
  }
}
