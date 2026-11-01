import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/biology` — Claude Design V2.
///
/// Hero: serif başlık + italic AI line. 4 bölüm: vital trendler, kan
/// paneli özeti, besin paneli, sağlık kayıtları.
///
/// v2 L-043: "vital trendler" bölümü `vitals` Hive anahtarını okuyordu; o
/// anahtara YAZAN kod yoktu → yapısal olarak kalıcı boş. Artık kullanıcının
/// gerçekten kaydettiği biyometrik okumaları (`saveBiometric`) gösterir.
class BiologyDetailScreen extends ConsumerWidget {
  const BiologyDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(latestVitalsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthBiologyTopBarLabel,
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: AppLocalizations.of(context)!.healthLogVitalTitle,
            child: InkWell(
              onTap: () => showVitalLogSheet(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.healthBiologyVitalsHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.healthVitalTrendsTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.healthVitalTrendsHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          vitalsAsync.when(
            data: (vitals) {
              // Etiketi çözülemeyen anahtar ÇİZİLMEZ — yorumun söylediği
              // buydu, kod ise bilinmeyeni "Kalp atışı" diye gösteriyordu.
              // Sağlık verisinde yanlış etiket, boş satırdan çok daha kötü.
              final labelled = <(BiometricReading, String)>[
                for (final v in vitals)
                  if (_label(context, v.metricKey) case final label?)
                    (v, label),
              ];
              if (labelled.isEmpty) {
                return EmptyState(
                  icon: Icons.favorite_border,
                  message: AppLocalizations.of(context)!.healthNoVitalsYet,
                  cta: AppLocalizations.of(context)!.healthLogVitalTitle,
                  onCta: () => showVitalLogSheet(context, ref),
                );
              }
              return Column(
                children: [
                  for (final entry in labelled)
                    _vitalRow(context, entry.$1, entry.$2),
                ],
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            ),
            error: (e, _) {
              debugPrint('biology vitals load failed: $e');
              return Text(
                AppLocalizations.of(context)!.genericError,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).danger),
              );
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.healthBloodPanelHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          EmptyState(
            icon: Icons.bloodtype_outlined,
            message: AppLocalizations.of(context)!.healthNoBloodPanelYet,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.healthNutrientPanelHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          EmptyState(
            icon: Icons.science_outlined,
            message: AppLocalizations.of(context)!.healthNoNutrientPanelYet,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.healthRecordsHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.healthAllergies,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context)!.healthNotRecorded,
                        style: LifeType.caption(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vitalRow(BuildContext context, BiometricReading v, String label) {
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  // ÖLÇÜM TARİHİ zorunlu: bu ekran "en son" kaydı gösteriyor
                  // ve pencere 2020'ye kadar açık. Tarihsiz gösterilen 18 ay
                  // önceki bir tansiyon/şeker değeri GÜNCEL sanılır — sağlık
                  // uygulamasında yanıltıcı veri.
                  Text(
                    AppLocalizations.of(context)!.healthBodyCompLatest(
                      DateFormat.yMMMd(locale).format(v.timestamp),
                    ),
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                  ),
                ],
              ),
            ),
            Text(
              '${v.value}',
              style: LifeType.numCaption(
                context,
              ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Text(v.unit, style: LifeType.caption(context)),
          ],
        ),
      ),
    );
  }

  /// Metrik anahtarı → yerelleştirilmiş etiket; tanınmayan anahtarda `null`.
  ///
  /// Eski sürüm tanımadığı türde `type.name` (ham İngilizce enum adı)
  /// döndürüyordu — 10 dilli uygulamada dil sızıntısı. İlk düzeltmede
  /// `_ => healthVitalHeartRate` yazmıştım: yorumu "satır çizilmez" diyordu
  /// ama kod bilinmeyen bir anahtarı (ör. yeni eklenen `blood_glucose`)
  /// "Kalp atışı" diye ETİKETLERDİ. Sağlık verisinde yanlış etiket, boş
  /// satırdan çok daha kötü — artık `null` döner ve çağıran satırı atlar.
  String? _label(BuildContext context, String metricKey) {
    final l10n = AppLocalizations.of(context)!;
    return switch (metricKey) {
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
}
