import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/core/config/runtime_flags.dart' show kNehirPrototype;
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/features/home/widgets/discover_lenses_section.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart'
    show financeOwnerEpochProvider;
import 'package:lifeos/features/nehir/nehir_providers.dart'
    show nehirIndeksProvider;
import 'package:lifeos/features/nehir/nehir_screen.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/home` — Keşfet (Gümüş Erik, LIFE-UI-03): the five life areas as one
/// card of rows (monogram, name, one question line, one real metric).
///
/// Every metric is bound to a real provider; an area without data shows no
/// value instead of an invented one. No entry buttons: data entry happens in
/// the chat ("Sohbette ekle"). Row keys `area-row:<route>` are part of the
/// navigation contract (integration helpers, tests).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    this.sourceStrip = kSourceStrip,
    this.progressive = kProgressiveStart,
    this.river = kNehirPrototype,
    this.riverBuilder = _dayRiver,
  });

  static Widget _dayRiver(BuildContext context) =>
      const NehirScreen(embedded: true);

  /// L2-152: the strip's switch (off in release). While on and the phone's
  /// health source is offered, the health card stays also for a person the
  /// old sync connected: its button opens the strip's connect screen.
  final bool sourceStrip;

  /// L2-088: the progressive start (off in release). Off: exactly the former
  /// start screen. On: the stored choice decides; the simple start shows the
  /// chat first and only the areas in use, all of them after
  /// [kStartAllAfterRecordDays] record days; one row switches either way.
  final bool progressive;

  /// L2-224 c: whether the Day River is built in ([kNehirPrototype], off in
  /// release). Only then, and only with [progressive], is it offered as a
  /// third start screen.
  final bool river;

  /// What `/home` shows when the person chose the Day River.
  final WidgetBuilder riverBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final connected = ref.watch(healthSyncProvider).connected;
    // A choice that cannot be read is the former start screen.
    final read = progressive ? ref.watch(startScreenChoiceProvider) : null;
    final choice = read != null && read.hasError
        ? StartScreenChoice.former
        : read?.value;
    // While the stored choice loads, nothing of the areas is shown: no flash
    // of the former start screen before the simple one.
    final loading = progressive && choice == null;
    if (river && choice == StartScreenChoice.river) {
      // The Day River in place of the areas; the same row leads back. While
      // someone types, the row makes room for the river's own line.
      final owner = ref.watch(financeOwnerEpochProvider);
      final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
      return _ReadAgainOnReturn(
        child: Scaffold(
          body: Column(
            children: [
              // The shell's bar below holds the safe area once. The context
              // below the Scaffold: it has taken the keyboard off already,
              // the river must not take it off again.
              Expanded(
                child: Builder(
                  builder: (context) => MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    // Another account: a fresh river, with nothing typed or
                    // answered before.
                    child: KeyedSubtree(
                      key: ValueKey(owner),
                      child: riverBuilder(context),
                    ),
                  ),
                ),
              ),
              if (!typing)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _StartChoiceRow(current: choice!, river: river),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    final simple = choice == StartScreenChoice.simple;
    final usage = simple
        ? StartUsage.of(
            dayKeysByModule: ref.watch(startRecordDaysProvider),
            habits: ref.watch(habitProvider).habits.length,
            assets: ref.watch(assetsListProvider).value?.length ?? 0,
          )
        : null;
    final lenses = loading
        ? const <DiscoverLens>[]
        : usage?.visibleLenses ?? discoverLenses;
    final hidden = loading ? 0 : discoverLenses.length - lenses.length;
    final body = LifeScreenScaffold(
      title: l10n.todayTabAreas,
      trailing: IconButton(
        tooltip: l10n.searchTitle,
        onPressed: () => context.push('/search'),
        constraints: const BoxConstraints(
          minWidth: kLifeTouchTarget,
          minHeight: kLifeTouchTarget,
        ),
        icon: Icon(Icons.search, size: 22, color: p.inkPrimary),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              if (simple) ...[
                Text(l10n.startSimpleIntro, style: LifeType.body(context)),
                const SizedBox(height: 12),
                LifeChatLink(label: l10n.discoverAskInChat),
                const SizedBox(height: 14),
              ] else if (!loading) ...[
                Text(
                  LifeType.upperOf(
                    context,
                    l10n.discoverAreaCount(discoverLenses.length),
                  ),
                  style: LifeType.label(context),
                ),
                const SizedBox(height: 12),
              ],
              // Apple Health / Health Connect primary-feature surface (Apple
              // 2.5.1): visible until the user connects, then hides; with the
              // strip on it stays while the strip offers the phone's source.
              if (!connected ||
                  (sourceStrip &&
                      HealthSourceConnects.current?.offered != null)) ...[
                HealthConnectCard(compact: true, sourceStrip: sourceStrip),
                const SizedBox(height: 14),
              ],
              if (lenses.isNotEmpty)
                LifeEnter(
                  child: LifeCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < lenses.length; i++)
                          _AreaRow(
                            lens: lenses[i],
                            value: _value(context, ref, lenses[i].id),
                            divider: i < lenses.length - 1,
                          ),
                      ],
                    ),
                  ),
                ),
              if (hidden > 0) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.startHiddenAreas(hidden),
                  key: const ValueKey('start-hidden-areas'),
                  style: LifeType.caption(context),
                ),
              ],
              if (!simple && !loading) ...[
                const SizedBox(height: 14),
                LifeChatLink(label: l10n.discoverAskInChat),
              ],
              if (choice != null) ...[
                const SizedBox(height: 8),
                _StartChoiceRow(current: choice, river: river),
              ],
              const SizedBox(height: 12),
              Text(
                '${l10n.discoverNotMedical} ${l10n.discoverNotInvestment}',
                style: LifeType.caption(context),
              ),
            ],
          ),
        ),
      ),
    );
    return progressive ? _ReadAgainOnReturn(child: body) : body;
  }

  /// One real metric per area, or null (no invented number).
  String? _value(BuildContext context, WidgetRef ref, DiscoverLensId id) {
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    switch (id) {
      case DiscoverLensId.health:
        final h = ref.watch(healthAggregatesProvider(date));
        if (h.sleepTstMinutes > 0) {
          return l10n.homeMetricSleep(h.sleepHours.toStringAsFixed(1));
        }
        return h.dietKcal > 0 ? '${h.dietKcal} kcal' : null;
      case DiscoverLensId.finance:
        // v2 L4 honesty: no invented trend; net worth is the only number.
        // No assets yet -> no number: the no-profile USD fallback would show
        // a foreign "$0" that the user never entered (LIFE-UI-14).
        final vm = ref.watch(financeDashboardVMProvider).value;
        if (vm == null || vm.totalAssets == 0) return null;
        return vm.formattedNetWorth;
      case DiscoverLensId.assets:
        final assets = ref.watch(assetsListProvider).value;
        if (assets == null || assets.isEmpty) return null;
        final due =
            ref
                .watch(assetDueItemsProvider)
                .value
                ?.where((item) => item.status == AssetDueStatus.due)
                .length ??
            0;
        return due > 0
            ? l10n.assetsHomeDue(due)
            : l10n.assetsHomeCount(assets.length);
      case DiscoverLensId.educationWork:
        final summary = ref.watch(educationSummaryProvider(date));
        return summary.totalMinutes > 0
            ? l10n.homeMetricMinutesToday(summary.totalMinutes)
            : null;
      case DiscoverLensId.life:
        final habits = ref.watch(habitProvider).habits.length;
        return habits > 0 ? l10n.homeMetricHabits(habits) : null;
    }
  }
}

