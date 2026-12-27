/// L2-100 — keeps the brain's water and sleep day cells in line with the day
/// entries saved from a story: at start, after every change made through the
/// write gate (save, correction, deletion, undo), after an account change and
/// after an answer about a memory category. One run at a time; a change during a run starts another one.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void>? _run;
bool _again = false;
Zone _home = Zone.current;
bool _bound = false;

void bindStoryBrain() {
  _home = Zone.current;
  unbindStoryBrain();
  _bound = true;
  HealthEntryStore.changes.addListener(_told);
  BackupLifecycle.changes.addListener(_told);
  MemoryCategoryPreferences.changes.addListener(_told);
  _told();
}

void unbindStoryBrain() {
  _bound = false;
  HealthEntryStore.changes.removeListener(_told);
  BackupLifecycle.changes.removeListener(_told);
  MemoryCategoryPreferences.changes.removeListener(_told);
}

void _told() {
  if (!_bound) return;
  _again = true;
  // In the zone of the start: not inside the locks of the write that told us
  // (the lock is reentrant by zone).
  _run ??= _home.run(_drain);
}

/// The running pass, for tests and for a caller that reads right after.
Future<void> storyBrainSettled() async {
  while (_run != null) {
    await _run;
  }
}

Future<void> _drain() async {
  // The change that told us is finished first (its lock, its listeners).
  await Future<void>.value();
  try {
    while (_again && _bound) {
      _again = false;
      try {
        await _settle();
      } on BrainOperationCancelled {
        // The account changed: its own change starts the next pass.
      } catch (e) {
        // The entries stand; the next change or start tries again.
        debugPrint('story_brain: settle skipped (${e.runtimeType})');
      }
    }
  } finally {
    _run = null;
  }
}

Future<void> _settle() async {
  final store = BrainStore.bound;
  if (store == null || BackupLifecycle.isWiping) return;
  final session = store.session;
  final scope = ScopeService.currentScope();
  void check() {
    session.checkCurrent();
    if (ScopeService.currentScope() != scope) {
      throw const BrainOperationCancelled();
    }
  }

  if (session.ownerRef != ownerRefForScope(scope)) return;
  final learnFrom = StoryShareReset.of(await SharedPreferences.getInstance());
  check();
  await StoryDayCells(
    learnFrom: learnFrom,
    repo: session.repository,
    mayLearn: () async {
      final prefs = await SharedPreferences.getInstance();
      return MemoryLearningPreference.isOn(prefs) &&
          MemoryCategoryPreferences.enabledIn(prefs).contains('health');
    },
    entries: () async {
      final box = await HealthEntryStore.open();
      check();
      return [
        for (final k in HealthEntryStore.keysOf(box, scope))
          if (box.get(k) case final Map raw) ?_amountOf(raw),
      ];
    },
    checkCurrent: check,
  ).settle();
}

DayAmount? _amountOf(Map raw) {
  final type = raw['trackerType'];
  final sleep = type == TrackerTypes.sleepTstMin;
  if (!sleep && type != TrackerTypes.hydrationMl) return null;
  // Both were saved from a card of the chat and told to nobody else.
  final story =
      raw['source'] == kStoryEntrySource || raw['source'] == kAiChatEntrySource;
  // Only what reaches the brain by itself decides a day beside a story.
  if (!story && raw['source'] != 'quick_capture') return null;
  final value = raw['value'];
  final id = raw['id'];
  final day = '${raw['date']}'.split('T').first;
  final createdAt = DateTime.tryParse('${raw['createdAt']}');
  if (value is! num ||
      id is! String ||
      createdAt == null ||
      DateTime.tryParse(day) == null) {
    return null;
  }
  return (
    id: id,
    day: day,
    sleep: sleep,
    amount: value.toDouble(),
    story: story,
    imported: switch (raw['meta']) {
      final Map m => m[kEntryImported] == true,
      _ => false,
    },
    createdAt: createdAt,
  );
}
