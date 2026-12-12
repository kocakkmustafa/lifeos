import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:package_info_plus/package_info_plus.dart';

PackageInfo _info(String version, String build) => PackageInfo(
  appName: 'lifeos',
  packageName: 'app.lifeos',
  version: version,
  buildNumber: build,
);

void main() {
  test('başlık sürümü derleme sürümüdür (1.7.0+34)', () async {
    final v = await TransferRuntime.resolveAppVersion(
      loader: () async => _info('1.7.0', '34'),
    );
    expect(v, '1.7.0+34');
    expect(v, isNot(contains('1.6.2')));
  });

  test('yapı numarası boşsa yalnız sürüm yazılır', () async {
    final v = await TransferRuntime.resolveAppVersion(
      loader: () async => _info('1.7.0', ''),
    );
    expect(v, '1.7.0');
  });

  test(
    'sürüm okunamazsa (hata) güvenli değer döner, sabit sürüm yok',
    () async {
      final v = await TransferRuntime.resolveAppVersion(
        loader: () async => throw StateError('okunamadı'),
      );
      expect(v, TransferRuntime.unknownAppVersion);
      expect(v, isNot('1.6.2'));
    },
  );

  test('sürüm boş gelirse güvenli değer döner', () async {
    final v = await TransferRuntime.resolveAppVersion(
      loader: () async => _info('  ', '34'),
    );
    expect(v, TransferRuntime.unknownAppVersion);
  });
}
