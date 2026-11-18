import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/character/:id` — Claude Design V2.
///
/// Character traits are derived from real journal / habit / routine history.
/// Until there is enough signal to compute them honestly, this screen shows
/// the app's standard empty state rather than fabricated sample scores.
class CharacterDetailScreen extends StatelessWidget {
  final CharacterTrait trait;

  const CharacterDetailScreen({super.key, required this.trait});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.lifeTopBarCharacter,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.lifeCharacterTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          EmptyState(
            icon: Icons.psychology_outlined,
            message: l10n.lifeCharacterEmptyMessage,
          ),
        ],
      ),
    );
  }
}
