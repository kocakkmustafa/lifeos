import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';

/// `/health/biology` — vitaller (Gümüş Erik, UI-04). Yalnız okur: kullanıcının
/// kaydettiği biyometrik okumalar (`latestVitalsProvider`). Ölçüm ekleme
/// sohbette. Etiketi çözülemeyen anahtar çizilmez (yanlış etiket yok).
class BiologyDetailScreen extends ConsumerWidget {
  const BiologyDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final vitalsAsync = ref.watch(latestVitalsProvider);
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context)!;

    return LifeScreenScaffold(
      title: s.areaBiology,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          HealthSectionLabel(s.vitals),
          vitalsAsync.when(
            data: (vitals) {
              final labelled = <(BiometricReading, String)>[
                for (final v in vitals)
                  if (_label(l10n, v.metricKey) case final label?) (v, label),
              ];
              if (labelled.isEmpty) return HealthNote(s.vitalsEmpty);
              return HealthRows(
                rows: [
                  for (var i = 0; i < labelled.length; i++)
                    LifeRow(
                      title: labelled[i].$2,
                      // Ölçüm tarihi zorunlu: eski değer güncel sanılmasın.
                      subtitle: l10n.healthBodyCompLatest(
                        DateFormat.yMMMd(
                          locale,
                        ).format(labelled[i].$1.timestamp),
                      ),
                      value: '${labelled[i].$1.value} ${labelled[i].$1.unit}'
                          .trim(),
                      divider: i < labelled.length - 1,
                    ),
                ],
              );
            },
            loading: () => healthLoading(context),
            error: (e, _) {
              debugPrint('biology vitals load failed: $e');
              return HealthNote(s.loadError);
            },
          ),
          HealthSectionLabel(s.areaBloodwork),
          HealthRows(
            rows: [
              LifeRow(
                title: s.areaBloodwork,
                subtitle: s.areaBloodworkSub,
                divider: false,
                onTap: () => context.push('/health/bloodwork'),
              ),
            ],
          ),
          HealthFooter(chatLabel: s.chatAsk),
        ],
      ),
    );
  }

  /// Metrik anahtarı → etiket; tanınmayan anahtarda `null` (satır atlanır).
  String? _label(AppLocalizations l10n, String metricKey) =>
      switch (metricKey) {
        'heart_rate' => l10n.healthVitalHeartRate,
        'resting_hr' => l10n.healthVitalRestingHr,
        'hrv_rmssd' => l10n.healthConnectMetricHrv,
        'systolic_bp' => l10n.healthVitalSystolic,
        'diastolic_bp' => l10n.healthVitalDiastolic,
        'spo2' => l10n.healthVitalBloodOxygen,
        'body_temp' => l10n.healthVitalBodyTemp,
        'blood_glucose' => l10n.healthVitalBloodGlucose,
        _ => null,
      };
}
