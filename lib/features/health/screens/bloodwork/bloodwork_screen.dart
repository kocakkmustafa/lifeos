import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// FutureProvider reading the persisted bloodwork entries (raw `{markerId,
/// value, date}` maps) from the write repo's Hive box. Co-located with its
/// consumers.
final bloodworkEntriesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final repo = ref.watch(healthWriteRepositoryProvider);
  return repo.getBloodworkEntries();
});

/// Status tone from the palette (marker detail uses the same mapping).
Color bloodStatusTone(LifePalette p, BloodMarkerStatus s) => switch (s) {
  BloodMarkerStatus.low => p.domainEducation,
  BloodMarkerStatus.optimal => p.success,
  BloodMarkerStatus.borderline => p.warning,
  BloodMarkerStatus.high => p.danger,
};

String bloodFmt(double v) => v.toStringAsFixed(v < 10 ? 1 : 0);

/// `/health/bloodwork` (LIFE-UI-04) — every marker the user has logged,
/// resolved against the [kBloodMarkers] catalog. Read-only: new values are
/// added in chat. Honest empty state until the first entry; unknown marker ids
/// or non-numeric values are skipped rather than fabricated.
class BloodworkScreen extends ConsumerWidget {
  const BloodworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final async = ref.watch(bloodworkEntriesProvider);
    return LifeScreenScaffold(
      title: l10n.healthBloodworkMenu,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => LifeCard(
              child: EmptyState(
                icon: Icons.error_outline,
                message: l10n.healthAnalyticsLoadError,
              ),
            ),
            data: (rows) {
              final entries = <_BloodworkEntryView>[];
              for (final row in rows) {
                final markerId = row['markerId'] as String?;
                final rawValue = row['value'];
                final dateStr = row['date'] as String?;
                if (markerId == null || rawValue is! num || dateStr == null) {
                  continue;
                }
                final marker = findMarker(markerId);
                final date = DateTime.tryParse(dateStr);
                if (marker == null || date == null) continue;
                entries.add(
                  _BloodworkEntryView(
                    marker: marker,
                    value: rawValue.toDouble(),
                    date: date,
                  ),
                );
              }
              if (entries.isEmpty) {
                return LifeCard(
                  child: EmptyState(
                    message: l10n.healthBloodworkEmpty,
                    icon: Icons.science_outlined,
                  ),
                );
              }
              entries.sort((a, b) => b.date.compareTo(a.date));
              final out = entries
                  .where(
                    (e) => switch (e.marker.statusFor(e.value)) {
                      BloodMarkerStatus.low || BloodMarkerStatus.high => true,
                      _ => false,
                    },
                  )
                  .toList();
              final rest = entries.where((e) => !out.contains(e)).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LifeHeroCard(
                    label: s.bloodLastTest(
                      healthShortDate(context, entries.first.date),
                    ),
                    value: '${entries.length} ${s.bloodValuesWord}',
                    caption: s.bloodOutOfRangeCaption(out.length),
                  ),
                  const SizedBox(height: 16),
                  if (out.isNotEmpty) ...[
                    HealthSectionLabel(s.bloodOutOfRangeSection),
                    _EntryList(entries: out),
                    const SizedBox(height: 16),
                  ],
                  if (rest.isNotEmpty) ...[
                    if (out.isNotEmpty) HealthSectionLabel(s.bloodOtherSection),
                    _EntryList(entries: rest),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAdd),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}

class _BloodworkEntryView {
  final BloodMarker marker;
  final double value;
  final DateTime date;
  const _BloodworkEntryView({
    required this.marker,
    required this.value,
    required this.date,
  });
}

class _EntryList extends StatelessWidget {
  final List<_BloodworkEntryView> entries;
  const _EntryList({required this.entries});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            Builder(
              builder: (context) {
                final e = entries[i];
                final m = e.marker;
                final status = m.statusFor(e.value);
                final tone = bloodStatusTone(p, status);
                final arrow = switch (status) {
                  BloodMarkerStatus.high => '↑ ',
                  BloodMarkerStatus.low => '↓ ',
                  _ => '',
                };
                return LifeRow(
                  title: m.nameOf(l10n),
                  subtitle:
                      '${s.bloodReference(bloodFmt(m.refLow), bloodFmt(m.refHigh), m.unit)}'
                      ' · ${healthShortDate(context, e.date)}',
                  onTap: () => context.push('/health/bloodwork/marker/${m.id}'),
                  divider: i < entries.length - 1,
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${bloodFmt(e.value)} ${m.unit}',
                        style: LifeType.numInline(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '$arrow${status.labelOf(l10n)}',
                        style: LifeType.numCaption(
                          context,
                        ).copyWith(color: tone, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Panel detail — for now forwards to the marker list screen.
class BloodworkPanelScreen extends StatelessWidget {
  final String panelId;
  const BloodworkPanelScreen({super.key, required this.panelId});

  @override
  Widget build(BuildContext context) => const BloodworkScreen();
}
