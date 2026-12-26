/// L2-086 — one way into the chat. Every link, shortcut and launch that opens
/// the chat sends a [ChatEntryRequest]; one action (bound at start through
/// [ChatEntryPort]) decides what happens. This file is pure: shared widgets
/// may not import the chat, so they call the port.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/shared/design/tokens.dart' show LifeDomain;

/// Where a way into the chat came from.
enum ChatEntryOrigin {
  today,
  home,
  area,
  dock,
  question,
  tell,
  share,
  watch,
  assistant,
  ritual,
}

@immutable
class ChatEntryRequest {
  const ChatEntryRequest({
    required this.origin,
    this.area,
    this.screen,
    this.voice = false,
    this.ritual,
  });

  /// A link on a screen: the origin and the area come from [screen].
  factory ChatEntryRequest.fromScreen(String screen) {
    final path = _clean(screen);
    final area = areaForScreen(path);
    final origin = switch (path) {
      '/today' => ChatEntryOrigin.today,
      '/home' => ChatEntryOrigin.home,
      _ => ChatEntryOrigin.area,
    };
    return ChatEntryRequest(origin: origin, area: area, screen: path);
  }

  final ChatEntryOrigin origin;

  /// The area of the screen the link sat on; null = no area context.
  final LifeDomain? area;

  /// The route path the link sat on.
  final String? screen;

  /// Starts the chat's microphone (Tell ways only).
  final bool voice;

  /// 'morning' or 'evening' (L2-102); null otherwise.
  final String? ritual;

  @override
  bool operator ==(Object other) =>
      other is ChatEntryRequest &&
      other.origin == origin &&
      other.area == area &&
      other.screen == screen &&
      other.voice == voice &&
      other.ritual == ritual;

  @override
  int get hashCode => Object.hash(origin, area, screen, voice, ritual);

  @override
  String toString() =>
      'ChatEntryRequest($origin, area: $area, screen: $screen, '
      'voice: $voice, ritual: $ritual)';
}

String _clean(String path) {
  final noQuery = path.split('?').first;
  return noQuery.length > 1 && noQuery.endsWith('/')
      ? noQuery.substring(0, noQuery.length - 1)
      : noQuery;
}

bool _under(String path, String root) =>
    path == root || path.startsWith('$root/');

/// The one map from a route path to its area (contract L2-086 section 3).
/// Today, the home hub, search, settings, insights and categories have none.
LifeDomain? areaForScreen(String screen) {
  final path = _clean(screen);
  if (_under(path, '/health') || _under(path, '/today/health')) {
    return LifeDomain.health;
  }
  if (_under(path, '/finance') || path == '/settings/finance-rules') {
    return LifeDomain.finance;
  }
  if (_under(path, '/education')) return LifeDomain.education;
  if (path == '/life-dashboard' ||
      _under(path, '/life') ||
      _under(path, '/routines') ||
      _under(path, '/programs') ||
      _under(path, '/trackers') ||
      _under(path, '/templates')) {
    return LifeDomain.life;
  }
  if (_under(path, '/assets')) return LifeDomain.vehicle;
  return null;
}

typedef ChatEntryOpener =
    void Function(BuildContext context, ChatEntryRequest request);

/// The place the one action is bound (at start, by the router). Unbound
/// (widget tests with their own router) a way in only pushes `/chat`.
abstract final class ChatEntryPort {
  static ChatEntryOpener? _opener;

  static void bind(ChatEntryOpener opener) => _opener = opener;

  @visibleForTesting
  static void unbind() => _opener = null;

  @visibleForTesting
  static bool get bound => _opener != null;

  static void open(BuildContext context, ChatEntryRequest request) {
    final opener = _opener;
    if (opener != null) {
      opener(context, request);
    } else {
      context.push('/chat');
    }
  }

  /// A link on the screen [context] belongs to.
  static void openFromScreen(BuildContext context) {
    String screen;
    try {
      screen = GoRouterState.of(context).uri.path;
    } on Object {
      screen = '';
    }
    open(context, ChatEntryRequest.fromScreen(screen));
  }
}
