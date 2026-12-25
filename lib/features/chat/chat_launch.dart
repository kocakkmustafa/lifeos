import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/chat/chat_entry.dart';
import 'package:lifeos/features/chat/chat_page.dart';

/// LIFE-UI-09c: paylaşım / "anlat" girişi sohbeti açar. Sohbet zaten açıksa
/// (üstünde başka rota olsa bile) rota DEĞİŞMEZ: açık sohbet, taslak ve dinleme
/// korunur; sağlayıcılar zaten dolu, sohbet kendisi tüketir.
/// L2-086: kapsayıcı verildiğinde karar TEK yerde, [openChatEntry]'dedir
/// (dışarıdan gelen yol alan bağlamını temizler).
void openChatForLaunch(
  GoRouter router, {
  ProviderContainer? container,
  ChatEntryOrigin origin = ChatEntryOrigin.tell,
}) {
  if (container != null) {
    openChatEntry(
      container,
      router,
      ChatEntryRequest(origin: origin),
      launch: true,
    );
    return;
  }
  if (chatPageOpenCount.value > 0) return;
  router.go('/today');
  unawaited(router.push<void>('/chat'));
}
