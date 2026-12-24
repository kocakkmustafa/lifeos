// L2-065 — the crop, the figures marked for fixing, the kept text, and the
// photo rules of one reading (nothing kept; an account switch drops it).

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';

class _Photos implements PhotoCaptureService {
  _Photos(this.next);
  String? next;
  int asked = 0;
  Future<void> Function()? during;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> pickFromGallery() async {
    asked++;
    await during?.call();
    return next;
  }

  @override
  Future<String?> takePhoto() => pickFromGallery();
}

class _Reader implements ImageTextReader {
  _Reader({this.available = true});
  @override
  final bool available;
  final calls = <(String, ImageTextCrop)>[];
  ImageTextResult answer = const ImageTextRead(['a 12,50']);
  Object? error;
  Future<void> Function()? during;
  @override
  Future<ImageTextResult> read(
    String imagePath, {
    ImageTextCrop crop = ImageTextCrop.whole,
  }) async {
    calls.add((imagePath, crop));
    await during?.call();
    if (error != null) throw error!;
    return answer;
  }
}

void main() {
  group('ImageTextCrop.between', () {
    test('orders the corners and holds them inside the photo', () {
      final c = ImageTextCrop.between(0.8, 0.9, -0.2, 0.3)!;
      expect(c, const ImageTextCrop(0, 0.3, 0.8, 0.6000000000000001));
      expect(c.isWhole, isFalse);
    });
    test('a part under 4 % of a side is no crop', () {
      expect(ImageTextCrop.between(0.5, 0.5, 0.52, 0.9), isNull);
      expect(ImageTextCrop.between(0.1, 0.1, 0.9, 0.12), isNull);
      expect(ImageTextCrop.between(double.nan, 0, 1, 1), isNotNull);
    });
    test('the whole photo is whole', () {
      expect(ImageTextCrop.whole.isWhole, isTrue);
      expect(ImageTextCrop.between(0, 0, 1, 1)!.isWhole, isTrue);
    });
  });

  test('figures: amounts, dates and times are marked where they stand', () {
    final f = figuresIn('Total 1.245,90 TL on 24/12/2026 at 18:05');
    expect(f.map((x) => x.text), ['1.245,90', '24/12/2026', '18:05']);
    expect(f.first.start, 6);
    expect(figuresIn('no figures here'), isEmpty);
  });

  test('kept text: corrected lines, empty ones dropped', () {
    expect(
      keptText([' Milk 12,50 ', '', '   ', 'Bread 8']),
      'Milk 12,50\nBread 8',
    );
    expect(keptText(['', ' ']), isEmpty);
  });

  group('ImageTextSession', () {
    late List<String> released;
    late String owner;
    late bool wiping;
    ImageTextSession make(_Photos photos, _Reader reader) => ImageTextSession(
      photos: photos,
      reader: reader,
      owner: () => owner,
      release: (p) async => released.add(p),
      wiping: () => wiping,
    );

    setUp(() {
      released = [];
      owner = 'u:a';
      wiping = false;
    });

    test('a phone that cannot read asks for no photo', () async {
      final photos = _Photos('/t/image_picker_1.jpg');
      final s = make(photos, _Reader(available: false));
      expect(await s.pick(gallery: true), ImageTextPick.unavailable);
      expect(photos.asked, 0);
      expect(s.photoPath, isNull);
    });

    test('pick, read whole and a part, then let go: nothing kept', () async {
      final reader = _Reader();
      final s = make(_Photos('/t/image_picker_1.jpg'), reader);
      expect(await s.pick(gallery: true), ImageTextPick.picked);
      final r = await s.read();
      expect((r! as ImageTextRead).lines, ['a 12,50']);
      const part = ImageTextCrop(0.1, 0.2, 0.5, 0.3);
      await s.read(crop: part);
      expect(reader.calls.map((c) => c.$2), [ImageTextCrop.whole, part]);
      expect(released, isEmpty, reason: 'held while the screen reads');
      await s.release();
      expect(released, ['/t/image_picker_1.jpg']);
      expect(s.photoPath, isNull);
      expect(await s.read(), isNull);
    });

    test('a second pick lets the first photo go', () async {
      final photos = _Photos('/t/one.jpg');
      final s = make(photos, _Reader());
      await s.pick(gallery: true);
      photos.next = '/t/two.jpg';
      await s.pick(gallery: false);
      expect(released, ['/t/one.jpg']);
      expect(s.photoPath, '/t/two.jpg');
    });

    test(
      'an account switch while the picker is open drops the photo',
      () async {
        final photos = _Photos('/t/p.jpg')..during = () async => owner = 'u:b';
        final s = make(photos, _Reader());
        expect(await s.pick(gallery: true), ImageTextPick.dropped);
        expect(released, ['/t/p.jpg']);
        expect(s.photoPath, isNull);
      },
    );

    test('a wipe while the picker is open drops the photo', () async {
      final photos = _Photos('/t/p.jpg')..during = () async => wiping = true;
      final s = make(photos, _Reader());
      expect(await s.pick(gallery: true), ImageTextPick.dropped);
      expect(released, ['/t/p.jpg']);
    });

    test('an account switch while reading drops answer and photo', () async {
      final reader = _Reader()..during = () async => owner = 'u:b';
      final s = make(_Photos('/t/p.jpg'), reader);
      await s.pick(gallery: true);
      expect(await s.read(), isNull);
      expect(released, ['/t/p.jpg']);
    });

    test('released while reading: the late answer is dropped', () async {
      late ImageTextSession s;
      final reader = _Reader();
      s = make(_Photos('/t/p.jpg'), reader);
      reader.during = () => s.release();
      await s.pick(gallery: true);
      expect(await s.read(), isNull);
    });

    test('a reader that throws is a failed reading, the photo stays', () async {
      final reader = _Reader()..error = StateError('x');
      final s = make(_Photos('/t/p.jpg'), reader);
      await s.pick(gallery: true);
      expect(await s.read(), isA<ImageTextFailed>());
      expect(released, isEmpty);
    });

    test('cancel keeps nothing new', () async {
      final s = make(_Photos(null), _Reader());
      expect(await s.pick(gallery: true), ImageTextPick.cancelled);
      expect(released, isEmpty);
    });
  });
}
