import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Result returned by [showValueCheckInSheet]. Null = cancelled.
class ValueCheckInResult {
  final double? value;
  final String? note;
  const ValueCheckInResult({this.value, this.note});
}

/// Bottom sheet for capturing per-day value + optional note when
/// completing a Quantity / Duration / TargetByDate routine.
///
/// Pre-fills the value field with the routine's target so the
/// common case ("I hit my target") is a single tap on "Kaydet".
/// Returns null if the user cancels.
Future<ValueCheckInResult?> showValueCheckInSheet({
  required BuildContext context,
  required Routine routine,
}) {
  final typeMeta = _typeMetaOf(routine);
  if (typeMeta == null) {
    // Shouldn't be called for checkbox routines, but fail-safe.
    return Future.value(const ValueCheckInResult());
  }

  final target = (typeMeta['target'] as num?)?.toDouble();
  final unit = typeMeta['unit'] as String? ?? '';
  final kind = typeMeta['kind'] as String? ?? 'quantity';

  return showModalBottomSheet<ValueCheckInResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LifePalette.of(context).bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) =>
        _Sheet(routine: routine, target: target, unit: unit, kind: kind),
  );
}

Map<String, dynamic>? _typeMetaOf(Routine r) {
  try {
    final decoded = jsonDecode(r.metadataJson);
    if (decoded is Map<String, dynamic>) {
      final t = decoded['type'];
      if (t is Map<String, dynamic>) return t;
    }
  } catch (_) {}
  return null;
}

class _Sheet extends StatefulWidget {
  final Routine routine;
  final double? target;
  final String unit;
  final String kind;
  const _Sheet({
    required this.routine,
    required this.target,
    required this.unit,
    required this.kind,
  });

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late final TextEditingController _valueController;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill with target — "I hit my target" is one tap on Save.
    _valueController = TextEditingController(
      text: widget.target == null ? '' : _formatNumber(widget.target!),
    );
  }

  String _formatNumber(double d) {
    if (d == d.roundToDouble()) return d.toInt().toString();
    return d.toString();
  }

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final raw = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            AppLocalizations.of(context)!.routinesValueCheckInInvalidNumber,
          ),
        ),
      );
      return;
    }
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      ValueCheckInResult(value: value, note: note.isEmpty ? null : note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final hintUnit = widget.unit.isEmpty
        ? (widget.kind == 'duration' ? 'dk' : '')
        : widget.unit;
    final targetLabel = widget.target == null
        ? null
        : '${_formatNumber(widget.target!)} $hintUnit'.trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grab handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: LifePalette.of(
                  context,
                ).inkSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            widget.routine.name,
            style: LifeType.h1(context).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            targetLabel == null
                ? l10n.routinesValueCheckInEnterValue
                : l10n.routinesValueCheckInTarget(targetLabel),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _valueController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: _inputDeco(
                    context,
                    l10n.routinesValueCheckInValueHint,
                  ),
                  style: LifeType.body(context).copyWith(fontSize: 18),
                  textInputAction: TextInputAction.next,
                ),
              ),
              if (hintUnit.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text(hintUnit, style: LifeType.body(context)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            decoration: _inputDeco(context, l10n.routinesValueCheckInNoteHint),
            style: LifeType.body(context),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: LifeTokens.space5),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.routinesValueCheckInCancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.routinesSaveButton,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(context).bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(BuildContext ctx, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: LifeType.body(
        ctx,
      ).copyWith(color: LifePalette.of(ctx).inkSecondary),
      filled: true,
      fillColor: LifePalette.of(ctx).accentSoft.withValues(alpha: 0.35),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }
}
