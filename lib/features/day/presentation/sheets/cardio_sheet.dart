import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';
import '../../domain/sources.dart';

class CardioSheet extends ConsumerWidget {
  final String dayId;
  const CardioSheet({super.key, required this.dayId});

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final currentCardio = snapshotAsync.value?.health.cardio.effective['duration'] ?? 0;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            const Text("Cardio Duration", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text("$currentCardio min", style: const TextStyle(color: Colors.orangeAccent, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                    _CardioButton(text: "+15m", value: 15, onTap: (v) => _addCardio(ref, v)),
                    _CardioButton(text: "+30m", value: 30, onTap: (v) => _addCardio(ref, v)),
                    _CardioButton(text: "+45m", value: 45, onTap: (v) => _addCardio(ref, v)),
                ],
            ),
             const SizedBox(height: 12),
             Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CardioButton(text: "+60m", value: 60, onTap: (v) => _addCardio(ref, v)),
                ],
            ),
            const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _addCardio(WidgetRef ref, int minutes) async {
      // NOTE: Controller doesn't have 'add' logic for cardio yet, it's 'update'.
      // So we need to calculate locally OR update controller to support 'add'?
      // CardioSheet was reading repo directly.
      // Let's rely on READ-MODIFY-WRITE here by reading state from controller.
      
      final currentSnapshot = ref.read(dayControllerProvider).value;
      if (currentSnapshot == null) return;
      
      final current = currentSnapshot.health.cardio.effective['duration'];
      final currentInt = (current is num) ? current.toInt() : 0;
      final newValue = currentInt + minutes;
      
      await ref.read(dayControllerProvider.notifier).logCardio(
        {'duration': newValue}, 
        source: ValueSource.manual,
      );
      
      if (ref.context.mounted) Navigator.pop(ref.context);
  }
}

class _CardioButton extends StatelessWidget {
    final String text;
    final int value;
    final Function(int) onTap;
    const _CardioButton({required this.text, required this.value, required this.onTap});

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: () => onTap(value),
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                ),
                child: Text(text, style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
            ),
        );
    }
}
