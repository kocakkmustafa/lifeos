import 'package:flutter/material.dart';

import 'package:lifeos/features/onboarding/widgets/claude_design.dart';

/// Plain tag input used for "list of words" fields (allergies, medical
/// conditions). For dose-aware capture, prefer [DosedTagInput] instead.
class TagInput extends StatefulWidget {
  final String label;
  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String hint;

  const TagInput({
    super.key,
    required this.label,
    required this.tags,
    required this.onChanged,
    this.hint = 'Type and press enter',
  });

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(String val) {
    final cleaned = val.trim();
    if (cleaned.isEmpty || widget.tags.contains(cleaned)) {
      _controller.clear();
      return;
    }
    final next = List<String>.from(widget.tags)..add(cleaned);
    widget.onChanged(next);
    _controller.clear();
  }

  void _remove(String tag) {
    final next = List<String>.from(widget.tags)..remove(tag);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label.toUpperCase(),
            style: ClaudeDesign.sectionLabel(context)),
        const SizedBox(height: 10),
        if (widget.tags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.tags
                .map((t) => _PaperChip(label: t, onRemove: () => _remove(t)))
                .toList(),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          decoration: BoxDecoration(
            color: ClaudeDesign.bgInset,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ClaudeDesign.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: _add,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    hintText: widget.hint,
                    hintStyle: ClaudeDesign.body(context)
                        .copyWith(color: ClaudeDesign.inkTertiary),
                  ),
                  style: ClaudeDesign.body(context),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: ClaudeDesign.accent),
                onPressed: () => _add(_controller.text),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaperChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _PaperChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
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
            children: [
              Text(label, style: ClaudeDesign.body(context)),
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
