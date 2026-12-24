// L2-055 — the stored "ask before every write" switch per owner.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/story/story_confirm_switch_store.dart';

void main() {
  final byScope = <String, Map<String, dynamic>>{};
  var open = true;
  StoryConfirmSwitchStore store() => StoryConfirmSwitchStore(
    read: ({String? scope}) => {...?byScope[scope]},
    write: (data, {String? scope}) async =>
        (byScope[scope!] ??= {}).addAll(data),
    isOpen: () => open,
  );

  setUp(() {
    byScope.clear();
    open = true;
  });

  test('default is ask', () async {
    expect(await store().askFirst('guest'), isTrue);
  });

  test('set false reads false, set true reads true again', () async {
    final s = store();
    await s.setAskFirst('acct:u1', false);
    expect(await s.askFirst('acct:u1'), isFalse);
    await s.setAskFirst('acct:u1', true);
    expect(await s.askFirst('acct:u1'), isTrue);
  });

  test('another owner is unaffected', () async {
    final s = store();
    await s.setAskFirst('acct:u1', false);
    expect(await s.askFirst('acct:u2'), isTrue);
    expect(await s.askFirst('guest'), isTrue);
  });

  test('closed box and a bad owner key mean ask', () async {
    final s = store();
    await s.setAskFirst('guest', false);
    open = false;
    expect(await s.askFirst('guest'), isTrue);
    open = true;
    expect(await s.askFirst('nonsense'), isTrue);
  });
}
