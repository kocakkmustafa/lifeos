import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';

void main() {
  group('Yakalama stub\'ları — güvenli no-op (plugin/izin yokken)', () {
    test('AudioCaptureServiceStub', () async {
      const s = AudioCaptureServiceStub();
      expect(await s.isAvailable(), isFalse);
      await s.start();
      expect(await s.stop(), isNull);
      expect(await s.isRecording(), isFalse);
    });
    test('PhotoCaptureServiceStub', () async {
      const s = PhotoCaptureServiceStub();
      expect(await s.takePhoto(), isNull);
      expect(await s.pickFromGallery(), isNull);
    });
    test('LocationServiceStub', () async {
      const s = LocationServiceStub();
      expect(await s.current(), isNull);
      expect(await s.places(), isEmpty);
      expect(await s.visitsSince(DateTime(2026, 5, 1)), isEmpty);
      await s.markPlace(
        const PlaceMarker(id: 'gym', name: 'Salon', center: GeoPoint(41, 29)),
      );
    });
  });

  group('Modeller', () {
    test('PlaceVisit.duration (exit yoksa null, varsa fark)', () {
      final open = PlaceVisit(placeId: 'p', enter: DateTime(2026, 5, 31, 9));
      expect(open.duration, isNull);
      final closed = PlaceVisit(
        placeId: 'p',
        enter: DateTime(2026, 5, 31, 9),
        exit: DateTime(2026, 5, 31, 10, 10),
      );
      expect(closed.duration, const Duration(hours: 1, minutes: 10));
    });
    test('PlaceMarker varsayılan yarıçap', () {
      const m = PlaceMarker(id: 'w', name: 'İş', center: GeoPoint(41, 29));
      expect(m.radiusMeters, 120);
    });
  });
}
