/// L2-081 — the task kind's port to the record store. The write itself is
/// [TaskStoryWrites] (one journaled Drift write through the gate the strip
/// hands over); this port takes the owner once, refuses another owner and
/// reads what the store holds for that owner only.
library;

import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/task_story_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/data/repositories/write/task_story_writes.dart'
    show TaskRecordFamily, kTaskKind, taskRecordIdOf;

class GateTaskStoryPort implements TaskStoryPort, TaskStoryEditor {
  GateTaskStoryPort(
    AppDatabase db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _writes = TaskStoryWrites(db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final TaskStoryWrites _writes;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The owner of the active scope when it is [ownerRef]; else null: another
  /// owner's rows are never read or written from here.
  TaskOwner? _ownerOf(String ownerRef) {
    final o = TaskOwner(_scope());
    return o.ownerRef == ownerRef ? o : null;
  }

  static WriteResult _rejected(String why) =>
      WriteResult(status: WriteStatus.rejected, error: why);

  @override
  Future<WriteResult> write(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
    String? closes,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kTaskForeignOwner);
    final w = _write(c, owner);
    final now = _clock();
    final done = state == TaskState.done;
    if (c.op == WriteOp.update) {
      final id = c.replaces;
      if (id == null) return _rejected('asked');
      return _writes.rewrite(
        w,
        taskId: id,
        title: title,
        done: done,
        day: day,
        week: week,
        now: now,
      );
    }
    if (done && closes != null) {
      // A try that already wrote the done task of its own (below) is
      // answered as itself.
      if (!await _writes.has(owner, taskRecordIdOf(c.recordId))) {
        final r = await _writes.close(w, taskId: closes, day: day, now: now);
        final refused = r.status == WriteStatus.failed;
        // Done meanwhile (another strip closed it): nothing new is written;
        // the answer is the close that made it done.
        if (refused && r.error == 'done') {
          return WriteResult(
            status: WriteStatus.applied,
            duplicate: true,
            journalId: await _writes.lastChangeOf(owner, closes),
          );
        }
        // The named task is another owner's: nothing is written.
        if (refused && r.error == kTaskOfAnotherOwner) {
          return _rejected(kTaskOfAnotherOwner);
        }
        // Gone (undone, deleted): the sentence is still a done task, written
        // as one of its own (the main database gate kept nothing of the
        // refused close, so the key is free).
        if (!(refused && r.error == 'gone')) return r;
      }
    }
    return _writes.create(
      w,
      title: title,
      done: done,
      day: day,
      week: done ? null : week,
      now: now,
    );
  }

  static TaskStoryWrite _write(KindWriteContext c, TaskOwner owner) =>
      TaskStoryWrite(
        gate: c.gate,
        owner: owner,
        key: c.key,
        storyRecordId: c.recordId,
        source: c.source,
        occurredAt: c.occurredAt,
      );

  @override
  Future<SavedTask?> saved(String ownerRef, String taskId) async {
    final owner = _ownerOf(ownerRef);
    final t = owner == null ? null : await _writes.standing(owner, taskId);
    return t == null
        ? null
        : (title: t.title, done: t.done, day: t.localDay, week: t.week);
  }

  @override
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kTaskForeignOwner);
    final done = state == TaskState.done, key = taskNameKey(title);
    return savedRowRefusal(
      await _writes.amend(
        _write(c, owner),
        taskId: c.recordId,
        title: title,
        done: done,
        day: day,
        week: week,
        same: (t) =>
            t.done == done && t.localDay == day && taskNameKey(t.title) == key,
      ),
    );
  }

  @override
  Future<WriteResult> remove(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kTaskForeignOwner);
    return savedRowRefusal(
      await _writes.remove(_write(c, owner), taskId: c.recordId),
    );
  }

  static TaskRecord _record(TaskRow t) =>
      TaskRecord(recordId: t.id, title: t.title, done: t.done, day: t.localDay);

  @override
  Future<List<TaskRecord>> openOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    return [for (final t in await _writes.openOn(owner, day)) _record(t)];
  }

  @override
  Future<List<TaskRecord>> doneOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    return [for (final t in await _writes.doneOn(owner, day)) _record(t)];
  }

  @override
  Future<List<TaskRecord>> openTasks(String ownerRef) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    return [
      for (final t in await _writes.tasks(owner))
        if (!t.done) _record(t),
    ];
  }
}
