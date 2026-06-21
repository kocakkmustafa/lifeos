import 'package:flutter/material.dart';

import 'package:lifeos/features/onboarding/widgets/claude_design.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Parsed representation of a "name | dose | frequency" tag.
///
/// We persist as plain strings (pipe-delimited) so the existing
/// `List<String>` shape in `HealthProfile` keeps working without a
/// Hive schema migration. Older entries without separators round-trip
/// untouched as plain `name`.
class DosedItem {
  final String name;
  final String dose;
  final String frequency;

  const DosedItem({
    required this.name,
    this.dose = '',
    this.frequency = '',
  });

  factory DosedItem.parse(String raw) {
    final parts = raw.split('|').map((s) => s.trim()).toList();
    return DosedItem(
      name: parts.isNotEmpty ? parts[0] : raw,
      dose: parts.length > 1 ? parts[1] : '',
      frequency: parts.length > 2 ? parts[2] : '',
    );
  }

  /// Pipe-delimited form. Empty trailing fields are dropped so simple
  /// untagged entries remain unchanged ("Vitamin D" stays "Vitamin D").
  String serialize() {
    if (dose.isEmpty && frequency.isEmpty) return name;
    if (frequency.isEmpty) return '$name | $dose';
    return '$name | $dose | $frequency';
  }

  String get readable {
    final extras = <String>[
      if (dose.isNotEmpty) dose,
      if (frequency.isNotEmpty) frequency,
    ];
    return extras.isEmpty ? name : '$name · ${extras.join(' · ')}';
  }

  DosedItem copyWith({String? name, String? dose, String? frequency}) {
    return DosedItem(
      name: name ?? this.name,
      dose: dose ?? this.dose,
      frequency: frequency ?? this.frequency,
    );
  }
}

/// Tag input that captures **name + dose + frequency** for medications and
/// supplements. Stores values as pipe-delimited strings to stay
/// backwards-compatible with the existing `List<String>` model.
class DosedTagInput extends StatefulWidget {
  final String label;
  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String namePlaceholder;
  final String dosePlaceholder;
  final String frequencyPlaceholder;
  final bool showDose;
  final bool showFrequency;

  const DosedTagInput({
    super.key,
    required this.label,
    required this.tags,
    required this.onChanged,
    required this.namePlaceholder,
    required this.dosePlaceholder,
    required this.frequencyPlaceholder,
    this.showDose = true,
    this.showFrequency = true,
  });

  @override
  State<DosedTagInput> createState() => _DosedTagInputState();
}

class _DosedTagInputState extends State<DosedTagInput> {
  final _nameCtrl = TextEditingController();
  final _doseCtrl = TextEditingController();
  final _freqCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doseCtrl.dispose();
    _freqCtrl.dispose();
    super.dispose();
  }

  void _add() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final item = DosedItem(
      name: name,
      dose: widget.showDose ? _doseCtrl.text.trim() : '',
      frequency: widget.showFrequency ? _freqCtrl.text.trim() : '',
    );
    final next = List<String>.from(widget.tags)..add(item.serialize());
    widget.onChanged(next);
    _nameCtrl.clear();
    _doseCtrl.clear();
    _freqCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  void _remove(int index) {
    final next = List<String>.from(widget.tags)..removeAt(index);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final parsed = widget.tags.map(DosedItem.parse).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label.toUpperCase(),
            style: ClaudeDesign.sectionLabel(context)),
        const SizedBox(height: 10),
        if (parsed.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List<Widget>.generate(parsed.length, (i) {
              return _DosedChip(
                item: parsed[i],
                onRemove: () => _remove(i),
              );
            }),
          ),
          const SizedBox(height: 14),
        ],
        _inputCard(),
      ],
    );
  }

  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: ClaudeDesign.bgInset,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ClaudeDesign.line),
      ),
      child: Column(
        children: [
          _row(_nameCtrl, widget.namePlaceholder, autofocus: false),
          if (widget.showDose) _row(_doseCtrl, widget.dosePlaceholder),
          if (widget.showFrequency) _row(_freqCtrl, widget.frequencyPlaceholder),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                const Spacer(),
                TextButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(AppLocalizations.of(context)!.dosedTagAdd),
                  style: TextButton.styleFrom(
                    foregroundColor: ClaudeDesign.accent,
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(TextEditingController c, String hint, {bool autofocus = false}) {
    return TextField(
      controller: c,
      autofocus: autofocus,
      onSubmitted: (_) => _add(),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: hint,
        hintStyle: ClaudeDesign.body(context)
            .copyWith(color: ClaudeDesign.inkTertiary),
        isCollapsed: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
      style: ClaudeDesign.body(context),
    );
  }
}

class _DosedChip extends StatelessWidget {
  final DosedItem item;
  final VoidCallback onRemove;

  const _DosedChip({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final hasExtras = item.dose.isNotEmpty || item.frequency.isNotEmpty;
    return Material(
      color: ClaudeDesign.bgElevated,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onRemove,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ClaudeDesign.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: ClaudeDesign.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  if (hasExtras) ...[
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (item.dose.isNotEmpty) item.dose,
                        if (item.frequency.isNotEmpty) item.frequency,
                      ].join(' · '),
                      style: ClaudeDesign.caption(context),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 6),
              const Icon(Icons.close,
                  size: 16, color: ClaudeDesign.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
