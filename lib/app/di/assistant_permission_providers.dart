/// L2-164 — the store of the assistant's two permissions, per owner.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';

final assistantPermissionStoreProvider = Provider<AssistantPermissionStore>(
  (ref) => const AssistantPermissionStore(),
);
