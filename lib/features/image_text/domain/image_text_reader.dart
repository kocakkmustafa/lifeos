/// L2-065 — reading the text of a picked photo, on the phone only.
///
/// Rules of the port:
/// - The photo is read where it lies; nothing of it is sent, uploaded or
///   kept by the reader. No cloud reading stands in when the phone cannot
///   read: the answer is then [ImageTextUnavailable].
/// - iPhone reads with the system's own text reading. Android reads with the
///   model that comes with the app, in a process that has no network
///   (`ImageTextService.kt`); it knows Latin letters only ([latinOnly]).
/// - A crop ([ImageTextCrop]) limits the reading to a part of the photo.
library;

/// A part of the photo, in fractions of its width and height, origin top
/// left. The whole photo is `ImageTextCrop.whole`.
class ImageTextCrop {
  const ImageTextCrop(this.left, this.top, this.width, this.height);

  static const ImageTextCrop whole = ImageTextCrop(0, 0, 1, 1);

  /// The part between two points in fractions (the corners of a drag), held
  /// inside the photo. Null when it is too small to read (under 4 %).
  static ImageTextCrop? between(double x1, double y1, double x2, double y2) {
    double c(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);
    final ax = c(x1), bx = c(x2), ay = c(y1), by = c(y2);
    final l = ax < bx ? ax : bx, r = ax < bx ? bx : ax;
    final t = ay < by ? ay : by, b = ay < by ? by : ay;
    if (r - l < 0.04 || b - t < 0.04) return null;
    return ImageTextCrop(l, t, r - l, b - t);
  }

  final double left;
  final double top;
  final double width;
  final double height;

  bool get isWhole => left <= 0 && top <= 0 && width >= 1 && height >= 1;

  Map<String, double> toMap() => {
    'left': left,
    'top': top,
    'width': width,
    'height': height,
  };

  @override
  bool operator ==(Object other) =>
      other is ImageTextCrop &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);
}

sealed class ImageTextResult {
  const ImageTextResult();
}

/// The lines read, top to bottom. May be empty: nothing readable was found.
final class ImageTextRead extends ImageTextResult {
  const ImageTextRead(this.lines);
  final List<String> lines;
}

/// This phone does not read text on the device (a 32-bit Android phone, or a
/// phone without the system's reading). Said as it is; nothing else is tried.
final class ImageTextUnavailable extends ImageTextResult {
  const ImageTextUnavailable();
}

/// The phone tried and could not read this photo.
final class ImageTextFailed extends ImageTextResult {
  const ImageTextFailed();
}

abstract class ImageTextReader {
  /// False when this phone cannot read text on the device: the screen says
  /// so before any photo is asked for.
  bool get available;

  /// True when only Latin letters are read. The screen says so, and in an
  /// app language with other letters it asks for no photo: other letters
  /// would come back as made-up Latin ones.
  bool get latinOnly;

  Future<ImageTextResult> read(
    String imagePath, {
    ImageTextCrop crop = ImageTextCrop.whole,
  });

  /// Nobody waits for the running reading any more: it is ended now, where
  /// the phone can, and nothing of the photo stays with it.
  Future<void> cancel();
}

/// The app languages written in Latin letters. A language that is not named
/// here is taken as not Latin.
const Set<String> kLatinLetterLanguages = {
  'de', 'en', 'es', 'fr', 'id', 'it', 'pl', 'pt', 'tr', //
};

/// The reader when the switch is off or no reading is bound.
class NoImageTextReader implements ImageTextReader {
  const NoImageTextReader();

  @override
  bool get available => false;

  @override
  bool get latinOnly => false;

  @override
  Future<ImageTextResult> read(
    String imagePath, {
    ImageTextCrop crop = ImageTextCrop.whole,
  }) async => const ImageTextUnavailable();

  @override
  Future<void> cancel() async {}
}

/// A figure inside a read line: where it stands, so the screen can mark it
/// for the person to check ("fix") before the text is used.
class ImageTextFigure {
  const ImageTextFigure(this.start, this.end, this.text);
  final int start;
  final int end;
  final String text;
}

final RegExp _figure = RegExp(r'\d+(?:[.,:/]\d+)*');

/// Every figure of [line] (digits with their inner separators: amounts,
/// dates, times). Reading mistakes sit mostly in figures (8 and 3, 1 and 7,
/// a lost comma); the screen marks them and the person corrects them.
List<ImageTextFigure> figuresIn(String line) => [
  for (final m in _figure.allMatches(line))
    ImageTextFigure(m.start, m.end, m.group(0)!),
];

/// The text the person keeps: their corrected lines, empty lines dropped,
/// spaces at the ends trimmed. Empty when nothing is left.
String keptText(Iterable<String> lines) =>
    lines.map((l) => l.trim()).where((l) => l.isNotEmpty).join('\n');
