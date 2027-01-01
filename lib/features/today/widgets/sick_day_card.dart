/// L2-103 — a sick day on Today: the person marks the day, the app asks once
/// whether today's plans are to be put off, and moves only what is ticked
/// after the tap. It gives no advice about health and hides nothing else.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/sick_day.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

final sickDayStateProvider = FutureProvider.autoDispose<SickDayState>((ref) {
  void again() => ref.invalidateSelf();
  // A task told or closed in the chat belongs in the question at once.
  storyWrites.addListener(again);
  ref.onDispose(() => storyWrites.removeListener(again));
  return ref.watch(sickDayServiceProvider).read(ref.watch(todayDateProvider));
});

class SickDayCard extends ConsumerStatefulWidget {
  const SickDayCard({super.key});

  @override
  ConsumerState<SickDayCard> createState() => _SickDayCardState();
}

class _SickDayCardState extends ConsumerState<SickDayCard> {
  /// The plans the person unticked; every other one is ticked.
  final _left = <String>{};
  bool _busy = false;

  /// One action at a time; what is shown is read again after it. [action]
  /// answers whether all of it was done, [failed] is said when it was not.
  Future<void> _run(Future<bool> Function() action, String failed) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    var done = false;
    try {
      done = await action();
    } on HealthValueNotAllowed {
      done = true; // Told already, and nothing failed.
    } on Object catch (e) {
      debugPrint('sick day: not saved (${e.runtimeType})');
    }
    if (!done) messenger.showSnackBar(SnackBar(content: Text(failed)));
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(sickDayStateProvider);
  }

  Future<bool> _putOff(DateTime day, List<SickDayPlan> chosen) async {
    final all = await ref.read(sickDayServiceProvider).putOff(day, chosen);
    if (!mounted) return all;
    // The screens that show the moved plans read them again.
    ref.invalidate(activeRoutinesProvider);
    ref.invalidate(daySummaryRoutinesProvider(day));
    ref.invalidate(educationTasksProvider);
    ref.invalidate(programsRepositoryProvider);
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(sickDayStateProvider);
    // Another account or day is being read: the old answer is not shown.
    final state = async.isReloading ? null : async.value;
    if (state == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final day = ref.watch(todayDateProvider);
    final service = ref.read(sickDayServiceProvider);
    Widget button(String key, String label, VoidCallback? onTap) => TextButton(
      key: Key(key),
      onPressed: _busy ? null : onTap,
      child: Text(label),
    );
    Widget mark(String key, String label, bool sick) => button(
      key,
      label,
      () => _run(() => service.mark(day, sick: sick), l10n.commonNotSavedSnack),
    );
    if (!state.sick) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: mark('sick_day_mark', l10n.sickDayMark, true),
      );
    }
    final chosen = [
      for (final p in state.plans)
        if (!_left.contains(p.id)) p,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LifeCard(
        key: const Key('sick_day_card'),
        title: l10n.sickDayMarked,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.putOff > 0)
              Text(
                l10n.sickDayCount(state.putOff),
                style: LifeType.caption(context),
              ),
            if (state.asks) ...[
              Text(l10n.sickDayAsk, style: LifeType.body(context)),
              for (final p in state.plans)
                // Its own layer: the card's coloured box would hide the ink.
                Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    key: Key('sick_day_plan_${p.id}'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: !_left.contains(p.id),
                    title: Text(p.title, style: LifeType.body(context)),
                    onChanged: _busy
                        ? null
                        : (on) => setState(
                            () => on == true
                                ? _left.remove(p.id)
                                : _left.add(p.id),
                          ),
                  ),
                ),
              Text(l10n.sickDayHow, style: LifeType.caption(context)),
            ],
            Wrap(
              spacing: 8,
              children: [
                if (state.asks) ...[
                  button(
                    'sick_day_put_off',
                    l10n.sickDayPutOff,
                    chosen.isEmpty
                        ? null
                        : () => _run(
                            () => _putOff(day, chosen),
                            l10n.sickDayNotAll,
                          ),
                  ),
                  button(
                    'sick_day_keep',
                    l10n.sickDayKeep,
                    () => _run(() async {
                      await service.keepAll(day);
                      return true;
                    }, l10n.commonNotSavedSnack),
                  ),
                ],
                mark('sick_day_unmark', l10n.sickDayUnmark, false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
