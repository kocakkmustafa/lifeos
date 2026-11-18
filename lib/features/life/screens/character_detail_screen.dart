import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/character/:id` — Gümüş Erik (LIFE-UI-04).
///
/// Karakter özellikleri gerçek günlük / alışkanlık / rutin geçmişinden
/// hesaplanır. Yeterli veri yokken uydurma skor yerine dürüst boş durum.
class CharacterDetailScreen extends StatelessWidget {
  final CharacterTrait trait;

  const CharacterDetailScreen({super.key, required this.trait});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.characterScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.lifeCharacterTitle, style: LifeType.h2(context)),
          const SizedBox(height: LifeTokens.space4),
          LifeCard(
            child: Text(
              l10n.lifeCharacterEmptyMessage,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
