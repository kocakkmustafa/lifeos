import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/domain/asset_finance_bridge.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/assets/:id` — Varlık detayı: başlık kartı (araçsa km + güncelle),
/// hatırlatmalar bölümü ve bakım/gider kayıtları bölümü.
class AssetDetailScreen extends ConsumerWidget {
  final String id;
  const AssetDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detailAsync = ref.watch(assetDetailProvider(id));
    final detail = detailAsync.value;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.assetsTitle,
        trailing: detail == null
            ? null
            : [
                Tooltip(
                  message: l10n.assetsEditButton,
                  child: InkWell(
                    onTap: () => context.push('/assets/$id/edit'),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                  ),
                ),
                Tooltip(
                  message: l10n.assetsDeleteConfirmConfirm,
                  child: InkWell(
                    onTap: () => _confirmDeleteAsset(context, ref, l10n),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                  ),
                ),
              ],
      ),
      child: detailAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            '—',
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ),
        data: (d) {
          if (d == null) {
            return Center(
              child: Text(
                l10n.assetsEmpty,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            );
          }
          return _content(context, ref, l10n, d);
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AssetDetailView detail,
  ) {
    final asset = detail.asset;
    final dueItems = (ref.watch(assetDueItemsProvider).value ?? const [])
        .where((d) => d.assetId == asset.id)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        _headerCard(context, ref, l10n, asset),
        const SizedBox(height: LifeTokens.space5),
        Text(
          l10n.assetsSectionReminders,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        ..._remindersSection(context, ref, l10n, asset, dueItems),
        const SizedBox(height: LifeTokens.space5),
        Text(l10n.assetsSectionRecords, style: LifeType.sectionLabel(context)),
        const SizedBox(height: LifeTokens.space2),
        ..._recordsSection(context, ref, l10n, detail),
      ],
    );
  }

  // ── Header ─────────────────────────────────────────────────────────

  Widget _headerCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PhysicalAssetData asset,
  ) {
    final subtitleParts = <String>[
      if (asset.make != null && asset.make!.isNotEmpty) asset.make!,
      if (asset.model != null && asset.model!.isNotEmpty) asset.model!,
      if (asset.modelYear != null) '${asset.modelYear}',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(asset.name, style: LifeType.h2(context)),
          const SizedBox(height: 4),
          Text(_kindLabel(l10n, asset.kind), style: LifeType.caption(context)),
          if (asset.kind == 'vehicle') ...[
            if (subtitleParts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitleParts.join(' · '),
                style: LifeType.body(context).copyWith(fontSize: 14),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    asset.mileageKm != null
                        ? '${asset.mileageKm!.round()} km'
                        : '—',
                    style: LifeType.numInline(context),
                  ),
                  InkWell(
                    onTap: () => _showMileageDialog(context, ref, l10n, asset),
                    child: Text(
                      l10n.assetsMileageUpdate,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifePalette.of(context).accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showMileageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PhysicalAssetData asset,
  ) async {
    final ctrl = TextEditingController(
      text: asset.mileageKm != null ? asset.mileageKm!.round().toString() : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        title: Text(l10n.assetsMileageUpdate),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.assetsMileageUpdateField),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.assetsDeleteConfirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(ctrl.text.replaceAll(',', '.')),
            ),
            child: Text(l10n.assetsSave),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref.read(assetsRepositoryProvider).updateMileage(asset.id, result);
      ref.invalidate(assetDetailProvider(asset.id));
      ref.invalidate(assetsListProvider);
      ref.invalidate(assetDueItemsProvider);
    }
  }

  Future<void> _confirmDeleteAsset(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        title: Text(l10n.assetsDeleteConfirmTitle),
        content: Text(l10n.assetsDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.assetsDeleteConfirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.assetsDeleteConfirmConfirm),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(assetsRepositoryProvider).softDeleteAsset(id);
      ref.invalidate(assetsListProvider);
      ref.invalidate(assetDueItemsProvider);
      if (context.mounted) context.pop();
    }
  }

  // ── Reminders ──────────────────────────────────────────────────────

  List<Widget> _remindersSection(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PhysicalAssetData asset,
    List<AssetDueItem> dueItems,
  ) {
    if (dueItems.isEmpty) {
      if (asset.kind == 'vehicle') {
        return [
          Text(
            l10n.assetsRemindersEmpty,
            style: LifeType.body(context).copyWith(
              color: LifePalette.of(context).inkSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          LifeButton(
            label: l10n.assetsApplyTemplates,
            icon: Icons.build_outlined,
            onPressed: () async {
              await ref
                  .read(assetsRepositoryProvider)
                  .applyMaintenanceTemplates(asset.id);
              ref.invalidate(assetDetailProvider(asset.id));
              ref.invalidate(assetDueItemsProvider);
              // Mühür denetimi P2-B: şablonlar uzak vadeli olduğundan liste
              // görünümü değişmeyebilir — kullanıcıya kurulumu DÜRÜSTÇE söyle.
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.assetsApplyTemplatesDone,
                      style: LifeType.body(
                        context,
                      ).copyWith(color: LifePalette.of(context).bgPrimary),
                    ),
                    backgroundColor: LifePalette.of(context).inkPrimary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 4),
          Text(
            l10n.assetsApplyTemplatesSub,
            style: LifeType.caption(context).copyWith(fontSize: 12),
          ),
        ];
      }
      return [
        Text(
          l10n.assetsRemindersEmpty,
          style: LifeType.body(
            context,
          ).copyWith(color: LifePalette.of(context).inkSecondary, fontSize: 14),
        ),
      ];
    }

    return [
      for (var i = 0; i < dueItems.length; i++)
        _reminderRow(context, l10n, dueItems[i], showTopBorder: i > 0),
    ];
  }

  Widget _reminderRow(
    BuildContext context,
    AppLocalizations l10n,
    AssetDueItem item, {
    required bool showTopBorder,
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
    var metricColor = LifePalette.of(context).inkTertiary;
    if (item.status == AssetDueStatus.due) {
      metric = l10n.assetsDueBadge;
      metricColor = LifePalette.of(context).danger;
    } else if (item.dueInDays != null) {
      metric = l10n.assetsDueInDays(item.dueInDays!);
    } else if (item.kmRemaining != null) {
      metric = l10n.assetsKmRemaining(item.kmRemaining!.round());
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: showTopBorder
              ? BorderSide(color: LifePalette.of(context).line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.body(context).copyWith(fontSize: 14),
            ),
          ),
          if (metric != null)
            Text(
              metric,
              style: LifeType.caption(context).copyWith(
                fontSize: 12,
                color: metricColor,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ── Records ────────────────────────────────────────────────────────

  List<Widget> _recordsSection(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AssetDetailView detail,
  ) {
    final records = detail.records;
    return [
      if (records.isEmpty)
        Text(
          l10n.assetsRecordsEmpty,
          style: LifeType.body(
            context,
          ).copyWith(color: LifePalette.of(context).inkSecondary, fontSize: 14),
        )
      else
        for (var i = 0; i < records.length; i++)
          _recordRow(
            context,
            ref,
            l10n,
            records[i],
            detail.asset,
            showTopBorder: i > 0,
          ),
      const SizedBox(height: 12),
      LifeButton.ghost(
        label: l10n.assetsRecordAdd,
        icon: Icons.add,
        onPressed: () => _showRecordSheet(context, ref, l10n, detail.asset),
      ),
    ];
  }

  Widget _recordRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AssetMaintenanceRecordData record,
    PhysicalAssetData asset, {
    required bool showTopBorder,
  }) {
    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: LifePalette.of(context).danger,
        child: Text(
          l10n.assetsDeleteConfirmConfirm,
          style: LifeType.body(context).copyWith(
            color: LifePalette.of(context).bgPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      confirmDismiss: (_) => _confirmDeleteRecord(context, l10n),
      onDismissed: (_) async {
        // T15 — kayıt silinirken köprülüyse finans tarafı (Hive+Drift) da
        // senkron silinir; köprüsüz kayıtta bridge no-op'tur.
        final txId = await ref
            .read(assetsRepositoryProvider)
            .softDeleteRecord(record.id);
        await ref
            .read(assetFinanceBridgeProvider)
            .onRecordDeleted(
              financeTxId: txId,
              date: DateTime.tryParse(record.date) ?? DateTime.now(),
            );
        ref.invalidate(assetDetailProvider(asset.id));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: showTopBorder
                ? BorderSide(color: LifePalette.of(context).line)
                : BorderSide.none,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _recordTypeLabel(l10n, record.type),
                    style: LifeType.body(
                      context,
                    ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.date,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                  if (record.financeTxId != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.assetsRecordBridgedTag,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 11,
                        color: LifePalette.of(context).accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (record.amount != null)
                  Text(
                    _fmtNum(record.amount!),
                    style: LifeType.numInline(context).copyWith(fontSize: 14),
                  ),
                if (record.odometerKm != null)
                  Text(
                    '${record.odometerKm!.round()} km',
                    style: LifeType.numCaption(context),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDeleteRecord(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        title: Text(l10n.assetsRecordDeleteConfirmTitle),
        content: Text(l10n.assetsRecordDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.assetsDeleteConfirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.assetsDeleteConfirmConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _showRecordSheet(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PhysicalAssetData asset,
  ) async {
    var type = 'service';
    var date = DateTime.now();
    // v2 L5.4 — köprü toggle'ı: kullanıcı sheet'te görür, varsayılan AÇIK
    // (kaydetmeden önce farkında olur — onay budur). Yalnız tutar geçerliyken
    // etkin.
    var financeToggle = true;
    // Mühür denetimi P1-B: uçuş-içi çift-gönderim koruması (form ekranındaki
    // _saving deseninin sheet karşılığı) — hızlı çift dokunuş çift bakım
    // kaydı + çift finans harcaması üretmesin.
    var saving = false;
    final amountCtrl = TextEditingController();
    final odometerCtrl = TextEditingController();
    final energyCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.assetsRecordAdd, style: LifeType.h2(context)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in const [
                      'service',
                      'fuel',
                      'charge',
                      'insurance',
                      'tax',
                      'repair',
                      'inspection',
                      'other',
                    ])
                      ChoiceChip(
                        label: Text(_recordTypeLabel(l10n, t)),
                        selected: type == t,
                        onSelected: (_) => setSheet(() => type = t),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(date.year - 5),
                      lastDate: DateTime(date.year + 1),
                    );
                    if (picked != null) setSheet(() => date = picked);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.assetsRecordFieldDate,
                    ),
                    child: Text(
                      _fmtDate(date),
                      style: LifeType.body(context).copyWith(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.assetsRecordFieldAmount,
                  ),
                  onChanged: (_) => setSheet(() {}),
                ),
                Builder(
                  builder: (_) {
                    final amt = double.tryParse(
                      amountCtrl.text.replaceAll(',', '.'),
                    );
                    final amountValid = amt != null && amt > 0;
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.assetsRecordFinanceToggle,
                        style: LifeType.body(context).copyWith(fontSize: 13),
                      ),
                      value: amountValid && financeToggle,
                      activeThumbColor: LifePalette.of(context).accent,
                      onChanged: amountValid
                          ? (v) => setSheet(() => financeToggle = v)
                          : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: odometerCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    label: Text(l10n.assetsRecordFieldOdometer),
                  ),
                ),
                if (type == 'charge') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: energyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      label: Text(l10n.assetsRecordFieldEnergy),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.assetsRecordFieldNote,
                  ),
                ),
                const SizedBox(height: 16),
                LifeButton(
                  label: l10n.assetsSave,
                  onPressed: saving
                      ? null
                      : () async {
                          if (saving) return;
                          setSheet(() => saving = true);
                          try {
                            final amount = double.tryParse(
                              amountCtrl.text.replaceAll(',', '.'),
                            );
                            final odometer = double.tryParse(
                              odometerCtrl.text.replaceAll(',', '.'),
                            );
                            final energy = type == 'charge'
                                ? double.tryParse(
                                    energyCtrl.text.replaceAll(',', '.'),
                                  )
                                : null;

                            final repo = ref.read(assetsRepositoryProvider);
                            final recordId = await repo.insertRecord(
                              assetId: asset.id,
                              type: type,
                              amount: amount,
                              date: date,
                              odometerKm: odometer,
                              energyKwh: energy,
                              note: noteCtrl.text.trim(),
                            );
                            // v2 L5 WP2 — girilen km mevcuttan büyükse güncel km'yi de
                            // ilerlet (yalnız araç için; küçükse/eşitse dokunma).
                            if (odometer != null &&
                                asset.kind == 'vehicle' &&
                                (asset.mileageKm == null ||
                                    odometer > asset.mileageKm!)) {
                              await repo.updateMileage(asset.id, odometer);
                            }
                            // v2 L5.4 — kullanıcı toggle'ı açık bıraktıysa (varsayılan
                            // AÇIK) ve tutar geçerliyse Finans'a da harcama olarak
                            // köprüle. Sessiz yazım yok — onay görünür toggle'dır.
                            String? bridgedTxId;
                            if (financeToggle && amount != null && amount > 0) {
                              bridgedTxId = await ref
                                  .read(assetFinanceBridgeProvider)
                                  .bridgeRecord(
                                    recordId: recordId,
                                    existingFinanceTxId: null,
                                    amount: amount,
                                    date: date,
                                    assetName: asset.name,
                                    recordTypeKey: type,
                                    // P1-A: lokalize kategori etiketi — ham anahtar değil.
                                    categoryLabel: _kindLabel(l10n, asset.kind),
                                  );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            ref.invalidate(assetDetailProvider(asset.id));
                            ref.invalidate(assetsListProvider);
                            ref.invalidate(assetDueItemsProvider);
                            if (bridgedTxId != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.assetsRecordFinanceSnack,
                                    style: LifeType.body(context).copyWith(
                                      color: LifePalette.of(context).bgPrimary,
                                    ),
                                  ),
                                  backgroundColor: LifePalette.of(
                                    context,
                                  ).inkPrimary,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          } finally {
                            // Hata yolunda butonu yeniden etkinleştir; başarı yolunda
                            // sheet zaten kapandı (ctx unmounted → no-op).
                            if (ctx.mounted) setSheet(() => saving = false);
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _kindLabel(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'vehicle' => l10n.assetsKindVehicle,
        'appliance' => l10n.assetsKindAppliance,
        'electronics' => l10n.assetsKindElectronics,
        _ => l10n.assetsKindOther,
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

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _fmtNum(double n) =>
      n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(2);
}
