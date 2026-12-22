import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// FutureProvider reading the persisted bloodwork entries (raw `{markerId,
/// value, date}` maps) from the write repo's Hive box. Co-located with its
/// only consumer.
final bloodworkEntriesProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  ref.watch(appRefreshProvider); // account change: read again
  final repo = ref.watch(healthWriteRepositoryProvider);
  return repo.getBloodworkEntries();
});

/// `/health/bloodwork` — every marker the user has actually logged, resolved
/// against the [kBloodMarkers] catalog for its name, unit, reference range and
/// status colour. Honest empty state until the first entry; unknown marker ids
/// or non-numeric values are skipped rather than fabricated.
class BloodworkScreen extends ConsumerWidget {
  const BloodworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(bloodworkEntriesProvider);
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthBloodworkTopBarLabel,
        sync: SyncStatus.synced,
      ),
      floatingAction: FloatingActionButton(
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).bgPrimary,
        elevation: 0,
        tooltip: l10n.healthBloodworkEntryTitle,
        onPressed: () async {
          await context.push('/health/bloodwork/entry');
          // v2 kapı-3: kayıt ekranından dönünce marker listesi tazelenir (denetim 2026-07-29)
          ref.invalidate(bloodworkEntriesProvider);
        },
        child: const Icon(Icons.add),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.healthAllMarkersTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: LifeTokens.space5),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              message: l10n.healthAnalyticsLoadError,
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
                BloodMarker? marker;
                for (final m in kBloodMarkers) {
                  if (m.id == markerId) {
                    marker = m;
                    break;
                  }
                }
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
                return EmptyState(
                  message: l10n.healthBloodworkEmpty,
                  icon: Icons.science_outlined,
                );
              }
              entries.sort((a, b) => b.date.compareTo(a.date));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                // v2 E-bağla (denetim 2026-07-29): /health/bloodwork/marker/:id
                // ekranı (trend grafiği + geçmiş) yazılmıştı ama HİÇBİR
                // yerden tıklanmıyordu — satırlar artık oraya götürüyor.
                children: [
                  for (final e in entries)
                    InkWell(
                      onTap: () => context.push(
                        '/health/bloodwork/marker/${e.marker.id}',
                      ),
                      child: _BloodworkRow(entry: e),
                    ),
                ],
              );
            },
          ),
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

class _BloodworkRow extends StatelessWidget {
  final _BloodworkEntryView entry;
  const _BloodworkRow({required this.entry});

  static String _fmt(double v) => v.toStringAsFixed(v < 10 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final m = entry.marker;
    final status = m.statusFor(entry.value);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: status.colorOf(LifePalette.of(context)),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.nameOf(AppLocalizations.of(context)!),
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_fmt(m.refLow)}–${_fmt(m.refHigh)} ${m.unit}'
                  ' · ${DateFormat.yMMMd(AppLocalizations.of(context)!.localeName).format(entry.date)}',
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_fmt(entry.value)} ${m.unit}',
            style: LifeType.body(context).copyWith(
              fontWeight: FontWeight.w600,
              color: status.colorOf(LifePalette.of(context)),
            ),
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
