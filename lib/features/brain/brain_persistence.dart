import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';

/// Kalıcı (Drift) beyin yığınını DI'a takmak için Riverpod override'ları.
///
/// Uygulama boot'unda (app/di) açılmış bir [BrainDatabase] ile çağrılır:
/// `ProviderScope(overrides: persistentBrainOverrides(db), child: App())`.
/// Böylece in-memory varsayılanlar Drift impl'leriyle değişir; üst katman
/// (`brainServiceProvider`, `graphRagRetrieverProvider`...) HİÇ değişmez.
List<Override> persistentBrainOverrides(BrainDatabase db) => [
      brainRepositoryProvider.overrideWithValue(DriftBrainRepository(db)),
      semanticIndexProvider.overrideWithValue(DriftSemanticIndex(db)),
    ];
