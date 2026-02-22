import 'package:hive/hive.dart';
import 'package:lifeos/features/life_center/domain/models/scientific/scientific_domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HiveScientificProfileRepository implements ScientificProfileRepository {
  final Box _answersBox;
  
  // We'll store:
  // answers: "v{version}_{questionId}" -> value
  // metadata: "current_version" -> int
  
  HiveScientificProfileRepository(this._answersBox);
  
  /// TODO: Replace LocalScientificProfileRepository 
  /// with SupabaseScientificProfileRepository 
  /// when cloud sync is enabled.

  static const String _versionKey = 'current_profile_version';
  
  int get _currentVersion => _answersBox.get(_versionKey, defaultValue: 1) as int;

  @override
  Future<ScientificProfile> loadProfile() async {
    final version = _currentVersion;
    final prefix = 'v${version}_';
    
    final answers = <ScientificAnswer>[];
    DateTime? lastUpdated;

    // Scan box for keys with current version prefix
    for (var key in _answersBox.keys) {
      if (key.toString().startsWith(prefix)) {
        final data = _answersBox.get(key);
        if (data is Map) {
          final qId = key.toString().substring(prefix.length); // Remove prefix
          final val = data['value'];
          final ts = DateTime.tryParse(data['timestamp'] ?? '') ?? DateTime.now();
          
          answers.add(ScientificAnswer(
            questionId: qId,
            value: val,
            answeredAt: ts,
          ));

          if (lastUpdated == null || ts.isAfter(lastUpdated)) {
            lastUpdated = ts;
          }
        }
      }
    }

    return ScientificProfile(
      answers: answers,
      results: [], // Results can be re-calculated or stored similarly
      version: version,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }

  @override
  Future<void> saveAnswers(List<ScientificAnswer> newAnswers) async {
    final version = _currentVersion;
    final prefix = 'v${version}_';
    
    final entries = <String, Map<String, dynamic>>{};
    
    for (var answer in newAnswers) {
      final key = '$prefix${answer.questionId}';
      entries[key] = {
        'value': answer.value,
        'timestamp': answer.answeredAt.toIso8601String(),
      };
    }
    
    await _answersBox.putAll(entries);
  }

  @override
  Future<void> saveScaleResult(ScientificScaleResult result) async {
    // Optional: Store results to cache them
    // For now, we calculate dynamic scores on the fly from answers
  }

  @override
  Future<void> startNewCalibration() async {
    final newVersion = _currentVersion + 1;
    await _answersBox.put(_versionKey, newVersion);
  }

  @override
  Future<void> clearProfile() async {
     await _answersBox.clear();
     await _answersBox.put(_versionKey, 1);
  }
}

// Provider
final scientificProfileRepositoryProvider = Provider<ScientificProfileRepository>((ref) {
  final box = Hive.box('scientific_answers');
  return HiveScientificProfileRepository(box);
});
