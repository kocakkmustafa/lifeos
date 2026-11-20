import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:lifeos/features/chat/chat_page.dart';

/// LIFE-UI-09c: paylaşım / "anlat" girişi sohbeti açar. Sohbet zaten açıksa
/// (üstünde başka rota olsa bile) rota DEĞİŞMEZ: açık sohbet, taslak ve dinleme
/// korunur; sağlayıcılar zaten dolu, sohbet kendisi tüketir.
void openChatForLaunch(GoRouter router) {
  if (chatPageOpenCount.value > 0) return;
  router.go('/today');
  unawaited(router.push<void>('/chat'));
}
