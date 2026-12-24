// L2-151 — the status rows above the strip: state, last read, counts, the
// person's choice; counts only, never a value; large text does not overflow;
// every state has words in all fourteen languages.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/sources/source_status_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _app(
  Widget child, {
  Locale locale = const Locale('en'),
  double scale = 1,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(320, 640),
      textScaler: TextScaler.linear(scale),
    ),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

final _read = SourceStatus(
  sourceId: 'healthkit',
  state: SourceState.partial,
  lastReadAt: DateTime(2026, 12, 20, 9, 5),
  access: const {'steps': TypeAccess.granted, 'sleep': TypeAccess.refused},
  newCount: 2,
  knownCount: 5,
  undoneCount: 1,
  conflictCount: 3,
  rejectCount: 4,
  kept: const {
    '0123456789abcdef0123456789abcdef': 'fedcba9876543210fedcba9876543210',
  },
);

void main() {
  testWidgets('a read row shows state, time, counts and undone; a name '
      'from the caller; no kept hash on screen', (t) async {
    await t.pumpWidget(
      _app(
        SourceStatusView(
          rows: [_read],
          nameOf: (id) => id == 'healthkit' ? 'Apple Health' : id,
        ),
      ),
    );
    expect(find.text('Apple Health'), findsOneWidget);
    expect(
      find.text('Read in part: some types are not allowed'),
      findsOneWidget,
    );
    expect(find.textContaining('Last read: '), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'\b20\b.*2026|2026.*\b20\b')),
      findsOneWidget,
    );
    expect(
      find.text('New 2 · Saved before 5 · To check 3 · Not read 4'),
      findsOneWidget,
    );
    expect(find.text('Undone by you: 1'), findsOneWidget);
    expect(find.textContaining('0123456789'), findsNothing);
    expect(find.byType(TextButton), findsNothing, reason: 'no callback');
  });

  testWidgets('never read: no counts; choices call back; paused hides pause', (
    t,
  ) async {
    final got = <(SourceId, SourceChoice)>[];
    const fresh = SourceStatus(
      sourceId: 'file:daylio',
      state: SourceState.notConnected,
    );
    await t.pumpWidget(
      _app(
        SourceStatusView(
          rows: const [fresh],
          onChoice: (id, c) => got.add((id, c)),
        ),
      ),
    );
    expect(find.text('file:daylio'), findsOneWidget);
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('Not read yet'), findsOneWidget);
    expect(find.textContaining('New '), findsNothing);
    await t.tap(find.text('Read now'));
    await t.tap(find.text('Pause'));
    await t.tap(find.text('Forget'));
    expect(got, [
      ('file:daylio', SourceChoice.readNow),
      ('file:daylio', SourceChoice.pause),
      ('file:daylio', SourceChoice.forget),
    ]);

    await t.pumpWidget(
      _app(
        SourceStatusView(
          rows: const [
            SourceStatus(
              sourceId: 'healthkit',
              state: SourceState.ok,
              choice: SourceChoice.pause,
            ),
          ],
          onChoice: (id, c) {},
        ),
      ),
    );
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Read now'), findsOneWidget);
  });

  testWidgets('after a failed or cancelled read: the old time, no counts', (
    t,
  ) async {
    for (final st in [SourceState.error, SourceState.cancelled]) {
      await t.pumpWidget(
        _app(
          SourceStatusView(
            rows: [
              SourceStatus(
                sourceId: 'healthkit',
                state: st,
                lastReadAt: DateTime(2026, 12, 20, 9, 5),
              ),
            ],
          ),
        ),
      );
      expect(find.textContaining('Last read: '), findsOneWidget);
      expect(find.textContaining('New '), findsNothing, reason: '$st');
    }
  });

  testWidgets('an empty list draws nothing', (t) async {
    await t.pumpWidget(_app(const SourceStatusView(rows: [])));
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('twice the text size on a small screen: no overflow, in '
      'Turkish and German', (t) async {
    for (final l in const [Locale('tr'), Locale('de')]) {
      await t.pumpWidget(
        _app(
          SourceStatusView(rows: [_read], onChoice: (id, c) {}),
          locale: l,
          scale: 2,
        ),
      );
      expect(t.takeException(), isNull, reason: '$l');
    }
  });

  test('every state has its own words in each language', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      final words = {
        for (final st in SourceState.values)
          sourceStateText(l, SourceStatus(sourceId: 'x', state: st)),
        sourceStateText(
          l,
          const SourceStatus(
            sourceId: 'x',
            state: SourceState.ok,
            choice: SourceChoice.pause,
          ),
        ),
      };
      expect(
        words,
        hasLength(SourceState.values.length + 1),
        reason: '$locale',
      );
      expect(
        l.srcCounts(1, 2, 3, 4),
        allOf(contains('1'), contains('4')),
        reason: '$locale',
      );
    }
  });

  testWidgets('L2-155: a statement that was not read says why, in words the '
      'person can act on; every reason has words in all languages', (t) async {
    SourceStatus failed(String code) => SourceStatus(
      sourceId: kBankCsvSourceId,
      state: SourceState.error,
      errorCode: code,
    );
    await t.pumpWidget(
      _app(SourceStatusView(rows: [failed(BankReadError.signRuleNeeded)])),
    );
    expect(
      find.text(
        'Choose how this statement shows money out: with a minus or with a '
        'plus.',
      ),
      findsOneWidget,
    );
    await t.pumpWidget(
      _app(
        SourceStatusView(rows: [failed(BankFileError.encrypted)]),
        locale: const Locale('tr'),
        scale: 2,
      ),
    );
    expect(
      find.text('Bu dosya parolayla korunuyor. Hiçbir şey okunmadı.'),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      sourceErrorText(en, failed(BankReadError.accountNeeded)),
      en.srcErrAccount,
    );
    expect(
      sourceErrorText(en, failed(BankReadError.dateOrderNeeded)),
      en.srcErrDateOrder,
    );

    const codes = [
      BankReadError.signRuleNeeded,
      BankReadError.currencyNeeded,
      BankReadError.accountNeeded,
      BankReadError.dateOrderNeeded,
      BankReadError.wrongFormat,
      BankReadError.empty,
      BankFileError.encrypted,
      BankFileError.noTextInPdf,
      BankFileError.tooLarge,
      BankFileError.notText,
      BankFileError.notPdf,
      BankFileError.unreadable,
    ];
    for (final loc in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(loc);
      for (final c in codes) {
        final w = sourceErrorText(l, failed(c));
        expect(w, isNotNull, reason: '$loc $c');
        expect(w!.trim(), isNotEmpty);
      }
      expect(
        sourceErrorText(l, failed('read_failed')),
        isNull,
        reason: 'an unknown code keeps the words of the state',
      );
      expect(
        sourceErrorText(
          l,
          const SourceStatus(sourceId: 'x', state: SourceState.ok),
        ),
        isNull,
      );
    }
  });
}
