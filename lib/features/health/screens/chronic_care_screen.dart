import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/chronic` — Kronik takip (Gümüş Erik, UI-04). Düzenli ilaç, ölçüm
/// ve tahlil takibi için dört gerçek-veri yüzeyini satırlarda toplar. Her satır
/// gerçek provider'dan beslenir (medsManagementProvider /
/// bodyMeasurementsProvider / bloodworkEntriesProvider); veri yoksa dürüst
/// boş-durum metni gösterir. Tahlil kaynağı bloodworkEntriesProvider'dır
/// (kullanıcı girişinin gerçek deposu). Ekleme ve değiştirme sohbette.
class ChronicCareScreen extends ConsumerWidget {
  const ChronicCareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final medsState = ref.watch(medsManagementProvider);
    final measurementsAsync = ref.watch(bodyMeasurementsProvider);
    final bloodworkAsync = ref.watch(bloodworkEntriesProvider);

    // İlaçlar: veri varsa günlük şemaya, boşsa yönetime gider.
    final activeCount = medsState.items.where((m) => m.isActive).length;
    final String medsLine;
    if (medsState.isLoading && medsState.items.isEmpty) {
      medsLine = l10n.loading;
    } else if (medsState.error != null) {
      medsLine = l10n.genericError;
    } else if (activeCount > 0) {
      medsLine = l10n.chronicMedsCount('$activeCount');
    } else {
      medsLine = l10n.chronicEmptyMeds;
    }

    final measurementsLine = measurementsAsync.when(
      data: (records) {
        if (records.isEmpty) return l10n.chronicEmptyMeasurements;
        var latest = records.first;
        for (final r in records) {
          if (r.date.isAfter(latest.date)) latest = r;
        }
        return l10n.chronicMeasurementsLast(
          DateFormat.yMMMd().format(latest.date),
        );
      },
      loading: () => l10n.loading,
      error: (_, _) => l10n.genericError,
    );

    final bloodworkLine = bloodworkAsync.when(
      data: (entries) {
        final dates = <DateTime>[];
        for (final row in entries) {
          final d = DateTime.tryParse((row['date'] as String?) ?? '');
          if (d != null) dates.add(d);
        }
        if (dates.isEmpty) return l10n.chronicEmptyBloodwork;
        // Kayıtlar belirteç satırı bazlı; "N tahlil" için gün bazında say.
        final panelDays = <DateTime>{
          for (final d in dates) DateTime(d.year, d.month, d.day),
        };
        var latestDay = panelDays.first;
        for (final d in panelDays) {
          if (d.isAfter(latestDay)) latestDay = d;
        }
        return l10n.chronicBloodworkSummary(
          '${panelDays.length}',
          DateFormat.yMMMd().format(latestDay),
        );
      },
      loading: () => l10n.loading,
      error: (_, _) => l10n.genericError,
    );

    return LifeScreenScaffold(
      title: s.chronicTitle,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          Text(s.chronicIntro, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space4),
          HealthRows(
            rows: [
              LifeRow(
                key: const ValueKey('chronic-meds'),
                title: l10n.healthMedsSupplementMenu,
                subtitle: medsLine,
                onTap: () => context.push(
                  activeCount > 0
                      ? '/health/medications'
                      : '/health/meds/manage',
                ),
              ),
              LifeRow(
                key: const ValueKey('chronic-body'),
                title: l10n.healthBodyMenu,
                subtitle: measurementsLine,
                onTap: () => context.push('/health/body-measurements'),
              ),
              LifeRow(
                key: const ValueKey('chronic-bloodwork'),
                title: l10n.healthBloodworkMenu,
                subtitle: bloodworkLine,
                onTap: () => context.push('/health/bloodwork'),
              ),
              LifeRow(
                key: const ValueKey('chronic-timeline'),
                title: l10n.healthTimelineMenu,
                subtitle: l10n.healthTimelineMenuSub,
                divider: false,
                onTap: () => context.push('/health/timeline'),
              ),
            ],
          ),
          HealthFooter(chatLabel: s.chatAddOrChange),
        ],
      ),
    );
  }
}
