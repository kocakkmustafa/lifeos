import 'package:flutter/material.dart';

class TagInput extends StatefulWidget {
  final String label;
  final List<String> tags;
  final Function(List<String>) onChanged;

  const TagInput({
    super.key,
    required this.label,
    required this.tags,
    required this.onChanged,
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

  void _addTag(String val) {
    if (val.trim().isNotEmpty && !widget.tags.contains(val.trim())) {
      final newTags = List<String>.from(widget.tags)..add(val.trim());
      widget.onChanged(newTags);
      _controller.clear();
    }
  }

  void _removeTag(String tag) {
    final newTags = List<String>.from(widget.tags)..remove(tag);
    widget.onChanged(newTags);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: 'Type and press done/enter',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_circle),
              tooltip: 'Etiket ekle',
              onPressed: () => _addTag(_controller.text),
            ),
          ),
          onSubmitted: _addTag,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: widget.tags
              .map((tag) => Chip(
                    label: Text(tag),
                    backgroundColor: Colors.blue.shade50,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () => _removeTag(tag),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
