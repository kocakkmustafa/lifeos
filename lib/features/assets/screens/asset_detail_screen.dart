import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/currency_sign.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

/// `/assets/:id` — Gümüş Erik Varlık ayrıntısı (LIFE-UI-05, tuval Varlik1).
///
/// Okuma ekranı: ad ve tür, araçta kilometre kahramanı, yaklaşan işler,
/// kayıtlar ve bilgiler. Düzenleme, silme, kilometre güncelleme ve kayıt
/// ekleme formları kalktı; varlık yazımı sohbetin yazabildiği bir tür
/// değildir, bu yüzden "Sohbette sor" bağlantısı var. Bakım şablonlarını
/// kurma tek dokunuşluk bir eylemdir ve ekranda kalır.
class AssetDetailScreen extends ConsumerWidget {
  final String id;
  const AssetDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final detailAsync = ref.watch(assetDetailProvider(id));

    return LifeScreenScaffold(
      title: l10n.assetsTitle,
      showBack: true,
      child: detailAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: p.accent)),
        error: (e, _) => Center(
          child: Text(
            '—',
            style: LifeType.body(context).copyWith(color: p.inkSecondary),
          ),
        ),
        data: (d) {
          if (d == null) {
            return Center(
              child: Text(
                s.assetsNotFound,
                style: LifeType.body(context).copyWith(color: p.inkSecondary),
              ),
            );
          }
          return _content(context, ref, l10n, s, d);
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    LifeStrings s,
    AssetDetailView detail,
  ) {
    final asset = detail.asset;
    final open = ref.watch(openChoicesProvider).value ?? OpenChoices.none;
    final waits = open.withoutCommon('thing', asset.id);
    final dueItems = (ref.watch(assetDueItemsProvider).value ?? const [])
        .where((d) => d.assetId == asset.id)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        _header(context, l10n, s, asset, dueItems, waits: waits),
        const SizedBox(height: LifeTokens.space4),
        LifeCard(
          title: s.assetsDetailUpcoming,
          child: Column(
            children: _reminders(context, ref, l10n, s, asset, dueItems),
          ),
        ),
        const SizedBox(height: LifeTokens.space4),
        LifeCard(
          title: s.assetsDetailRecords,
          child: Column(children: _records(context, l10n, s, detail, open)),
        ),
        if (!waits)
          ..._info(context, l10n, s, asset, _savedSign(detail.currency)),
        const SizedBox(height: LifeTokens.space4),
        LifeChatLink(label: s.chatAsk),
      ],
    );
  }

  // ── Üst bölüm ──────────────────────────────────────────────────────

  Widget _header(
    BuildContext context,
    AppLocalizations l10n,
    LifeStrings s,
    PhysicalAssetData asset,
    List<AssetDueItem> dueItems, {
    required bool waits,
  }) {
    final p = LifePalette.of(context);
    final parts = <String>[
      _kindLabel(l10n, asset.kind),
      if (asset.make != null && asset.make!.isNotEmpty) asset.make!,
      if (asset.model != null && asset.model!.isNotEmpty) asset.model!,
      if (asset.modelYear != null) '${asset.modelYear}',
    ];
    final nextKm = [
      for (final d in dueItems)
        if (d.kmRemaining != null) d.kmRemaining!,
    ]..sort();
    final showKm = asset.kind == 'vehicle' && asset.mileageKm != null && !waits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeCard(
          title: asset.name,
          child: Text(
            parts.join(' · '),
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        ),
        if (showKm) ...[
          const SizedBox(height: LifeTokens.space4),
          LifeHeroCard(
            label: s.assetsKvMileage,
            value: '${lifeGrouped(asset.mileageKm!.round())} km',
            caption: nextKm.isEmpty
                ? null
                : l10n.assetsKmRemaining(nextKm.first.round()),
          ),
        ],
        OpenChoiceOf(form: 'thing', rowId: asset.id),
      ],
    );
  }

  // ── Yaklaşan ───────────────────────────────────────────────────────

  List<Widget> _reminders(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    LifeStrings s,
    PhysicalAssetData asset,
    List<AssetDueItem> dueItems,
  ) {
    final p = LifePalette.of(context);
    if (dueItems.isEmpty) {
      return [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.assetsRemindersEmpty,
            style: LifeType.body(context).copyWith(color: p.inkSecondary),
          ),
        ),
        if (asset.kind == 'vehicle')
          LifeRow(
            title: l10n.assetsApplyTemplates,
            subtitle: l10n.assetsApplyTemplatesSub,
            divider: false,
            onTap: () async {
              await ref
                  .read(assetsRepositoryProvider)
                  .applyMaintenanceTemplates(asset.id);
              ref.invalidate(assetDetailProvider(asset.id));
              ref.invalidate(assetDueItemsProvider);
              // Şablonlar uzak vadeli olduğundan liste değişmeyebilir —
              // kurulumu dürüstçe söyle.
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.assetsApplyTemplatesDone)),
                );
              }
            },
          ),
      ];
    }
    return [
      for (var i = 0; i < dueItems.length; i++)
        _reminderRow(
          context,
          l10n,
          dueItems[i],
          divider: i < dueItems.length - 1,
        ),
    ];
  }

  Widget _reminderRow(
    BuildContext context,
    AppLocalizations l10n,
    AssetDueItem item, {
    required bool divider,
  }) {
    final label = switch (item.reminderKind) {
      'warranty' => l10n.assetsReminderWarranty,
      'insurance' => l10n.assetsReminderInsurance,
      'oil_change' => l10n.assetsReminderKindOilChange,
      'inspection' => l10n.assetsReminderKindInspection,
      'tire_seasonal' => l10n.assetsReminderKindTireSeasonal,
      'battery_12v' => l10n.assetsReminderKindBattery12v,
      'brake_fluid' => l10n.assetsReminderKindBrakeFluid,
      'service' => l10n.assetsReminderKindService,
      _ =>
        item.customTitle.isNotEmpty
            ? item.customTitle
            : l10n.assetsReminderKindCustom,
    };
    String? metric;
    if (item.status == AssetDueStatus.due) {
      metric = l10n.assetsDueBadge;
    } else if (item.dueInDays != null) {
      metric = l10n.assetsDueInDays(item.dueInDays!);
    } else if (item.kmRemaining != null) {
      metric = l10n.assetsKmRemaining(item.kmRemaining!.round());
    }
    return _DetailRow(title: label, value: metric, divider: divider);
  }

  // ── Kayıtlar ───────────────────────────────────────────────────────

  List<Widget> _records(
    BuildContext context,
    AppLocalizations l10n,
    LifeStrings s,
    AssetDetailView detail,
    OpenChoices open,
  ) {
    final records = detail.records, costs = detail.costs;
    final symbol = _savedSign(detail.currency);
    // A told cost is kept in dollars when no currency was chosen.
    final told = currencySign(detail.currency ?? 'USD');
    if (records.isEmpty && costs.isEmpty) {
      return [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.assetsRecordsEmpty,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ),
      ];
    }
    final rows =
        <
          ({
            String date,
            String title,
            String subtitle,
            String? value,
            String? record,
          })
        >[
          for (final r in records)
            (
              date: r.date,
              title: _recordTypeLabel(l10n, r.type),
              subtitle: [
                _date(context, r.date),
                if (r.financeTxId != null) s.assetsInFinance,
                if (r.odometerKm != null)
                  '${lifeGrouped(r.odometerKm!.round())} km',
              ].join(' · '),
              value:
                  r.amount == null || open.withoutCommon('thing_service', r.id)
                  ? null
                  : _money(-r.amount!.abs(), symbol),
              record: r.id,
            ),
          for (final c in costs)
            (
              date: c.date,
              title: c.note.isEmpty ? s.assetsInFinance : c.note,
              subtitle: [
                _date(context, c.date),
                if (c.note.isNotEmpty) s.assetsInFinance,
              ].join(' · '),
              value: _money(-c.amount, told),
              record: null,
            ),
        ];
    // Both come newest first: one list by day, the order of a day kept.
    mergeSort(rows, compare: (a, b) => b.date.compareTo(a.date));
    return [
      for (final (i, r) in rows.indexed) ...[
        _DetailRow(
          title: r.title,
          subtitle: r.subtitle,
          value: r.value,
          divider: i < rows.length - 1,
        ),
        if (r.record case final id?)
          OpenChoiceOf(
            form: 'thing_service',
            rowId: id,
            padding: const EdgeInsets.symmetric(vertical: 8),
          ),
      ],
    ];
  }

  // ── Bilgiler ───────────────────────────────────────────────────────

  List<Widget> _info(
    BuildContext context,
    AppLocalizations l10n,
    LifeStrings s,
    PhysicalAssetData asset,
    String symbol,
  ) {
    final rows = <MapEntry<String, String>>[
      if (asset.purchaseDate != null)
        MapEntry(s.assetsKvPurchaseDate, _date(context, asset.purchaseDate!)),
      if (asset.purchaseCost != null)
        MapEntry(s.assetsKvPurchaseCost, _money(asset.purchaseCost!, symbol)),
      if (asset.warrantyUntil != null)
        MapEntry(s.assetsKvWarranty, _date(context, asset.warrantyUntil!)),
      if (asset.insuranceRenewal != null)
        MapEntry(s.assetsKvInsurance, _date(context, asset.insuranceRenewal!)),
      if (asset.serialNo != null && asset.serialNo!.isNotEmpty)
        MapEntry(s.assetsKvSerial, asset.serialNo!),
      if (asset.fuelType != null && asset.fuelType!.isNotEmpty)
        MapEntry(s.assetsKvFuel, _fuelLabel(l10n, asset.fuelType!)),
    ];
    if (rows.isEmpty) return const [];
    return [
      const SizedBox(height: LifeTokens.space4),
      LifeCard(
        title: s.assetsDetailInfo,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++)
              _DetailRow(
                title: rows[i].key,
                value: rows[i].value,
                divider: i < rows.length - 1,
              ),
          ],
        ),
      ),
    ];
  }

  static String _date(BuildContext context, String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(d);
  }

  static String _kindLabel(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'vehicle' => l10n.assetsKindVehicle,
        'appliance' => l10n.assetsKindAppliance,
        'electronics' => l10n.assetsKindElectronics,
        _ => l10n.assetsKindOther,
      };

  static String _fuelLabel(AppLocalizations l10n, String fuel) =>
      switch (fuel) {
        'gasoline' => l10n.assetsFuelGasoline,
        'diesel' => l10n.assetsFuelDiesel,
        'lpg' => l10n.assetsFuelLpg,
        'hybrid' => l10n.assetsFuelHybrid,
        'ev' => l10n.assetsFuelEv,
        _ => l10n.assetsFuelOther,
      };

  static String _recordTypeLabel(AppLocalizations l10n, String type) =>
      switch (type) {
        'service' => l10n.assetsRecordTypeService,
        'fuel' => l10n.assetsRecordTypeFuel,
        'charge' => l10n.assetsRecordTypeCharge,
        'insurance' => l10n.assetsRecordTypeInsurance,
        'tax' => l10n.assetsRecordTypeTax,
        'repair' => l10n.assetsRecordTypeRepair,
        'inspection' => l10n.assetsRecordTypeInspection,
        _ => l10n.assetsRecordTypeOther,
      };
}

/// Büyük yazıda taşmayan satır: başlık ve değer birlikte esner, alt alta
/// sarar. En az 56 dp yükseklik.
class _DetailRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? value;
  final bool divider;
  const _DetailRow({
    required this.title,
    this.subtitle,
    this.value,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: LifeType.body(context)),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(subtitle!, style: LifeType.caption(context)),
                ],
              ),
              if (value != null)
                Text(
                  value!,
                  style: LifeType.numInline(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The sign of amounts saved without a currency: the one chosen since, else
/// the one they were always shown with.
String _savedSign(String? chosen) => currencySign(chosen ?? 'TRY');

/// Cents are shown, not rounded away.
String _money(double amount, String symbol) => lifeMoney(
  amount,
  symbol: symbol,
  fractionDigits: (amount * 100).round() % 100 == 0 ? 0 : 2,
);
