import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Delivers a synthetic keyboard edit through an explicitly focused field.
///
/// An integration binding does not register TestTextInput's keyboard handler.
/// After an unfocus, WidgetTester's cached focusedEditable can still name this
/// field although its input connection has closed. A real tap reconnects it.
/// Verify the delivered text before any assertion about the app's response.
Future<void> enterTextWithFocus(
  WidgetTester tester,
  Finder field,
  String text,
) async {
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();

  final editable = tester.widget<EditableText>(
    find.descendant(
      of: field,
      matching: find.byType(EditableText),
      matchRoot: true,
    ),
  );
  expect(
    editable.focusNode.hasFocus,
    isTrue,
    reason: 'The field must receive focus.',
  );
  expect(
    editable.controller.text,
    text,
    reason: 'Verify keyboard event delivery before checking product state.',
  );
}
