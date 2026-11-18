import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';

/// `/health/body-measurements` — çevre ölçüleri (bel, kalça, göğüs, kol).
/// Gümüş Erik (UI-04): gerçek [bodyMeasurementsProvider]'ı yalnız okur; değer
/// uydurmaz. Ölçüm ekleme sohbette.
class BodyMeasurementsScreen extends ConsumerWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(bodyMeasurementsProvider);
    return LifeScreenScaffold(
      title: s.bodyTitle,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          async.when(
            loading: () => healthLoading(context),
            error: (_, _) => HealthNote(l10n.healthAnalyticsLoadError),
            data: (records) {
              final sorted = [...records]
                ..sort((a, b) => b.date.compareTo(a.date));
              final cards = [
                for (final r in sorted)
                  if (_parts(l10n, r).isNotEmpty) _MeasurementCard(record: r),
              ];
              if (cards.isEmpty) return HealthNote(s.bodyNone);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in cards) ...[c, const SizedBox(height: 12)],
                ],
              );
            },
          ),
          HealthFooter(chatLabel: s.chatAdd),
        ],
      ),
    );
  }
}

/// Kayıtta girilen her çevre ölçüsü; boş alan sıfır diye gösterilmez.
List<(String, double)> _parts(AppLocalizations l10n, BodyMeasurementRecord r) =>
    [
      if (r.waistCm != null) (l10n.healthMeasureWaist, r.waistCm!),
      if (r.hipsCm != null) (l10n.healthMeasureHip, r.hipsCm!),
      if (r.chestCm != null) (l10n.healthMeasureChest, r.chestCm!),
      if (r.leftArmCm != null) (l10n.healthMeasureArm, r.leftArmCm!),
    ];

class _MeasurementCard extends StatelessWidget {
  const _MeasurementCard({required this.record});
  final BodyMeasurementRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parts = _parts(l10n, record);
    return LifeCard(
      title: DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).format(record.date),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          for (var i = 0; i < parts.length; i++)
            LifeRow(
              title: parts[i].$1,
              value: '${parts[i].$2.toStringAsFixed(1)} cm',
              divider: i < parts.length - 1,
            ),
        ],
      ),
    );
  }
}
