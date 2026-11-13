import 'package:go_router/go_router.dart';

import 'package:lifeos/features/nehir/nehir_screen.dart';

/// LIFE-UX-04: yalnız `buildAppRouter(nehirEnabled: true)` içinde eklenir.
final List<RouteBase> nehirRoutes = [
  GoRoute(path: '/nehir', builder: (_, _) => const NehirScreen()),
];
