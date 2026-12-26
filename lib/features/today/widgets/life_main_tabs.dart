import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
import 'package:lifeos/shared/design/life_kit.dart';

/// Gümüş Erik dok (LIFE-UI-01): Bugün · Keşfet · [LifeOS logosu] · İçgörü · Ben.
///
/// Dok [AppShell] içinde TEK yerde durur; ekranlar artık kendi alt çubuğunu
/// taşımaz. `activeId` değerleri eski sekme kimlikleriyle aynıdır
/// (`today`, `home` = Keşfet, `insights`, `me`). Logo düğmesi sohbeti TAM
/// sayfa açar (`/chat`).
class LifeMainTabs extends StatelessWidget {
  final String activeId;
  const LifeMainTabs({super.key, required this.activeId});

  /// Dokun altındaki toplam yükseklik: dok + üst boşluk + alt güvenli alan.
  static double extentOf(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    return kLifeDockHeight + _topGap + (safe > _minBottom ? safe : _minBottom);
  }

  static const double _topGap = 8;
  static const double _minBottom = 8;

  static const _routes = {
    'today': '/today',
    'home': '/home',
    'insights': '/insights/cross-domain',
    'me': '/settings',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: _minBottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, _topGap, 16, 0),
        child: LifeDock(
          selectedId: activeId,
          onChanged: (id) {
            final route = _routes[id];
            if (route != null) context.go(route);
          },
          onLogoTap: () => ChatEntryPort.open(
            context,
            const ChatEntryRequest(origin: ChatEntryOrigin.dock),
          ),
          logoLabel: 'LifeOS',
          logo: const ClipOval(
            child: Image(
              image: AssetImage('assets/brand/aurora-dark-l-master.png'),
              width: kLifeLogoSize,
              height: kLifeLogoSize,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          items: [
            LifeDockItem('today', l10n.todayTabToday, Icons.wb_sunny_outlined),
            LifeDockItem('home', l10n.todayTabAreas, Icons.explore_outlined),
            LifeDockItem(
              'insights',
              l10n.todayTabInsights,
              Icons.lightbulb_outline,
            ),
            LifeDockItem('me', l10n.todayTabMe, Icons.person_outline),
          ],
        ),
      ),
    );
  }
}
