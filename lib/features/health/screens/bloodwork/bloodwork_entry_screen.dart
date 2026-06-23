import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';

/// Value entry form — pick marker, type value, see instant status feedback.
///
/// Persists through [HealthWriteRepository.saveBloodworkEntry] (Hive-backed)
/// and pops back with the recorded payload so callers can refresh lists.
class BloodworkEntryScreen extends ConsumerStatefulWidget {
  final String? markerId;
  const BloodworkEntryScreen({super.key, this.markerId});

  @override
  ConsumerState<BloodworkEntryScreen> createState() =>
      _BloodworkEntryScreenState();
}

class _BloodworkEntryScreenState extends ConsumerState<BloodworkEntryScreen> {
  late BloodMarker _marker;
  final _valueCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  double? _parsedValue;

  @override
  void initState() {
    super.initState();
    _marker = widget.markerId != null
        ? (findMarker(widget.markerId!) ?? kBloodMarkers.first)
        : kBloodMarkers.first;
    _valueCtrl.addListener(_onValueChanged);
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onValueChanged() {
    final parsed = double.tryParse(_valueCtrl.text.replaceAll(',', '.'));
    setState(() => _parsedValue = parsed);
  }

  Future<void> _pickMarker() async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<BloodMarker>(
      context: context,
      backgroundColor: GlassTheme.bgPrimary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(GlassTheme.radiusXl)),
      ),
      builder: (ctx) => _MarkerPickerSheet(current: _marker),
    );
    if (picked != null) {
      setState(() {
        _marker = picked;
        _parsedValue = double.tryParse(_valueCtrl.text.replaceAll(',', '.'));
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: GlassTheme.primary,
            onPrimary: GlassTheme.bgPrimary,
            surface: GlassTheme.bgPrimary,
            onSurface: GlassTheme.textPrimary,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: GlassTheme.bgPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_parsedValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.invalidNumber),
        backgroundColor: const Color(0xFFA84A3A),
      ));
      return;
    }
    HapticFeedback.heavyImpact();
    final result = {
      'markerId': _marker.id,
      'value': _parsedValue,
      'date': _date.toIso8601String(),
      'note': _noteCtrl.text,
    };
    try {
      final repo = ref.read(healthWriteRepositoryProvider);
      await repo.saveBloodworkEntry(result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${l10n.error}: $e'),
        backgroundColor: const Color(0xFFA84A3A),
      ));
      return;
    }
    if (!mounted) return;
    context.pop(result);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.healthMarkerSavedSnack(_marker.shortName)),
      backgroundColor: GlassTheme.primary,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final status =
        _parsedValue != null ? _marker.statusFor(_parsedValue!) : null;

    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded,
              color: GlassTheme.textPrimary, size: 22),
          onPressed: () => context.pop(),
        ),
        title: Text(AppLocalizations.of(context)!.healthBloodworkEntryTitle,
            style: GlassTheme.manrope(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  // ── Marker selector ──
                  GlassCard(
                    onTap: _pickMarker,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GlassTheme.primary.withValues(alpha: 0.12),
                          ),
                          child: Icon(_marker.category.icon,
                              size: 20, color: GlassTheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppLocalizations.of(context)!.healthMarkerLabel,
                                  style: GlassTheme.label.copyWith(
                                      color: GlassTheme.textTertiary)),
                              const SizedBox(height: 2),
                              Text(_marker.name,
                                  style: GlassTheme.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  '${_marker.refLow.toStringAsFixed(_marker.refLow < 10 ? 1 : 0)} – '
                                  '${_marker.refHigh.toStringAsFixed(_marker.refHigh < 10 ? 1 : 0)} ${_marker.unit}',
                                  style: GlassTheme.bodySmall),
                            ],
                          ),
                        ),
                        const Icon(Icons.edit_rounded,
                            size: 18, color: GlassTheme.textTertiary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Value input ──
                  GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.healthBloodworkValueLabel,
                            style: GlassTheme.label.copyWith(
                                color: GlassTheme.textTertiary)),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _valueCtrl,
                                autofocus: true,
                                keyboardType: const TextInputType
                                    .numberWithOptions(decimal: true),
                                style: GlassTheme.manrope(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                    color: GlassTheme.textPrimary),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: '0',
                                  hintStyle:
                                      TextStyle(color: GlassTheme.textTertiary),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(_marker.unit,
                                  style: GlassTheme.bodyMedium.copyWith(
                                      color: GlassTheme.textSecondary)),
                            ),
                          ],
                        ),
                        if (status != null) ...[
                          const SizedBox(height: 12),
                          _LiveStatus(status: status, marker: _marker),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Date picker ──
                  GlassCard(
                    onTap: _pickDate,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 18, color: GlassTheme.textSecondary),
                        const SizedBox(width: 12),
                        Text(
                          '${_date.day.toString().padLeft(2, '0')}.'
                          '${_date.month.toString().padLeft(2, '0')}.'
                          '${_date.year}',
                          style: GlassTheme.bodyLarge,
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: GlassTheme.textTertiary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Note ──
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _noteCtrl,
                      maxLines: 3,
                      style: GlassTheme.bodyLarge,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.healthNoteOptionalHint,
                        hintStyle: GlassTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: GlassButton(
                label: AppLocalizations.of(context)!.healthBloodworkSaveButton,
                icon: Icons.check_rounded,
                variant: GlassButtonVariant.primary,
                size: GlassButtonSize.large,
                expand: true,
                onPressed: _parsedValue != null ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStatus extends StatelessWidget {
  final BloodMarkerStatus status;
  final BloodMarker marker;
  const _LiveStatus({required this.status, required this.marker});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
        border: Border.all(color: status.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: status.color),
          ),
          const SizedBox(width: 10),
          Text(status.label,
              style: TextStyle(
                  color: status.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Text(
            _hint(context, status, marker),
            style: GlassTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _hint(BuildContext context, BloodMarkerStatus s, BloodMarker m) {
    final oLow = m.optimalLow ?? m.refLow;
    final oHigh = m.optimalHigh ?? m.refHigh;
    switch (s) {
      case BloodMarkerStatus.low:
        return '< ${m.refLow} ${m.unit}';
      case BloodMarkerStatus.high:
        return '> ${m.refHigh} ${m.unit}';
      case BloodMarkerStatus.borderline:
        return AppLocalizations.of(context)!.healthStatusOutOfOptimal;
      case BloodMarkerStatus.optimal:
        return '${oLow.toStringAsFixed(oLow < 10 ? 1 : 0)}–'
            '${oHigh.toStringAsFixed(oHigh < 10 ? 1 : 0)} ${m.unit}';
    }
  }
}

class _MarkerPickerSheet extends StatefulWidget {
  final BloodMarker current;
  const _MarkerPickerSheet({required this.current});

  @override
  State<_MarkerPickerSheet> createState() => _MarkerPickerSheetState();
}

class _MarkerPickerSheetState extends State<_MarkerPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase().trim();
    final filtered = q.isEmpty
        ? kBloodMarkers
        : kBloodMarkers
            .where((m) =>
                m.name.toLowerCase().contains(q) ||
                m.shortName.toLowerCase().contains(q))
            .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      expand: false,
      builder: (ctx, scrollCtrl) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: GlassTheme.textTertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              style: GlassTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.healthMarkerSearchHint,
                hintStyle: GlassTheme.bodyMedium,
                prefixIcon: const Icon(Icons.search_rounded,
                    color: GlassTheme.textTertiary),
                filled: true,
                fillColor: GlassTheme.cardGlass,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(GlassTheme.radiusMd),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final m = filtered[i];
                final selected = m.id == widget.current.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(GlassTheme.radiusMd),
                    onTap: () => Navigator.of(ctx).pop(m),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? GlassTheme.primary.withValues(alpha: 0.1)
                            : GlassTheme.cardGlass,
                        borderRadius:
                            BorderRadius.circular(GlassTheme.radiusMd),
                        border: Border.all(
                          color: selected
                              ? GlassTheme.primary
                              : GlassTheme.cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(m.category.icon,
                              size: 18,
                              color: selected
                                  ? GlassTheme.primary
                                  : GlassTheme.textSecondary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name,
                                    style: GlassTheme.manrope(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    m.category
                                        .labelOf(AppLocalizations.of(context)!),
                                    style: GlassTheme.label.copyWith(
                                        color: GlassTheme.textTertiary)),
                              ],
                            ),
                          ),
                          Text(m.unit,
                              style: GlassTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
