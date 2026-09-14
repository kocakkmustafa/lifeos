import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';

// Formerly `_bodySmall(context)/.bodyMedium/.bodyLarge/.label/.manrope(...)`
// — inlined here since the bridge is gone; values unchanged.
TextStyle _bodyLarge(BuildContext context) => TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: LifePalette.of(context).inkPrimary,
  height: 1.5,
);

TextStyle _bodyMedium(BuildContext context) => TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
  color: LifePalette.of(context).inkSecondary,
  height: 1.5,
);

TextStyle _bodySmall(BuildContext context) => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w400,
  color: LifePalette.of(context).inkTertiary,
  height: 1.4,
);

TextStyle _label(BuildContext context) => TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  color: LifePalette.of(context).inkTertiary,
  letterSpacing: 0.5,
  height: 1.3,
);

TextStyle _systemHeading(
  BuildContext context, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  double? height,
}) => TextStyle(
  fontSize: fontSize,
  fontWeight: fontWeight ?? FontWeight.w500,
  color: color ?? LifePalette.of(context).inkPrimary,
  letterSpacing: letterSpacing,
  height: height,
);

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
      backgroundColor: LifePalette.of(context).bgPrimary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.0)),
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
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: LifePalette.of(context).accent,
            onPrimary: LifePalette.of(context).onAccent,
            surface: LifePalette.of(context).bgPrimary,
            onSurface: LifePalette.of(context).inkPrimary,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: LifePalette.of(context).bgPrimary,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.invalidNumber,
            style: TextStyle(color: LifePalette.of(context).onAccent),
          ),
          backgroundColor: LifePalette.of(context).danger,
        ),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.error}: $e',
            style: TextStyle(color: LifePalette.of(context).onAccent),
          ),
          backgroundColor: LifePalette.of(context).danger,
        ),
      );
      return;
    }
    if (!mounted) return;
    context.pop(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.healthMarkerSavedSnack(_marker.shortName)),
        backgroundColor: LifePalette.of(context).accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _parsedValue != null
        ? _marker.statusFor(_parsedValue!)
        : null;

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.close_rounded,
            color: LifePalette.of(context).inkPrimary,
            size: 22,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          AppLocalizations.of(context)!.healthBloodworkEntryTitle,
          style: _systemHeading(
            context,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                            color: LifePalette.of(
                              context,
                            ).accent.withValues(alpha: 0.12),
                          ),
                          child: Icon(
                            _marker.category.icon,
                            size: 20,
                            color: LifePalette.of(context).accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.healthMarkerLabel,
                                style: _label(context).copyWith(
                                  color: LifePalette.of(context).inkTertiary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _marker.nameOf(AppLocalizations.of(context)!),
                                style: _systemHeading(
                                  context,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${_marker.refLow.toStringAsFixed(_marker.refLow < 10 ? 1 : 0)} – '
                                '${_marker.refHigh.toStringAsFixed(_marker.refHigh < 10 ? 1 : 0)} ${_marker.unit}',
                                style: _bodySmall(context),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.edit_rounded,
                          size: 18,
                          color: LifePalette.of(context).inkTertiary,
                        ),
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
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.healthBloodworkValueLabel,
                          style: _label(context).copyWith(
                            color: LifePalette.of(context).inkTertiary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _valueCtrl,
                                autofocus: true,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: _systemHeading(
                                  context,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  color: LifePalette.of(context).inkPrimary,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: '0',
                                  hintStyle: TextStyle(
                                    color: LifePalette.of(context).inkTertiary,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                _marker.unit,
                                style: _bodyMedium(context).copyWith(
                                  color: LifePalette.of(context).inkSecondary,
                                ),
                              ),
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
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: LifePalette.of(context).inkSecondary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_date.day.toString().padLeft(2, '0')}.'
                          '${_date.month.toString().padLeft(2, '0')}.'
                          '${_date.year}',
                          style: _bodyLarge(context),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: LifePalette.of(context).inkTertiary,
                        ),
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
                      style: _bodyLarge(context),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(
                          context,
                        )!.healthNoteOptionalHint,
                        hintStyle: _bodyMedium(context),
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
        color: status.colorOf(LifePalette.of(context)).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
        border: Border.all(
          color: status.colorOf(LifePalette.of(context)).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: status.colorOf(LifePalette.of(context)),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            status.labelOf(AppLocalizations.of(context)!),
            style: TextStyle(
              color: status.colorOf(LifePalette.of(context)),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(_hint(context, status, marker), style: _bodySmall(context)),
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
    final q = catalogSearchKey(_query);
    final filtered = q.isEmpty
        ? kBloodMarkers
        : kBloodMarkers
              .where(
                (m) =>
                    catalogSearchKey(
                      m.nameOf(AppLocalizations.of(context)!),
                    ).contains(q) ||
                    catalogSearchKey(m.shortName).contains(q),
              )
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
              color: LifePalette.of(context).inkTertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              style: _bodyLarge(context),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.healthMarkerSearchHint,
                hintStyle: _bodyMedium(context),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: LifePalette.of(context).inkTertiary,
                ),
                filled: true,
                fillColor: LifePalette.of(context).bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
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
                    borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
                    onTap: () => Navigator.of(ctx).pop(m),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? LifePalette.of(
                                context,
                              ).accent.withValues(alpha: 0.1)
                            : LifePalette.of(context).bgElevated,
                        borderRadius: BorderRadius.circular(
                          LifeTokens.radiusSheet,
                        ),
                        border: Border.all(
                          color: selected
                              ? LifePalette.of(context).accent
                              : LifePalette.of(context).line,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            m.category.icon,
                            size: 18,
                            color: selected
                                ? LifePalette.of(context).accent
                                : LifePalette.of(context).inkSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.nameOf(AppLocalizations.of(context)!),
                                  style: _systemHeading(
                                    context,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  m.category.labelOf(
                                    AppLocalizations.of(context)!,
                                  ),
                                  style: _label(context).copyWith(
                                    color: LifePalette.of(context).inkTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(m.unit, style: _bodySmall(context)),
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
