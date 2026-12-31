import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Adet döngüsü fazları (deterministik çıkarım).
enum CyclePhase { menstrual, follicular, ovulation, luteal }

extension CyclePhaseLabel on CyclePhase {
  String get tr => switch (this) {
        CyclePhase.menstrual => 'Adet',
        CyclePhase.follicular => 'Folliküler',
        CyclePhase.ovulation => 'Ovülasyon',
        CyclePhase.luteal => 'Luteal',
      };
}

/// Kullanıcının döngü profili (opt-in, cihazda şifreli kalır).
class CycleProfile {
  /// Ortalama döngü uzunluğu (gün). Güvenli aralığa [21, 40] sıkıştırılır.
  final int cycleLength;

  /// Son adet başlangıç tarihi (faz çıkarımının çapası).
  final DateTime lastPeriodStart;

  /// 'düzenli' / 'düzensiz' vb. (serbest).
  final String regularity;

  /// gebelik / emzirme / perimenopoz / doğum-kontrolü vb. (opsiyonel).
  final String? status;

  const CycleProfile({
    required this.cycleLength,
    required this.lastPeriodStart,
    this.regularity = '',
    this.status,
  });
}

/// **Regl / Kadın Fizyolojisi → Beyin** (vizyon manşeti: faz → enerji → iş →
/// ilişki). Şu ana dek HİÇ toplanmıyordu. Profil cihazda şifreli beyin
/// hücrelerine yazılır; faz çıkarımı SAF + deterministik (model gerekmez).
///
/// Claude Design koşullu onboarding adımı yalnız [submit] çağırır; faz mantığı +
/// beyin entegrasyonu burada. [phaseOn] ekran "bugünkü faz"ı göstermek için.
class CycleBrainController {
  CycleBrainController(this._brain);
  final BrainService _brain;

  /// Döngü profilini beyne tohumlar (entity) + bugünün fazını (concept) yazar.
  Future<void> submit(CycleProfile p) async {
    await HealthValueConsent.require();
    final now = DateTime.now();
    final profileCell = Cell(
      id: 'cycle:profile',
      family: CellFamily.entity,
      domain: LifeDomain.health,
      kind: 'menstrual_cycle',
      label: 'Adet döngüsü',
      occurredAt: p.lastPeriodStart,
      recordedAt: now,
      provenance: Provenance.userStated,
      confidence: 1.0,
      data: <String, Object?>{
        'cycleLength': p.cycleLength,
        'lastPeriodStart': p.lastPeriodStart.toIso8601String(),
        'regularity': p.regularity,
        if (p.status != null && p.status!.isNotEmpty) 'status': p.status,
      },
    );
    await _brain.repo.upsertCell(profileCell);
    await _brain.indexAndLink(profileCell);

    // Bugünün fazını measurement olarak yaz → mood/enerji/uyku ile korele olsun.
    final phase = phaseOn(p, now);
    final phaseCell = Cell(
      id: 'cycle_phase:${_dayKey(now)}',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'cycle_phase',
      label: 'Döngü fazı',
      occurredAt: DateTime(now.year, now.month, now.day),
      recordedAt: now,
      provenance: Provenance.deterministic,
      confidence: 0.9,
      data: <String, Object?>{
        'value': phase.index, // 0..3 → korelasyon için sayısal
        'phase': phase.name,
        'label': phase.tr,
      },
    );
    await _brain.repo.upsertCell(phaseCell);
    await _brain.indexAndLink(phaseCell);
  }

  /// Kayıtlı profil (yoksa null) — ekran "kurulu mu / düzenle" durumunu okur.
  Future<CycleProfile?> profile() async {
    final c = await _brain.repo.cellById('cycle:profile');
    if (c == null) return null;
    final lps = c.data['lastPeriodStart'];
    final len = c.data['cycleLength'];
    if (lps is! String || len is! num) return null;
    final start = DateTime.tryParse(lps);
    if (start == null) return null;
    return CycleProfile(
      cycleLength: len.toInt(),
      lastPeriodStart: start,
      regularity: (c.data['regularity'] as String?) ?? '',
      status: c.data['status'] as String?,
    );
  }

  /// **SAF + deterministik faz çıkarımı.** Luteal ~14 gün varsayımıyla
  /// ovülasyon = uzunluk − 14. Aralık dışı uzunluklar [21,40]'a sıkıştırılır.
  static CyclePhase phaseOn(CycleProfile p, DateTime day) {
    final len = p.cycleLength.clamp(21, 40);
    final start = DateTime(p.lastPeriodStart.year, p.lastPeriodStart.month,
        p.lastPeriodStart.day);
    final target = DateTime(day.year, day.month, day.day);
    var dayInCycle = target.difference(start).inDays % len;
    if (dayInCycle < 0) dayInCycle += len;

    final ovulation = len - 14;
    if (dayInCycle <= 4) return CyclePhase.menstrual;
    if (dayInCycle < ovulation - 1) return CyclePhase.follicular;
    if (dayInCycle <= ovulation + 1) return CyclePhase.ovulation;
    return CyclePhase.luteal;
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Üretim provider'ı.
final cycleBrainControllerProvider = Provider<CycleBrainController>(
  (ref) => CycleBrainController(ref.watch(brainServiceProvider)),
);

/// Kayıtlı döngü profili (FutureProvider) — opt-in yoksa null.
final cycleProfileProvider = FutureProvider<CycleProfile?>(
  (ref) => ref.watch(cycleBrainControllerProvider).profile(),
);
