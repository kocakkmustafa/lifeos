import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/assets/new` ve `/assets/:id/edit` — Varlık ekle/düzenle formu.
///
/// `subscriptions_screen.dart` form stilini taşır (ChoiceChip tür seçimi,
/// InkWell+InputDecorator tarih seçici). `assetId` verilirse düzenleme
/// modu: `assetDetailProvider`'dan gelen kayıt alanlara doldurulur.
class AssetFormScreen extends ConsumerStatefulWidget {
  final String? assetId;
  const AssetFormScreen({super.key, this.assetId});

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _nameCtrl = TextEditingController();
  final _purchaseCostCtrl = TextEditingController();
  final _serialNoCtrl = TextEditingController();
  final _makeCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _modelYearCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();

  String _kind = 'vehicle';
  String _fuelType = 'gasoline';
  DateTime? _purchaseDate;
  DateTime? _warrantyUntil;
  DateTime? _insuranceRenewal;
  bool _initialized = false;
  bool _saving = false;
  bool _showValidation = false;

  bool get _isEdit => widget.assetId != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _purchaseCostCtrl.dispose();
    _serialNoCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _modelYearCtrl.dispose();
    _mileageCtrl.dispose();
    super.dispose();
  }

  void _prefill(PhysicalAssetData asset) {
    _nameCtrl.text = asset.name;
    _kind = asset.kind;
    _purchaseDate = asset.purchaseDate != null
        ? DateTime.tryParse(asset.purchaseDate!)
        : null;
    _purchaseCostCtrl.text = asset.purchaseCost != null
        ? _fmtNum(asset.purchaseCost!)
        : '';
    _warrantyUntil = asset.warrantyUntil != null
        ? DateTime.tryParse(asset.warrantyUntil!)
        : null;
    _insuranceRenewal = asset.insuranceRenewal != null
        ? DateTime.tryParse(asset.insuranceRenewal!)
        : null;
    _serialNoCtrl.text = asset.serialNo ?? '';
    _makeCtrl.text = asset.make ?? '';
    _modelCtrl.text = asset.model ?? '';
    _modelYearCtrl.text = asset.modelYear?.toString() ?? '';
    _mileageCtrl.text = asset.mileageKm != null
        ? _fmtNum(asset.mileageKm!)
        : '';
    _fuelType = asset.fuelType ?? 'gasoline';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isEdit && !_initialized) {
      final detailAsync = ref.watch(assetDetailProvider(widget.assetId!));
      return detailAsync.when(
        loading: () => LifePageScaffold(
          topBar: LifeTopBar(leftLabel: l10n.assetsFormEditTitle),
          child: Center(
            child: CircularProgressIndicator(
              color: LifePalette.of(context).accent,
            ),
          ),
        ),
        error: (e, _) => LifePageScaffold(
          topBar: LifeTopBar(leftLabel: l10n.assetsFormEditTitle),
          child: Center(
            child: Text(
              '—',
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
        ),
        data: (detail) {
          if (detail != null) {
            _prefill(detail.asset);
            _initialized = true;
          }
          return _buildForm(context, l10n);
        },
      );
    }

    return _buildForm(context, l10n);
  }

  Widget _buildForm(BuildContext context, AppLocalizations l10n) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _isEdit ? l10n.assetsFormEditTitle : l10n.assetsFormAddTitle,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: l10n.assetsFieldName,
              errorText: _showValidation && _nameCtrl.text.trim().isEmpty
                  ? l10n.assetsValidationNameRequired
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in const [
                'vehicle',
                'appliance',
                'electronics',
                'other',
              ])
                ChoiceChip(
                  label: Text(_kindLabel(l10n, k)),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _datePickerField(
            context,
            label: l10n.assetsFieldPurchaseDate,
            value: _purchaseDate,
            onPicked: (d) => setState(() => _purchaseDate = d),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _purchaseCostCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.assetsFieldPurchaseCost,
            ),
          ),
          const SizedBox(height: 12),
          _datePickerField(
            context,
            label: l10n.assetsFieldWarrantyUntil,
            value: _warrantyUntil,
            onPicked: (d) => setState(() => _warrantyUntil = d),
          ),
          const SizedBox(height: 12),
          _datePickerField(
            context,
            label: l10n.assetsFieldInsuranceRenewal,
            value: _insuranceRenewal,
            onPicked: (d) => setState(() => _insuranceRenewal = d),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _serialNoCtrl,
            decoration: InputDecoration(labelText: l10n.assetsFieldSerialNo),
          ),
          if (_kind == 'vehicle') ...[
            const SizedBox(height: LifeTokens.space5),
            Text(
              l10n.assetsSectionVehicleDetails,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: LifeTokens.space2),
            TextField(
              controller: _makeCtrl,
              decoration: InputDecoration(labelText: l10n.assetsFieldMake),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _modelCtrl,
              decoration: InputDecoration(labelText: l10n.assetsFieldModel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _modelYearCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.assetsFieldModelYear),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mileageCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.assetsFieldMileage),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in const [
                  'gasoline',
                  'diesel',
                  'hybrid',
                  'ev',
                  'lpg',
                  'other',
                ])
                  ChoiceChip(
                    label: Text(_fuelLabel(l10n, f)),
                    selected: _fuelType == f,
                    onSelected: (_) => setState(() => _fuelType = f),
                  ),
              ],
            ),
          ],
          const SizedBox(height: LifeTokens.space5),
          LifeButton(
            label: l10n.assetsSave,
            onPressed: _saving ? null : () => _handleSave(context, l10n),
          ),
        ],
      ),
    );
  }

  Widget _datePickerField(
    BuildContext context, {
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onPicked,
  }) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 20),
          lastDate: DateTime(now.year + 20),
        );
        if (picked != null) onPicked(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value != null ? _fmtDate(value) : '—',
          style: LifeType.body(context).copyWith(fontSize: 14),
        ),
      ),
    );
  }

  Future<void> _handleSave(BuildContext context, AppLocalizations l10n) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _showValidation = true);
      return;
    }
    setState(() => _saving = true);

    final repo = ref.read(assetsRepositoryProvider);
    final purchaseCost = double.tryParse(
      _purchaseCostCtrl.text.replaceAll(',', '.'),
    );
    final modelYear = int.tryParse(_modelYearCtrl.text);
    final mileageKm = _kind == 'vehicle'
        ? double.tryParse(_mileageCtrl.text.replaceAll(',', '.'))
        : null;

    final id = await repo.upsertAsset(
      id: widget.assetId,
      name: name,
      kind: _kind,
      purchaseDate: _purchaseDate != null ? _fmtDate(_purchaseDate!) : null,
      purchaseCost: purchaseCost,
      warrantyUntil: _warrantyUntil != null ? _fmtDate(_warrantyUntil!) : null,
      insuranceRenewal: _insuranceRenewal != null
          ? _fmtDate(_insuranceRenewal!)
          : null,
      serialNo: _serialNoCtrl.text.trim().isEmpty
          ? null
          : _serialNoCtrl.text.trim(),
      make: _kind == 'vehicle' && _makeCtrl.text.trim().isNotEmpty
          ? _makeCtrl.text.trim()
          : null,
      model: _kind == 'vehicle' && _modelCtrl.text.trim().isNotEmpty
          ? _modelCtrl.text.trim()
          : null,
      modelYear: _kind == 'vehicle' ? modelYear : null,
      mileageKm: mileageKm,
      fuelType: _kind == 'vehicle' ? _fuelType : null,
    );

    ref.invalidate(assetsListProvider);
    ref.invalidate(assetDueItemsProvider);
    if (widget.assetId != null) {
      ref.invalidate(assetDetailProvider(widget.assetId!));
    }

    if (!context.mounted) return;
    if (widget.assetId == null) {
      context.pushReplacement('/assets/$id');
    } else {
      context.pop();
    }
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
        'hybrid' => l10n.assetsFuelHybrid,
        'ev' => l10n.assetsFuelEv,
        'lpg' => l10n.assetsFuelLpg,
        _ => l10n.assetsFuelOther,
      };

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _fmtNum(double n) =>
      n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(2);
}
