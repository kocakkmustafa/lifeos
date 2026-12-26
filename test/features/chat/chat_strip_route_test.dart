// Device desk 19, point B, on the real chat screen (see the harness): what
// the strip took is not answered again. "set a monthly grocery budget of
// $400" gave the budget strip AND "That sounds like a plan, so nothing was
// saved".
//
// Why the older tests did not see it: the route tests gave the chat a fake
// strip hook that returned only the left-over record text, so a PLAN part the
// strip took was invisible to them; no test ran the real strip in the chat.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

import 'chat_strip_desk_harness.dart';

void main() {
  final en = AppLocalizationsEn();
  final d = ChatDesk();
  setUp(d.setUp);
  tearDown(d.tearDown);

  for (final text in [
    r'set a monthly grocery budget of $400',
    'set a monthly grocery budget of 400 USD',
  ]) {
    testWidgets('"$text": the strip only, no "nothing was saved"', (t) async {
      await d.openChat(t);
      await d.send(t, text);
      expect(ChatDesk.save(), findsOneWidget);
      expect(find.text(en.routePlanNotSaved), findsNothing);
      await d.closeChat(t);
    });
  }

  testWidgets('a question beside what the strip took is still answered once', (
    t,
  ) async {
    await d.openChat(t);
    await d.send(
      t,
      'set a monthly grocery budget of 400 USD. how much did I spend?',
    );
    expect(ChatDesk.save(), findsOneWidget);
    expect(find.text(en.routePlanNotSaved), findsNothing);
    expect(find.text(en.routeQuestionOffline), findsOneWidget);
    await d.closeChat(t);
  });
}
