import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Texts under [root] that a person cannot read in full: ended with an
/// ellipsis, taller than the box they got, a word wider than its box, or past
/// the side of the screen. Only texts that are built are seen: a caller with a
/// lazy list asks again after it scrolled.
///
/// [words] off leaves out the word-width question: the font of `flutter test`
/// is far wider than a phone's.
List<String> cutTexts(WidgetTester tester, Finder root, {bool words = true}) {
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  final cut = <String>[];
  void visit(RenderObject object) {
    if (object is RenderParagraph && object.hasSize) {
      final size = object.size;
      final left = object.localToGlobal(Offset.zero).dx;
      final why = <String>[
        if (object.didExceedMaxLines) 'ends early',
        if (object.getMaxIntrinsicHeight(size.width) > size.height + 0.5)
          'taller than its box',
        if (words &&
            object.getMinIntrinsicWidth(double.infinity) > size.width + 0.5)
          'a word wider than its box',
        if (left < -0.5 || left + size.width > width + 0.5)
          'past the side of the screen',
      ];
      if (why.isNotEmpty) {
        cut.add('"${object.text.toPlainText()}": ${why.join(', ')}');
      }
    }
    object.visitChildren(visit);
  }

  for (final element in root.evaluate()) {
    visit(element.renderObject!);
  }
  return cut;
}
