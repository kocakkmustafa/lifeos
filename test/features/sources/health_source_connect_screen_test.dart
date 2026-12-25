// L2-152 — the connect screen of the phone's health source: the person sees
// what is read, taps connect, sees the first result with its counts, saves
// only with yes, and one undo takes it back; a refused source says so and
// offers no save; an error shows a retry. The way is a stand-in here (its
// real gate and binding are proved in
// test/app/di/health_source_connect_binding_test.dart). All data invented.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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

  @override
  Future<SourceStatus?> status(SourceId id) async => null;

  @override
  Future<HealthConnectRead> connect(SourceId id) async {
    calls.add('connect');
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
}
