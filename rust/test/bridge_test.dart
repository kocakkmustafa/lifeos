import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;
import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

void main() {
  // `dart test` Flutter paketlemesi olmadan koşar; kanca çıktısı .dart_tool/lib altına konur.
  // Uygulama içinde (Flutter) yükleme çerçeve (framework) üzerinden yapılır; cihaz testi H1'de.
  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.dylib',
      ),
    ),
  );
  tearDownAll(RustLib.dispose);

  test('normalizeKind çalışır', () {
    expect(normalizeKind(input: '  Water Intake '), 'water_intake');
    expect(normalizeKind(input: 'Uyku Süresi'), 'uyku_süresi');
  });

  test('Result::Err Dart istisnasına döner', () {
    expect(() => normalizeKind(input: '   '), throwsA(anything));
    expect(() => normalizeKind(input: 'a/b'), throwsA(anything));
  });

  test('Rust paniği uygulamayı düşürmez, istisna olur', () {
    expect(panicProbe, throwsA(anything));
    // Panikten sonra köprü hâlâ çalışır.
    expect(normalizeKind(input: 'Still Works'), 'still_works');
  });

  test('coreInfo derlemeyi tanımlar', () {
    expect(coreInfo(), startsWith('lifeos_rust '));
  });
}
