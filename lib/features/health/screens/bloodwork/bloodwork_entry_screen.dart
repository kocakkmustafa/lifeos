import 'package:flutter/material.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/bloodwork/entry` (LIFE-UI-04): the value-entry form is gone. The
/// route stays; the screen points to chat ("Sohbette ekle"). [markerId] only
/// names the selected marker.
class BloodworkEntryScreen extends StatelessWidget {
  final String? markerId;
  const BloodworkEntryScreen({super.key, this.markerId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final marker = markerId == null ? null : findMarker(markerId!);
    return LifeScreenScaffold(
      title: l10n.healthBloodworkEntryTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (marker != null) ...[
                  Text(
                    s.bloodEntryMarker(marker.nameOf(l10n)),
                    style: LifeType.cardTitle(context),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(s.bloodEntryBody, style: LifeType.body(context)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LifeChatLink(label: s.chatAdd),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
