import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/features/categories/varlik_b_parts.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

const _maxPinned = 6;

/// `/trackers` — Gümüş Erik (LIFE-UI-05, tuval Varlik3).
///
/// Okuma ekranı: sabitlenenler ve diğer izleyiciler, hedefleriyle. İzleyici
/// kurma/düzenleme formu yoktur (sohbet izleyici kurmaz: "Sohbette sor");
/// sabitleme ve arşivleme menüsü kalır.
class TrackersScreen extends ConsumerStatefulWidget {
  const TrackersScreen({super.key});

  @override
  ConsumerState<TrackersScreen> createState() => _TrackersScreenState();
}

class _TrackersScreenState extends ConsumerState<TrackersScreen> {
  bool _archivedView = false;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(allTrackersProvider);
    final shown = all.where((t) => t.isArchived == _archivedView).toList();
    final pinned =
        shown.where((t) => t.pinnedRank != null && !t.isArchived).toList()
          ..sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    final others = shown.where((t) => !pinned.contains(t)).toList();

    return LifeScreenScaffold(
      title: l10n.trackersTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(s.trkIntro, style: LifeType.caption(context)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              LifeChip(
                key: const Key('tracker_view_active'),
                label: s.trkActive,
                selected: !_archivedView,
                onTap: () => setState(() => _archivedView = false),
              ),
              LifeChip(
                key: const Key('tracker_view_archived'),
                label: s.trkArchived,
                selected: _archivedView,
                onTap: () => setState(() => _archivedView = true),
              ),
            ],
          ),
          if (shown.isEmpty) ...[
            const SizedBox(height: 12),
            VarlikBNote(_archivedView ? s.trkEmptyArchived : s.trkEmptyActive),
          ],
          if (pinned.isNotEmpty) ...[
            VarlikBLabel(s.trkPinned(pinned.length, _maxPinned)),
            _list(context, s, l10n, pinned, all),
          ],
          if (others.isNotEmpty) ...[
            if (pinned.isNotEmpty) VarlikBLabel(s.trkOthers),
            if (pinned.isEmpty) const SizedBox(height: 12),
            _list(context, s, l10n, others, all),
          ],
          const SizedBox(height: 16),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }

  Widget _list(
    BuildContext context,
    LifeStrings s,
    AppLocalizations l10n,
    List<Tracker> items,
    List<Tracker> all,
  ) {
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            VarlikBRow(
              key: ValueKey('tracker_item_${items[i].id}'),
              title: items[i].title,
              subtitle: _subtitle(s, l10n, items[i]),
              divider: i != items.length - 1,
              onTap: () => context.push('/trackers/${items[i].id}'),
              trailing: PopupMenuButton<_TrackerAction>(
                key: ValueKey('tracker_menu_${items[i].id}'),
                tooltip: s.trkMenu,
                onSelected: (a) => _handle(context, items[i], a),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: items[i].pinnedRank == null
                        ? _TrackerAction.pin
                        : _TrackerAction.unpin,
                    child: Text(
                      items[i].pinnedRank == null
                          ? l10n.trackersMenuPin
                          : l10n.trackersMenuUnpin,
                    ),
                  ),
                  if (items[i].pinnedRank != null) ...[
                    PopupMenuItem(
                      value: _TrackerAction.moveUp,
                      child: Text(l10n.trackersMenuMoveUp),
                    ),
                    PopupMenuItem(
                      value: _TrackerAction.moveDown,
                      child: Text(l10n.trackersMenuMoveDown),
                    ),
                  ],
                  PopupMenuItem(
                    value: _TrackerAction.archive,
                    child: Text(
                      items[i].isArchived
                          ? l10n.trackersMenuUnarchive
                          : l10n.trackersMenuArchive,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _subtitle(LifeStrings s, AppLocalizations l10n, Tracker t) {
    final type = switch (t.valueType) {
      TrackerValueType.boolean => l10n.trackerDetailTypeBoolean,
      TrackerValueType.text => l10n.trackerDetailTypeText,
      TrackerValueType.scale => l10n.trackerDetailTypeScale,
      TrackerValueType.numeric =>
        t.unit.isEmpty
            ? l10n.trackerDetailTypeNumeric
            : l10n.trackerDetailTypeNumericWithUnit(t.unit),
    };
    final v = t.targetValue;
    if (v == null) return type;
    final dir = switch (t.targetDirectionEnum) {
      TargetDirection.atLeast => l10n.trackersDirectionAtLeast,
      TargetDirection.atMost => l10n.trackersDirectionAtMost,
      TargetDirection.exact => l10n.trackersDirectionExact,
    };
    final target = t.unit.isEmpty
        ? varlikBNumber(v)
        : '${varlikBNumber(v)} ${t.unit}';
    return '$type · $dir $target';
  }

  Future<void> _handle(
    BuildContext context,
    Tracker tracker,
    _TrackerAction action,
  ) async {
    switch (action) {
      case _TrackerAction.pin:
        await _pin(context, tracker);
      case _TrackerAction.unpin:
        await _unpin(tracker);
      case _TrackerAction.moveUp:
        await _move(tracker, -1);
      case _TrackerAction.moveDown:
        await _move(tracker, 1);
      case _TrackerAction.archive:
        final next = !tracker.isArchived;
        try {
          await TrackerWriter.updateTracker(
            id: tracker.id,
            title: tracker.title,
            isArchived: next,
            pinnedRank: next ? null : tracker.pinnedRank,
            setPinnedRank: next,
          );
          if (mounted) ref.read(appRefreshProvider.notifier).bump();
        } on TrackerLimitReached {
          if (!context.mounted) return;
          await showPaywall(
            context,
            contextLabel: AppLocalizations.of(context)!.paywallLabelTrackers,
          );
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
          );
        }
    }
  }

  List<Tracker> _pinnedOf(List<Tracker> all) {
    final items = all
        .where((t) => t.pinnedRank != null && !t.isArchived)
        .toList();
    items.sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    return items;
  }

  Future<void> _pin(BuildContext context, Tracker tracker) async {
    final pinned = _pinnedOf(ref.read(allTrackersProvider));
    if (pinned.length >= _maxPinned) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.trackersMaxPinned),
          ),
        );
      }
      return;
    }
    final nextRank = pinned.isEmpty ? 0 : pinned.last.pinnedRank! + 1;
    await TrackerWriter.updateTracker(
      id: tracker.id,
      title: tracker.title,
      pinnedRank: nextRank,
      setPinnedRank: true,
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _unpin(Tracker tracker) async {
    await TrackerWriter.updateTracker(
      id: tracker.id,
      title: tracker.title,
      pinnedRank: null,
      setPinnedRank: true,
    );
    final pinned =
        ref
            .read(allTrackersProvider)
            .where((t) => t.pinnedRank != null && t.id != tracker.id)
            .toList()
          ..sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    await _reindex(pinned);
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _move(Tracker tracker, int direction) async {
    if (tracker.pinnedRank == null) return;
    final pinned = _pinnedOf(ref.read(allTrackersProvider));
    final index = pinned.indexWhere((t) => t.id == tracker.id);
    if (index == -1) return;
    final next = index + direction;
    if (next < 0 || next >= pinned.length) return;
    final tmp = pinned[index];
    pinned[index] = pinned[next];
    pinned[next] = tmp;
    await _reindex(pinned);
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _reindex(List<Tracker> pinned) async {
    for (var i = 0; i < pinned.length; i++) {
      final t = pinned[i];
      if (t.pinnedRank == i) continue;
      await TrackerWriter.updateTracker(
        id: t.id,
        title: t.title,
        pinnedRank: i,
        setPinnedRank: true,
      );
    }
  }
}

enum _TrackerAction { pin, unpin, moveUp, moveDown, archive }
