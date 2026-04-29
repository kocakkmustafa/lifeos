/// ASCVD-Style Cardiometabolic Risk Modeling (Simplified).
///
/// Uses guideline-inspired risk stratification logic.
/// This is NOT the exact ASCVD Pooled Cohort Equations.
/// It is a simplified categorical risk model based on known
/// cardiovascular risk factor thresholds from public health guidelines.
///
/// DISCLAIMER: This is a non-diagnostic health awareness tool.
/// It does not replace clinical risk calculators or medical assessment.

/// Risk categories.
library;

enum CardiometabolicRiskCategory { low, moderate, elevated }

/// Result of the cardiometabolic risk model.
class CardiometabolicRiskModel {
  final int age;
  final int sex; // 0=female, 1=male
  final double? systolicBP;
  final double? hba1c;
  final bool smoker;
  final double? totalCholesterol;
  final double? hdl;
  final CardiometabolicRiskCategory category;
  final double riskScore; // 0-100
  final double confidence;
  final List<String> contributingFactors;
  final String disclaimer;

  const CardiometabolicRiskModel({
    required this.age,
    required this.sex,
    this.systolicBP,
    this.hba1c,
    this.smoker = false,
    this.totalCholesterol,
    this.hdl,
    required this.category,
    required this.riskScore,
    required this.confidence,
    this.contributingFactors = const [],
    this.disclaimer =
        'Simplified risk stratification. Not a clinical diagnosis. '
            'Consult a healthcare provider for formal risk assessment.',
  });

  Map<String, dynamic> toJson() => {
        'age': age,
        'sex': sex,
        'systolicBP': systolicBP,
        'hba1c': hba1c,
        'smoker': smoker,
        'totalCholesterol': totalCholesterol,
        'hdl': hdl,
        'category': category.name,
        'riskScore': riskScore,
        'confidence': confidence,
        'contributingFactors': contributingFactors,
      };
}

/// Service for simplified cardiometabolic risk estimation.
class CardiometabolicRiskEngine {
  CardiometabolicRiskEngine._();

  /// Compute simplified cardiometabolic risk.
  ///
  /// Uses point-based scoring inspired by guideline thresholds.
  /// Missing data reduces confidence rather than preventing calculation.
  static CardiometabolicRiskModel compute({
    required int age,
    required int sex,
    double? systolicBP,
    double? hba1c,
    bool smoker = false,
    double? totalCholesterol,
    double? hdl,
  }) {
    double score = 0;
    int availableFactors = 0;
    int totalFactors = 6;
    final factors = <String>[];

    // Age risk (non-modifiable)
    availableFactors++;
    if (age >= 65) {
      score += 20;
      factors.add('Age >=65 (elevated risk factor)');
    } else if (age >= 55) {
      score += 12;
      factors.add('Age 55-64 (moderate risk factor)');
    } else if (age >= 45) {
      score += 6;
      factors.add('Age 45-54 (mild risk factor)');
    }

    // Sex (male = slightly higher baseline risk in most models)
    if (sex == 1) {
      score += 5;
      factors.add('Male sex (statistically higher baseline risk)');
    }

    // Blood Pressure (AHA/ACC thresholds)
    if (systolicBP != null) {
      availableFactors++;
      if (systolicBP >= 140) {
        score += 20;
        factors.add('Systolic BP >=140 mmHg (Stage 2 Hypertension range)');
      } else if (systolicBP >= 130) {
        score += 12;
        factors.add('Systolic BP 130-139 mmHg (Stage 1 Hypertension range)');
      } else if (systolicBP >= 120) {
        score += 5;
        factors.add('Systolic BP 120-129 mmHg (Elevated range)');
      }
    }

    // HbA1c (ADA thresholds)
    if (hba1c != null) {
      availableFactors++;
      if (hba1c >= 6.5) {
        score += 20;
        factors.add('HbA1c >=6.5% (Diabetes range)');
      } else if (hba1c >= 5.7) {
        score += 10;
        factors.add('HbA1c 5.7-6.4% (Prediabetes range)');
      }
    }

    // Smoking
    availableFactors++;
    if (smoker) {
      score += 15;
      factors.add('Active smoker (major modifiable risk factor)');
    }

    // Total Cholesterol
    if (totalCholesterol != null) {
      availableFactors++;
      if (totalCholesterol >= 240) {
        score += 15;
        factors.add('Total cholesterol >=240 mg/dL (High)');
      } else if (totalCholesterol >= 200) {
        score += 7;
        factors.add('Total cholesterol 200-239 mg/dL (Borderline high)');
      }
    }

    // HDL Cholesterol (protective factor — low HDL = risk)
    if (hdl != null) {
      availableFactors++;
      if (hdl < 40) {
        score += 10;
        factors.add('HDL <40 mg/dL (Low — increased risk)');
      } else if (hdl >= 60) {
        score -= 5; // Protective
        factors.add('HDL >=60 mg/dL (Protective factor)');
      }
    }

    // Normalize to 0-100 (max theoretical score ~100)
    final normalizedScore = score.clamp(0.0, 100.0);

    // Confidence based on data availability
    final confidence = (availableFactors / totalFactors).clamp(0.3, 1.0);

    final category = _categorize(normalizedScore);

    return CardiometabolicRiskModel(
      age: age,
      sex: sex,
      systolicBP: systolicBP,
      hba1c: hba1c,
      smoker: smoker,
      totalCholesterol: totalCholesterol,
      hdl: hdl,
      category: category,
      riskScore: normalizedScore,
      confidence: confidence,
      contributingFactors: factors,
    );
  }

  static CardiometabolicRiskCategory _categorize(double score) {
    if (score >= 40) return CardiometabolicRiskCategory.elevated;
    if (score >= 20) return CardiometabolicRiskCategory.moderate;
    return CardiometabolicRiskCategory.low;
  }
}
