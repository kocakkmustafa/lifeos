import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Listeden kaldırılan şablonlar (L2-197-R1, kural Y6).
///
/// Bu şablonlar yalnızca bir rahatsızlık ya da beklenti için öneriydi. Kütüphanede
/// görünmezler; id'leri eski rutinler ve bağlantılar için çözülmeye devam eder.
class RetiredTemplates {
  static List<PresetTemplate> get all => const [
    _Retired('longevity', TemplateDomain.supplement),
    _Retired('sleep', TemplateDomain.supplement),
    _Retired('immunity', TemplateDomain.supplement),
    _Retired('pms_calcium', TemplateDomain.supplement),
    _Retired('menstrual_iron', TemplateDomain.supplement),
    _Retired('period_ginger', TemplateDomain.supplement),
    _Retired('period_zinc', TemplateDomain.supplement),
    _Retired('probiotic_gut_brain', TemplateDomain.supplement),
    _Retired('period_omega3', TemplateDomain.nutrition),
    _Retired('period_heat_therapy', TemplateDomain.habit),
    _Retired('perimenopause_cbti', TemplateDomain.habit),
    _Retired('pms_aerobic', TemplateDomain.workout),
  ];
}

class _Retired extends PresetTemplate {
  const _Retired(String id, TemplateDomain domain)
    : super(
        id: id,
        domain: domain,
        title: 'Kaldırılan Şablon',
        subtitle: 'Bu şablon artık listede yok',
        description:
            'Bu şablon sağlıkla ilgili yönlendirme içerdiği için '
            'kaldırıldı. Daha önce oluşturduğun rutinler olduğu gibi '
            'duruyor.',
        rationale:
            'Sağlıkla ilgili soruların için doktoruna ya da eczacına '
            'danış.',
        icon: Icons.inventory_2_outlined,
      );
}
