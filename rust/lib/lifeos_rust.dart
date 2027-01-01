library;

import 'src/rust/frb_generated.dart';

export 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;

export 'src/rust/api/conflict_rules.dart';
export 'src/rust/api/insights.dart';
export 'src/rust/api/registry.dart';
export 'src/rust/api/search.dart';
export 'src/rust/api/simple.dart';
export 'src/rust/api/write_rules.dart';
export 'src/rust/conflict_rules.dart';
export 'src/rust/frb_generated.dart' show RustLib;
export 'src/rust/write_rules.dart';

/// Köprü bu isolate'te kurulu mu. `RustLib.init` ikinci çağrıda hata verir.
bool get rustBridgeRunning => RustLib.instance.initialized;
