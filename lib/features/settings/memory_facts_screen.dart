import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Settings sub-screen that lists the long-term memory cards the AI uses
/// across sessions. Lets the user add, edit, or delete facts. Backed by the
/// encrypted `ai_memory_facts` Hive box via [MemoryFactsService].
class MemoryFactsScreen extends ConsumerStatefulWidget {
  const MemoryFactsScreen({super.key});

  @override
  ConsumerState<MemoryFactsScreen> createState() => _MemoryFactsScreenState();
}

class _MemoryFactsScreenState extends ConsumerState<MemoryFactsScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final facts = ref.watch(memoryFactsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Memory')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'New fact',
                      hintText:
                          'e.g. "Allergic to peanuts." or "Prefers AM workouts."',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    minLines: 1,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.add),
                ),
              ],
            ),
          ),
          if (facts.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'The AI will reference up to ${MemoryFactsService.promptInjectionLimit} facts each session. Add one above to teach it about you.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemCount: facts.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final fact = facts[i];
                  return Dismissible(
                    key: ValueKey(fact.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      color: theme.colorScheme.errorContainer,
                      child: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                    onDismissed: (_) {
                      ref
                          .read(memoryFactsProvider.notifier)
                          .delete(fact.id);
                    },
                    child: ListTile(
                      title: Text(fact.content),
                      subtitle: fact.category == null
                          ? null
                          : Text(
                              fact.category!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                      trailing: Text(
                        '${(fact.confidence * 100).round()}%',
                        style: theme.textTheme.labelSmall,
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

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await ref.read(memoryFactsProvider.notifier).add(text);
    _controller.clear();
  }
}
