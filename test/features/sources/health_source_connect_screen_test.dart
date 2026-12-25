// L2-152 — the connect screen of the phone's health source: the person sees
// what is read, taps connect, sees the first result with its counts, saves
// only with yes, and one undo takes it back; a refused source says so and
// offers no save; an error shows a retry. The way is a stand-in here (its
// real gate and binding are proved in
// test/app/di/health_source_connect_binding_test.dart). All data invented.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/domain/sources/source_adapter.dart'
    show SourceCancelFlag;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart' show LifeButton;

StripItem _item(String day, {StripItemState state = StripItemState.open}) {
  final ref = SourceRecordRef(
    sourceId: 'healthkit',
    externalId: 'x-$day',
    readAt: DateTime(2026, 12, 7),
  );
  return StripItem(
    itemId: sourceItemId(ref),
    alternatives: [
      StripAlternative(
        HabitCheckProposal(
          ref: ref,
          routineId: 'r-1',
          habit: 'Walk',
          day: day,
          skipped: false,
        ),
        StoryInput(
          inputId: 'src:health',
          text: '',
          ownerRef: 'acct:a',
          writtenAt: DateTime(2026, 12, 7),
        ),
      ),
    ],
    verdict: kSourceVerdict,
    source: ref,
    state: state,
    journalId: state == StripItemState.saved ? 'j-$day' : null,
  );
}

SourceBatch _batch(
  List<StripItem> items,
  SourceState state, {
  List<SourceReject> rejects = const [],
}) => SourceBatch(
  ownerRef: 'acct:a',
  rejects: rejects,
  status: SourceStatus(
    sourceId: 'healthkit',
    state: state,
    lastReadAt: DateTime(2026, 12, 7, 9),
  ),
  items: items,
);

class _Way implements HealthSourceConnect {
  _Way({this.state = SourceState.ok, this.fail = false, this.rejects = 0});
  final SourceState state;
  final int rejects;
  bool fail;
  final calls = <String>[];

  /// The stored row; a choice changes it like the real strip.
  SourceStatus? row;
  Set<String>? types;
  int? days;

  SourceCancelFlag? flag;

  /// When set, a read waits for it.
  Completer<void>? hold;

  /// The types this phone's store can give.
  List<String> storeGives = const ['sleep', 'workout'];

  /// The status or the store cannot be read.
  bool failLoad = false;

  @override
  Future<SourceStatus?> status(SourceId id) async {
    if (failLoad) throw StateError('store');
    return row;
  }

  @override
  Future<HealthReadChoice> choice(SourceId id) async =>
      HealthReadChoice(offered: storeGives, types: storeGives.toSet(), days: 7);

  /// The choice cannot be written.
  bool failChoose = false;

  @override
  Future<void> choose(SourceId id, SourceChoice choice) async {
    calls.add('choose ${choice.name}');
    if (failChoose) throw StateError('store');
    row = choice == SourceChoice.forget
        ? null
        : SourceStatus(
            sourceId: id,
            state: SourceState.ok,
            lastReadAt: DateTime(2026, 12, 7, 9),
            choice: choice,
          );
  }

  @override
  Future<HealthConnectRead> connect(
    SourceId id, {
    Set<String>? types,
    int? days,
    SourceCancelFlag? cancel,
  }) async {
    calls.add('connect');
    this.types = types;
    this.days = days;
    flag = cancel;
    await hold?.future;
    if (fail) throw StateError('platform');
    return HealthConnectRead(
      sourceId: id,
      batch: _batch(
        state == SourceState.ok
            ? [_item('2026-12-05'), _item('2026-12-06')]
            : const [],
        state,
        rejects: [
          for (var i = 0; i < rejects; i++)
            SourceReject(i + 1, kHealthRejectNoTarget),
        ],
      ),
    );
  }

  @override
  Future<HealthConnectSaved> save(HealthConnectRead r) async {
    calls.add('save');
    return HealthConnectSaved(
      batch: _batch([
        _item('2026-12-05', state: StripItemState.saved),
        _item('2026-12-06', state: StripItemState.saved),
      ], SourceState.ok),
      saved: 2,
    );
  }