/// `/home` stays in the tree under the chat and the area screens. Each time
/// the person comes back to it, what they used is read again, so a record
/// added meanwhile shows its area at once.
class _ReadAgainOnReturn extends ConsumerStatefulWidget {
  const _ReadAgainOnReturn({required this.child});
  final Widget child;

  @override
  ConsumerState<_ReadAgainOnReturn> createState() => _ReadAgainOnReturnState();
}

class _ReadAgainOnReturnState extends ConsumerState<_ReadAgainOnReturn> {
  GoRouterDelegate? _delegate;
  String? _path;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.maybeOf(context)?.routerDelegate;
    if (identical(delegate, _delegate)) return;
    _delegate?.removeListener(_changed);
    _delegate = delegate?..addListener(_changed);
    _path = _currentPath();
  }

  /// The location of the top route: a pushed chat or area screen above
  /// `/home` is the last match, while the list's uri may stay `/home`.
  String? _currentPath() =>
      _delegate?.currentConfiguration.lastOrNull?.matchedLocation;

  void _changed() {
    final before = _path;
    _path = _currentPath();
    if (_path == '/home' && before != '/home' && mounted) {
      ref.invalidate(startRecordDaysProvider);
      ref.invalidate(assetsListProvider);
      ref.invalidate(nehirIndeksProvider);
    }
  }

  @override
  void dispose() {
    _delegate?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The one place that switches the start screen, both ways, at any time.
/// It changes only what `/home` shows first; no record is touched.
class _StartChoiceRow extends ConsumerWidget {
  const _StartChoiceRow({required this.current, required this.river});
  final StartScreenChoice current;

  /// The Day River is offered as a third choice (L2-224 c).
  final bool river;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    Widget button(Key key, StartScreenChoice target, String label) =>
        TextButton(
          key: key,
          style: TextButton.styleFrom(
            minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
          ),
          onPressed: () async {
            try {
              await ref.read(startScreenChoiceProvider.notifier).choose(target);
            } catch (_) {
              // Not saved: the start screen stays as it is; the person is
              // told.
              if (!context.mounted) return;
              ScaffoldMessenger.maybeOf(
                context,
              )?.showSnackBar(SnackBar(content: Text(l10n.genericError)));
            }
          },
          child: Text(label),
        );
    final former = current == StartScreenChoice.former;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Wrap(
        children: [
          if (former)
            button(
              const ValueKey('start-choice'),
              StartScreenChoice.simple,
              l10n.startShowSimple,
            )
          else
            button(
              const ValueKey('start-choice'),
              StartScreenChoice.former,
              l10n.startShowFormer,
            ),
          if (former && river)
            button(
              const ValueKey('start-choice-river'),
              StartScreenChoice.river,
              l10n.startShowRiver,
            ),
        ],
      ),
    );
  }
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({
    required this.lens,
    required this.value,
    required this.divider,
  });
  final DiscoverLens lens;
  final String? value;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final title = DiscoverLensesSection.titleFor(l10n, lens.id);
    final question = DiscoverLensesSection.questionFor(l10n, lens.id);
    return Semantics(
      button: true,
      label: [title, question, ?value].join('. '),
      excludeSemantics: true,
      onTap: () => context.push(lens.route),
      child: InkWell(
        key: ValueKey('area-row:${lens.route}'),
        onTap: () => context.push(lens.route),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      DiscoverLensesSection.iconFor(lens.id),
                      size: 20,
                      color: p.accentText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: LifeType.body(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(question, style: LifeType.caption(context)),
                      ],
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        style: LifeType.numInline(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: p.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
