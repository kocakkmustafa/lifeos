library;

import 'src/rust/frb_generated.dart';

export 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;

export 'src/rust/api/registry.dart';
export 'src/rust/api/search.dart';
export 'src/rust/api/simple.dart';
export 'src/rust/frb_generated.dart' show RustLib;

/// Köprü bu isolate'te kurulu mu. `RustLib.init` ikinci çağrıda hata verir.
bool get rustBridgeRunning => RustLib.instance.initialized;
