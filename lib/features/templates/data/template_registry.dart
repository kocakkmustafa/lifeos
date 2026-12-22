import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/features/templates/data/workout_templates.dart';
import 'package:lifeos/features/templates/data/nutrition_templates.dart';
import 'package:lifeos/features/templates/data/supplement_templates.dart';
import 'package:lifeos/features/templates/data/habit_templates.dart';
import 'package:lifeos/features/templates/data/mindfulness_templates.dart';
import 'package:lifeos/features/templates/data/study_templates.dart';
import 'package:lifeos/features/templates/data/finance_templates.dart';
import 'package:lifeos/features/templates/data/misc_templates.dart';
import 'package:lifeos/features/templates/data/retired_templates.dart';

/// Tüm preset şablon kütüphanelerinin tek giriş noktası.
///
/// Domain bazlı arama, ID ile lookup, filtreleme.
class TemplateRegistry {
  /// Tüm domain'lerden tüm şablonları döndür.
  static List<PresetTemplate> get all => [
        ...WorkoutTemplates.programs,
        ...NutritionTemplates.all,
        ...SupplementTemplates.all,
        ...HabitTemplates.all,
        ...MindfulnessTemplates.all,
        ...StudyTemplates.all,
        ...FinanceTemplates.all,
        ...MiscTemplates.vehicleTemplates,
        ...MiscTemplates.goalFrameworks,
      ];

  /// Listeden kaldırılan şablonlar (L2-197-R1). Kütüphanede görünmezler;
  /// eski rutin ve bağlantılardaki id'ler [byId] ile çözülmeye devam eder.
  static List<PresetTemplate> get retired => RetiredTemplates.all;

  /// Kaldırılmış bir şablon mu? Öyleyse yeni rutin oluşturmaya sunulmaz.
  static bool isRetired(String id) => retired.any((t) => t.id == id);

  /// Belirli bir domain için şablonlar.
  static List<PresetTemplate> byDomain(TemplateDomain domain) {
    return all.where((t) => t.domain == domain).toList();
  }

  /// ID ile spesifik şablon.
  static PresetTemplate? byId(String id) {
    try {
      return [...all, ...retired].firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Zorluk seviyesine göre.
  static List<PresetTemplate> byDifficulty(TemplateDifficulty difficulty) {
    return all.where((t) => t.difficulty == difficulty).toList();
  }

  /// Egzersiz katalogları (kas grubu bazlı) — şablon değil, ham veri.
  static Map<String, List<TemplateItem>> get exerciseLibrary => {
        'Göğüs': WorkoutTemplates.chestExercises,
        'Sırt': WorkoutTemplates.backExercises,
        'Bacak': WorkoutTemplates.legExercises,
        'Omuz': WorkoutTemplates.shoulderExercises,
        'Kol': WorkoutTemplates.armExercises,
        'Karın': WorkoutTemplates.coreExercises,
      };

  /// Domain → şablon sayısı haritası (UI için).
  static Map<TemplateDomain, int> get domainCounts {
    final result = <TemplateDomain, int>{};
    for (final t in all) {
      result[t.domain] = (result[t.domain] ?? 0) + 1;
    }
    return result;
  }
}
