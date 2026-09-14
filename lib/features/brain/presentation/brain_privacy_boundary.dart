import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';

/// Provider invalidation cannot clear a TextEditingController or a State's
/// cached AI answer. Remount only the Brain-owned subtree on explicit reset.
class BrainPrivacyBoundary extends ConsumerWidget {
  const BrainPrivacyBoundary({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(brainSessionProvider);
    return KeyedSubtree(
      key: ObjectKey(session),
      child: session.isCurrent ? child : const SizedBox.shrink(),
    );
  }
}

/// Revocation is synchronous, unlike the next frame's subtree disposal.
/// Async UI callbacks must check this before publishing or starting more work.
mixin BrainPrivateState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  late final BrainSession _brainSession;

  @override
  void initState() {
    super.initState();
    _brainSession = ref.read(brainSessionProvider);
  }

  bool get brainIsCurrent => mounted && _brainSession.isCurrent;
}
