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

/// Bugün > Sağlık > Kardiyo (LIFE-UI-04). Ekran yalnız gösterir: program,
/// oturumlar ve dakika ilerlemesi. +5/+10/+15/+30 ve özel süre sohbette.
class CardioProgramScreen extends ConsumerWidget {
  const CardioProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(cardioProgramVMProvider(date));

    return HealthFrontPage(
      title: l10n.todayCardioTitle,
      children: [
        if (vm.sessions.isEmpty)
          LifeCard(child: Text(s.cardioEmpty, style: LifeType.body(context)))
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
                for (final session in vm.sessions)
                  HealthKvRow(
                    title: session.name,
                    subtitle: session.zone,
                    value: l10n.unitMinutesRange(
                      '${session.loggedMinutes}',
                      '${session.targetMinutes}',
                    ),
                    divider: session != vm.sessions.last,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
