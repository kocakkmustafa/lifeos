import 'package:go_router/go_router.dart';

import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/features/ritual/ritual_screen.dart';

/// L2-102: only inside `buildAppRouter(ritualEnabled: true)`. A slot name
/// the ritual does not know goes to Today.
final List<RouteBase> ritualRoutes = [
  GoRoute(
    path: '/ritual/:slot',
    redirect: (_, state) =>
        ritualSlotNamed(state.pathParameters['slot']) == null ? '/today' : null,
    builder: (_, state) =>
        RitualScreen(slot: ritualSlotNamed(state.pathParameters['slot'])!),
  ),
];
