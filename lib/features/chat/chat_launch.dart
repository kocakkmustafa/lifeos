import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/chat/chat_entry.dart';

/// LIFE-UI-09c: paylaşım / "anlat" girişi sohbeti açar. Sohbet zaten açıksa
/// (üstünde başka rota olsa bile) rota DEĞİŞMEZ: açık sohbet, taslak ve dinleme
/// korunur; sağlayıcılar zaten dolu, sohbet kendisi tüketir.
/// L2-086: karar TEK yerde, [openChatEntry]'dedir; dışarıdan gelen yol alan
/// bağlamını temizler, [voice] sohbetin mikrofonunu ister.
void openChatForLaunch(
  GoRouter router, {
  required ProviderContainer container,
  ChatEntryOrigin origin = ChatEntryOrigin.tell,
  bool voice = false,
}) => openChatEntry(
  container,
  router,
  ChatEntryRequest(origin: origin, voice: voice),
  launch: true,
);
