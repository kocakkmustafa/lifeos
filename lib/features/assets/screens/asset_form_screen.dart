import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/assets/:id/edit` — Gümüş Erik (LIFE-UI-05, tuval Varlik1). `/assets/new`
/// rotası LIFE-212 ile kaldırıldı.
///
/// Varlık ekleme/düzenleme formu kalktı: ekranlar gösterir, sohbet yazar. Ama
/// sohbet bugün varlık yazmaz; bu yüzden rotalar bir geçit ekranına açılır
/// ("Sohbette sor"), hiçbir alan ya da kaydet düğmesi yoktur. Depo ve
/// sağlayıcı kodu (AssetsRepository) yerinde durur.
class AssetFormScreen extends StatelessWidget {
  final String? assetId;
  const AssetFormScreen({super.key, this.assetId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: l10n.assetsTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeCard(
            title: s.assetsGateTitle,
            child: Text(s.assetsGateBody, style: LifeType.body(context)),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
