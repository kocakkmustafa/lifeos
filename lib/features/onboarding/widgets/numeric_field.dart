import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/onboarding/widgets/claude_design.dart';

/// A unit option for [NumericField]. Conversions are bidirectional so the
/// canonical value (held by the caller in the **first** unit) stays in sync
/// when the user toggles units.
class NumericUnit {
  final String label;

  /// Converts a value FROM the canonical (first) unit INTO this unit.
  /// For the canonical unit this is the identity.
  final double Function(double canonical) fromCanonical;

  /// Converts a value held in this unit back to the canonical unit.
  final double Function(double display) toCanonical;

  /// Display precision (decimal places) for this unit.
  final int decimals;

  /// Hard min / max in this unit.
  final double min;
  final double max;

  /// Step size when the user taps -/+ once.
  final double step;

  const NumericUnit({
    required this.label,
    required this.fromCanonical,
    required this.toCanonical,
    required this.min,
    required this.max,
    required this.step,
    this.decimals = 0,
  });

  /// Identity unit factory — the most common shape for the canonical unit.
  factory NumericUnit.identity({
    required String label,
    required double min,
    required double max,
    required double step,
    int decimals = 0,
  }) {
    return NumericUnit(
      label: label,
      fromCanonical: (v) => v,
      toCanonical: (v) => v,
      min: min,
      max: max,
      step: step,
      decimals: decimals,
    );
  }
}

/// Wide, accessible numeric input that pairs:
///   * A big mono numeric display (Claude Design V2 — JetBrains Mono).
///   * A unit toggle when more than one unit is supplied.
///   * A direct text-entry field (tap to type any value).
///   * A wide slider with snap divisions across the full screen width.
///   * - / + stepper buttons for fine, deliberate adjustments.
///
/// The widget holds **canonical** values externally. Internal state only
/// tracks which unit the user is currently looking at.
class NumericField extends StatefulWidget {
  final String label;

  /// Canonical value (stored in the first unit). Caller is the source of truth.
  final double value;

  /// Available units. First entry is canonical.
  final List<NumericUnit> units;

  final ValueChanged<double> onChanged;

  const NumericField({
    super.key,
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  @override
  State<NumericField> createState() => _NumericFieldState();
}

class _NumericFieldState extends State<NumericField> {
  late int _unitIndex;
  late final TextEditingController _textCtrl;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _unitIndex = 0;
    _textCtrl = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    _syncTextField();
  }

  @override
  void didUpdateWidget(NumericField old) {
    super.didUpdateWidget(old);
    if (!_focusNode.hasFocus && old.value != widget.value) {
      _syncTextField();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  NumericUnit get _unit => widget.units[_unitIndex];

  double get _display => _unit.fromCanonical(widget.value);

  void _syncTextField() {
    _textCtrl.text = _display.toStringAsFixed(_unit.decimals);
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      final parsed = double.tryParse(_textCtrl.text.replaceAll(',', '.'));
      if (parsed == null) {
        _syncTextField();
        return;
      }
      final clamped = parsed.clamp(_unit.min, _unit.max).toDouble();
      widget.onChanged(_unit.toCanonical(clamped));
      _syncTextField();
    }
  }

  void _adjust(double delta) {
    final next = (_display + delta).clamp(_unit.min, _unit.max);
    widget.onChanged(_unit.toCanonical(next.toDouble()));
    _syncTextField();
  }

  void _setFromSlider(double v) {
    widget.onChanged(_unit.toCanonical(v));
    _syncTextField();
  }

  @override
  Widget build(BuildContext context) {
    final hasUnits = widget.units.length > 1;
    final displayValue = _display;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(widget.label.toUpperCase(),
                style: ClaudeDesign.sectionLabel(context)),
            const Spacer(),
            if (hasUnits) _unitToggle(),
          ],
        ),
        const SizedBox(height: 10),
        _bigDisplay(displayValue),
        const SizedBox(height: 16),
        _slider(displayValue),
        const SizedBox(height: 14),
        _stepperRow(),
      ],
    );
  }

  Widget _unitToggle() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: ClaudeDesign.bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(widget.units.length, (i) {
          final selected = i == _unitIndex;
          final unit = widget.units[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              _unitIndex = i;
              _syncTextField();
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? ClaudeDesign.bgPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: selected
                    ? Border.all(color: ClaudeDesign.line)
                    : Border.all(color: Colors.transparent),
              ),
              child: Text(
                unit.label,
                style: ClaudeDesign.numericInline(context).copyWith(
                  fontSize: 12,
                  color: selected
                      ? ClaudeDesign.inkPrimary
                      : ClaudeDesign.inkTertiary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _bigDisplay(double value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 140, maxWidth: 240),
          child: TextField(
            controller: _textCtrl,
            focusNode: _focusNode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _focusNode.unfocus(),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: ClaudeDesign.numericLarge(context),
          ),
        ),
        const SizedBox(width: 8),
        Text(_unit.label,
            style: ClaudeDesign.caption(context)
                .copyWith(color: ClaudeDesign.inkTertiary)),
      ],
    );
  }

  Widget _slider(double display) {
    final divisions = _divisionCountFor(_unit);
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: ClaudeDesign.accent,
        inactiveTrackColor: ClaudeDesign.line,
        thumbColor: ClaudeDesign.accent,
        overlayColor: ClaudeDesign.accent.withValues(alpha: 0.12),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
        valueIndicatorColor: ClaudeDesign.inkPrimary,
      ),
      child: Slider(
        value: display.clamp(_unit.min, _unit.max).toDouble(),
        min: _unit.min,
        max: _unit.max,
        divisions: divisions == 0 ? null : divisions,
        label: display.toStringAsFixed(_unit.decimals),
        onChanged: _setFromSlider,
      ),
    );
  }

  int _divisionCountFor(NumericUnit u) {
    final span = u.max - u.min;
    if (u.step <= 0) return 0;
    final ticks = (span / u.step).round();
    // Cap at 200 so the slider track isn't ridiculous on tiny units.
    return ticks.clamp(1, 200);
  }

  Widget _stepperRow() {
    return Row(
      children: [
        _stepperButton(
          icon: Icons.remove,
          onTap: () => _adjust(-_unit.step),
        ),
        const SizedBox(width: 12),
        _stepperButton(
          icon: Icons.add,
          onTap: () => _adjust(_unit.step),
        ),
        const Spacer(),
        Text(
          'Step ${_unit.step.toStringAsFixed(_unit.decimals)} ${_unit.label}',
          style: ClaudeDesign.caption(context)
              .copyWith(color: ClaudeDesign.inkTertiary),
        ),
      ],
    );
  }

  Widget _stepperButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: ClaudeDesign.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: ClaudeDesign.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: ClaudeDesign.inkPrimary),
        ),
      ),
    );
  }
}
