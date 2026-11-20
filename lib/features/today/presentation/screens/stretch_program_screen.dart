import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > Esneme (LIFE-UI-04). Ekran yalnız gösterir: hareketler ve
/// dakika ilerlemesi. Hareket işaretleme ve program kurma sohbette.
class StretchProgramScreen extends ConsumerWidget {
  const StretchProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(stretchProgramVMProvider(date));

    return HealthFrontPage(
      title: l10n.todayStretchTitle,
      children: [
        if (vm.sessions.isEmpty)
          LifeCard(child: Text(s.stretchEmpty, style: LifeType.body(context)))
        else ...[
          LifeHeroCard(
            label: s.programToday,
            value: vm.programName,
            caption: l10n.unitMinutesRange(
              '${vm.loggedMinutes}',
              '${vm.targetMinutes}',
            ),
            progress: vm.progress.clamp(0.0, 1.0),
          ),
          LifeCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Column(
              children: [
                for (final move in vm.sessions)
                  HealthKvRow(
                    title: move.name,
                    subtitle: move.bodyArea,
                    value: l10n.unitMinutesRange(
                      '${move.loggedMinutes}',
                      '${move.targetMinutes}',
                    ),
                    divider: move != vm.sessions.last,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
