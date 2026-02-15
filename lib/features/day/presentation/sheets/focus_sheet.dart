import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';
import '../../domain/sources.dart';

class FocusSheet extends ConsumerWidget {
  final String dayId;
  const FocusSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final currentFocus = snapshotAsync.value?.education.focus.effective['duration'] ?? 0;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            const Text("Focus Time", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text("$currentFocus min", style: const TextStyle(color: Colors.blueAccent, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                    _FocusButton(text: "+25m", value: 25, onTap: (v) => _addFocus(ref, v)),
                    _FocusButton(text: "+50m", value: 50, onTap: (v) => _addFocus(ref, v)),
                ],
            ),
             const SizedBox(height: 12),
             Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _FocusButton(text: "+15m", value: 15, onTap: (v) => _addFocus(ref, v)),
                  _FocusButton(text: "+60m", value: 60, onTap: (v) => _addFocus(ref, v)),
                ],
            ),
            const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _addFocus(WidgetRef ref, int minutes) {
    ref.read(dayControllerProvider.notifier).logFocus(minutes, source: ValueSource.manual);
    Navigator.pop(ref.context);
  }
}

class _FocusButton extends StatelessWidget {
    final String text;
    final int value;
    final Function(int) onTap;
    const _FocusButton({required this.text, required this.value, required this.onTap});

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: () => onTap(value),
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.withValues(alpha: 0.5)),
                ),
                child: Text(text, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            ),
        );
    }
}
