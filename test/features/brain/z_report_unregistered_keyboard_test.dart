import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/helpers/enter_text_with_focus.dart';
import 'z_report_review_journey_test.dart' as journeys;

/// Matches integration_test's text-input registration mode on the host.
/// This exercises framework event delivery, not a real native keyboard.
class _UnregisteredKeyboardBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get registerTestTextInput => false;
}

void main() {
  _UnregisteredKeyboardBinding();

  testWidgets('refocus delivers an edit after the cached connection closes', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: controller)),
      ),
    );
    final field = find.byType(TextField);
    await tester.enterText(field, 'first synthetic text');
    expect(controller.text, 'first synthetic text');
    final editable = tester.state<EditableTextState>(find.byType(EditableText));

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(editable.widget.focusNode.hasFocus, isFalse);
    expect(identical(tester.binding.focusedEditable, editable), isTrue);

    // Positive reproduction of the native-binding hazard: the cached
    // showKeyboard shortcut does not reconnect the unfocused input client.
    await tester.enterText(field, 'ignored synthetic text');
    await tester.pump();
    expect(controller.text, 'first synthetic text');
    expect(editable.widget.focusNode.hasFocus, isFalse);

    await enterTextWithFocus(tester, field, 'delivered synthetic text');
    expect(controller.text, 'delivered synthetic text');
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  // Keep the product's preview cancellation, storage preservation, confirm,
  // discard and undo assertions intact under this second binding mode.
  journeys.main();
}
