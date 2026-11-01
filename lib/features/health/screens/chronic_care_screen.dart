import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/domain/state/meds_management_state.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/chronic` — v2 LOOP7 WP3 (7.2) "Kronik takip" odak ekranı.
///
/// Düzenli ilaç/ölçüm/tahlil takibi yapan kullanıcılar için MEVCUT dört
/// gerçek-veri yüzeyini (ilaç yönetimi, vücut ölçümleri, tahliller, sağlık
/// zaman çizelgesi) tek odak ekranında toplar. Kapsam BİLİNÇLİ olarak dar
/// tutuldu: keşifte ayrı bir "semptom günlüğü" YOKTUR (health_logs teknik
/// tanı logu tutar, semptom günlüğü değil) — bu yüzden burada uydurma bir
/// semptom yüzeyi AÇILMAZ; semptom günlüğü v2.1 kapsamına ayrı not düşüldü.
///
/// Her kart GERÇEK provider verisiyle beslenir (medsManagementProvider /
/// bodyMeasurementsProvider / bloodworkEntriesProvider); veri yoksa dürüst
/// boş-durum metni gösterir — hiçbir kart uydurma sayı/tarih üretmez.
/// DİKKAT: tahlil kaynağı bloodworkEntriesProvider'dır (kullanıcı girişinin
/// GERÇEK deposu) — bloodTestsProvider/getBloodTests yolu hiç yazılmayan
/// boş depodur (WP1 keşfi; mühür-öncesi düzeltme).
class ChronicCareScreen extends ConsumerWidget {
  const ChronicCareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final medsState = ref.watch(medsManagementProvider);
    final measurementsAsync = ref.watch(bodyMeasurementsProvider);
    final bloodworkAsync = ref.watch(bloodworkEntriesProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.chronicTitle, sync: SyncStatus.synced),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            l10n.chronicTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 8),
          Text(l10n.chronicIntro, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space5),
          _medsCard(context, l10n, medsState),
          const SizedBox(height: LifeTokens.space4),
          _measurementsCard(context, l10n, measurementsAsync),
          const SizedBox(height: LifeTokens.space4),
          _bloodworkCard(context, l10n, bloodworkAsync),
          const SizedBox(height: LifeTokens.space4),
          _timelineCard(context, l10n),
        ],
      ),
    );
  }

  // ── Kart kabuğu — ikon + başlık + ok; kartın tamamı [route]'a gider. ────

  Widget _cardShell(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
    required Widget body,
  }) {
    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgElevated,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: LifePalette.of(context).domainHealth,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: LifeType.h2(context).copyWith(fontSize: 16),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 8),
            body,
          ],
        ),
      ),
    );
  }

  Widget _staticSub(BuildContext context, String text) =>
      Text(text, style: LifeType.caption(context).copyWith(fontSize: 12.5));

  Widget _dataLine(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: LifeType.body(
        context,
      ).copyWith(fontSize: 13.5, color: LifePalette.of(context).inkSecondary),
    ),
  );

  // ── 1. İlaçlar — medsManagementProvider'dan GERÇEK aktif ilaç sayısı. ───
  // Veri varsa günlük şemaya (/health/medications), boşsa doğrudan ekleme
  // yönetimine (/health/meds/manage) yönlendirir — tek tıklanabilir kart.

  Widget _medsCard(
    BuildContext context,
    AppLocalizations l10n,
    MedsManagementState state,
  ) {
    final activeCount = state.items.where((m) => m.isActive).length;
    final route = activeCount > 0
        ? '/health/medications'
        : '/health/meds/manage';

    final String line;
    if (state.isLoading && state.items.isEmpty) {
      line = l10n.loading;
    } else if (state.error != null) {
      line = l10n.genericError;
    } else if (activeCount > 0) {
      line = l10n.chronicMedsCount('$activeCount');
    } else {
      line = l10n.chronicEmptyMeds;
    }

    return _cardShell(
      context,
      icon: Icons.medication_outlined,
      title: l10n.healthMedsSupplementMenu,
      route: route,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _staticSub(context, l10n.healthMedsSupplementMenuSub),
          _dataLine(context, line),
        ],
      ),
    );
  }

  // ── 2. Ölçümler — bodyMeasurementsProvider'dan GERÇEK son ölçüm tarihi. ──

  Widget _measurementsCard(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<BodyMeasurementRecord>> measurementsAsync,
  ) {
    return _cardShell(
      context,
      icon: Icons.straighten,
      title: l10n.healthBodyMenu,
      route: '/health/body-measurements',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _staticSub(context, l10n.healthBodyMenuSub),
          measurementsAsync.when(
            data: (records) {
              if (records.isEmpty) {
                return _dataLine(context, l10n.chronicEmptyMeasurements);
              }
              final latest = records.reduce(
                (a, b) => a.date.isAfter(b.date) ? a : b,
              );
              return _dataLine(
                context,
                l10n.chronicMeasurementsLast(
                  DateFormat.yMMMd().format(latest.date),
                ),
              );
            },
            loading: () => _dataLine(context, l10n.loading),
            error: (e, _) => _dataLine(context, l10n.genericError),
          ),
        ],
      ),
    );
  }

  // ── 3. Tahliller — bloodworkEntriesProvider'dan (kullanıcı girişinin
  // GERÇEK deposu; ham {markerId, value, date} map'leri) kayıt sayısı + son
  // tarih. bloodTestsProvider hiç yazılmayan boş depoyu okur — kullanılmaz.

  Widget _bloodworkCard(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<Map<String, dynamic>>> bloodworkAsync,
  ) {
    return _cardShell(
      context,
      icon: Icons.science_outlined,
      title: l10n.healthBloodworkMenu,
      route: '/health/bloodwork',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _staticSub(context, l10n.healthBloodworkMenuSub),
          bloodworkAsync.when(
            data: (entries) {
              final dates = <DateTime>[];
              for (final row in entries) {
                final d = DateTime.tryParse((row['date'] as String?) ?? '');
                if (d != null) dates.add(d);
              }
              if (dates.isEmpty) {
                return _dataLine(context, l10n.chronicEmptyBloodwork);
              }
              // Mühür P2-1: kayıtlar marker-satırı bazlı (8 marker'lı tek
              // tahlil = 8 satır) — "N kayıtlı tahlil" etiketi için GÜN
              // bazında tekilleştir (aynı günün satırları tek panel sayılır).
              final panelDays = <DateTime>{
                for (final d in dates) DateTime(d.year, d.month, d.day),
              };
              final latest = panelDays.reduce((a, b) => a.isAfter(b) ? a : b);
              return _dataLine(
                context,
                l10n.chronicBloodworkSummary(
                  '${panelDays.length}',
                  DateFormat.yMMMd().format(latest),
                ),
              );
            },
            loading: () => _dataLine(context, l10n.loading),
            error: (e, _) => _dataLine(context, l10n.genericError),
          ),
        ],
      ),
    );
  }

  // ── 4. Zaman çizelgesi — sabit navigasyon satırı, uydurma metrik yok. ───
  // healthMilestonesProvider her zaman boş liste döndüren bir taslak
  // (bkz. health_providers_v2.dart) — gerçek toplulaştırma bağlanana kadar
  // burada sahte bir "0 kayıt" göstermek yerine sabit açıklama kullanılır.

  Widget _timelineCard(BuildContext context, AppLocalizations l10n) {
    return _cardShell(
      context,
      icon: Icons.timeline_outlined,
      title: l10n.healthTimelineMenu,
      route: '/health/timeline',
      body: _staticSub(context, l10n.healthTimelineMenuSub),
    );
  }
}