  @override
  Future<int> undo(HealthConnectSaved s) async {
    calls.add('undo');
    return 2;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final _en = lookupAppLocalizations(const Locale('en'));

Widget _app(_Way way) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: HealthSourceConnectScreen(connector: way, sourceId: 'healthkit'),
);

void main() {
  testWidgets('connect, first result with counts, save after yes, one '
      'undo', (t) async {
    final way = _Way();
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    expect(
      find.text(_en.healthConnectBody(_en.healthSourceApple)),
      findsOneWidget,
    );
    expect(way.calls, isEmpty);

    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(way.calls, ['connect']);
    expect(find.text(_en.srcImportPreviewNote), findsOneWidget);
    expect(find.text(_en.srcImportToAdd(2)), findsOneWidget);
    expect(find.text(_en.srcImportKnown(0)), findsOneWidget);
    expect(find.text(_en.srcStateOk), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('health-save')));
    await t.pumpAndSettle();
    expect(way.calls.last, 'save');
    expect(find.text(_en.srcImportSaved(2)), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('health-undo')));
    await t.pumpAndSettle();
    expect(way.calls.last, 'undo');
    expect(find.text(_en.srcImportUndone(2)), findsOneWidget);
  });

  testWidgets('records no kind takes are counted as not taken, with their '
      'reason; none shows no line', (t) async {
    final way = _Way(rejects: 3);
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(find.text(_en.srcImportRefused(3)), findsOneWidget);
    expect(find.text('3 · ${_en.srcImportReasonNoTarget}'), findsOneWidget);
    expect(find.text(_en.srcImportToAdd(2)), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(_Way()));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-count-refused')), findsNothing);
  });

  testWidgets('a refused source says so and offers no save', (t) async {
    final way = _Way(state: SourceState.refused);
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('health-connect-refused')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('health-save')), findsNothing);
  });

  testWidgets('a read that ended in an error says it could not read, not '
      'that access was refused', (t) async {
    await t.pumpWidget(_app(_Way(state: SourceState.error)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-connect-failed')), findsOneWidget);
    expect(find.byKey(const ValueKey('health-connect-refused')), findsNothing);
    expect(find.byKey(const ValueKey('health-save')), findsNothing);
  });

  testWidgets('an error shows the failed state and a retry that reads again', (
    t,
  ) async {
    final way = _Way(fail: true);
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-failed')), findsOneWidget);
    way.fail = false;
    await t.tap(find.byKey(const ValueKey('health-retry')));
    await t.pumpAndSettle();
    expect(way.calls, ['connect', 'connect']);
    expect(find.text(_en.srcImportToAdd(2)), findsOneWidget);
  });

  testWidgets('types and period are chosen before the read and said in '
      'words; the read gets only the chosen ones', (t) async {
    final way = _Way();
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    final all = '${_en.healthTypeSleep}, ${_en.healthTypeWorkout}';
    expect(
      find.text(_en.healthReadSummary(all, _en.healthReadPeriod(7))),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('health-type-workout')));
    await t.tap(find.byKey(const ValueKey('health-days-30')));
    await t.pumpAndSettle();
    expect(
      find.text(
        _en.healthReadSummary(_en.healthTypeSleep, _en.healthReadPeriod(30)),
      ),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(way.types, {'sleep'});
    expect(way.days, 30);

    // Nothing chosen: no read can start.
    await t.pumpWidget(const SizedBox());
    final none = _Way();
    await t.pumpWidget(_app(none));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-type-sleep')));
    await t.tap(find.byKey(const ValueKey('health-type-workout')));
    await t.pumpAndSettle();
    expect(find.text(_en.healthReadNothing), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pumpAndSettle();
    expect(none.calls, isEmpty);
  });

  testWidgets('pause and read now are reachable on the status row; paused, '
      'no read starts', (t) async {
    final way = _Way()
      ..row = SourceStatus(
        sourceId: 'healthkit',
        state: SourceState.ok,
        lastReadAt: DateTime(2026, 12, 7, 9),
      );
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.text(_en.srcPause));
    await t.pumpAndSettle();
    expect(way.calls, ['choose pause']);
    expect(find.byKey(const ValueKey('health-paused')), findsOneWidget);
    expect(find.byKey(const ValueKey('health-connect-go')), findsNothing);

    await t.tap(find.text(_en.srcReadNow));
    await t.pumpAndSettle();
    expect(way.calls, ['choose pause', 'choose readNow', 'connect']);
  });

  testWidgets('forget says what stays and what goes and where the system '
      'access is taken back; only yes forgets', (t) async {
    final way = _Way()
      ..row = SourceStatus(
        sourceId: 'healthkit',
        state: SourceState.ok,
        lastReadAt: DateTime(2026, 12, 7, 9),
      );
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.text(_en.srcForget));
    await t.pumpAndSettle();
    expect(find.text(_en.healthForgetStays), findsOneWidget);
    expect(find.text(_en.healthForgetGoes), findsOneWidget);
    expect(find.text(_en.healthForgetSystem), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('health-forget-no')));
    await t.pumpAndSettle();
    expect(way.calls, isEmpty);

    await t.tap(find.text(_en.srcForget));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-forget-yes')));
    await t.pumpAndSettle();
    expect(way.calls, ['choose forget']);
    expect(find.byKey(const ValueKey('source-status-healthkit')), findsNothing);
  });

  testWidgets('cancel is reachable while the read runs; its late answer '
      'shows nothing to save; closing the screen cancels too', (t) async {
    final way = _Way()..hold = Completer<void>();
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('health-cancel')));
    await t.pump();
    way.hold!.complete();
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-save')), findsNothing);
    expect(find.byKey(const ValueKey('health-connect-go')), findsOneWidget);
    expect(way.flag!.cancelled, isTrue);

    // Closing the screen while a read runs cancels it.
    final closing = _Way()..hold = Completer<void>();
    await t.pumpWidget(_app(closing));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('health-connect-go')));
    await t.pump();
    expect(closing.flag!.cancelled, isFalse);
    await t.pumpWidget(const SizedBox());
    expect(closing.flag!.cancelled, isTrue);
    closing.hold!.complete();
    await t.pumpAndSettle();
  });

  testWidgets('a cancel says at once that nothing of the read was kept; a '
      'second tap on connect starts no second read', (t) async {
    final way = _Way()..hold = Completer<void>();
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    final go = find.byKey(const ValueKey('health-connect-go'));
    await t.tap(go);
    await t.tap(go, warnIfMissed: false);
    await t.pump();
    expect(way.calls, ['connect']);
    await t.tap(find.byKey(const ValueKey('health-cancel')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-cancelled')), findsOneWidget);
    way.hold!.complete();
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-save')), findsNothing);
  });

  testWidgets('a phone whose store gives none of the types says so; a store '
      'that cannot be read says so and offers a retry', (t) async {
    final none = _Way()..storeGives = const [];
    await t.pumpWidget(_app(none));
    await t.pumpAndSettle();
    expect(find.text(_en.healthReadNoneHere), findsOneWidget);
    final go = t.widget<LifeButton>(
      find.byKey(const ValueKey('health-connect-go')),
    );
    expect(go.onPressed, isNull);

    final broken = _Way()..failLoad = true;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(broken));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-load-failed')), findsOneWidget);
    expect(find.byKey(const ValueKey('health-type-sleep')), findsNothing);
    broken.failLoad = false;
    await t.tap(find.byKey(const ValueKey('health-load-retry')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-load-failed')), findsNothing);
    expect(find.byKey(const ValueKey('health-type-sleep')), findsOneWidget);
  });

  testWidgets('read now with no type to read starts no read; a choice that '
      'cannot be written says so', (t) async {
    final way = _Way()
      ..storeGives = const []
      ..row = SourceStatus(
        sourceId: 'healthkit',
        state: SourceState.ok,
        lastReadAt: DateTime(2026, 12, 7, 9),
        choice: SourceChoice.pause,
      );
    await t.pumpWidget(_app(way));
    await t.pumpAndSettle();
    await t.tap(find.text(_en.srcReadNow));
    await t.pumpAndSettle();
    expect(way.calls, ['choose readNow']);
    expect(find.byKey(const ValueKey('health-failed')), findsNothing);

    final broken = _Way()
      ..failChoose = true
      ..row = SourceStatus(
        sourceId: 'healthkit',
        state: SourceState.ok,
        lastReadAt: DateTime(2026, 12, 7, 9),
      );
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(broken));
    await t.pumpAndSettle();
    await t.tap(find.text(_en.srcPause));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('health-choice-failed')), findsOneWidget);
    // No retry that would start a read instead of the choice.
    expect(find.byKey(const ValueKey('health-retry')), findsNothing);
    expect(broken.calls, ['choose pause']);
  });
}
