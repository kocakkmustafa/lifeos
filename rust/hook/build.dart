import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

/// Android 16 KB sayfa hizası (Play: 2027-02-01'den itibaren zorunlu).
///
/// `native_toolchain_rust` 1.0.6 bu bağlayıcı bayrağını kendisi vermez (1.1.0+ verir,
/// ama 1.1.x `code_assets ^2.2.0` ister; uygulamanın kilidi 1.2.1'dedir). Bu yüzden
/// Android hedeflerinde bayrak burada verilir. Play 32 bit için 16 KB şartı koşmaz, ama
/// deponun kendi denetleyicisi (`tool/android_16kb_elf_check.py`) her yüklenebilir `.so`yu
/// 16 KB ister; bu yüzden armv7 de kapsanır (ölçüm: LIFE-143, armv7 bayraksız 4096 çıktı).
const _pageSizeFlag = '-C link-arg=-Wl,-z,max-page-size=16384';

Map<String, String> _androidPageSizeEnv(CodeConfig config) {
  if (config.targetOS != OS.android) return const {};
  return switch (config.targetArchitecture) {
    Architecture.arm => const {
      'CARGO_TARGET_ARMV7_LINUX_ANDROIDEABI_RUSTFLAGS': _pageSizeFlag,
    },
    Architecture.arm64 => const {
      'CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS': _pageSizeFlag,
    },
    Architecture.x64 => const {
      'CARGO_TARGET_X86_64_LINUX_ANDROID_RUSTFLAGS': _pageSizeFlag,
    },
    _ => const {},
  };
}

/// Kitaplık yalnız telefona giden pakete derlenir. Ana makine derlemesini kök paket ister
/// (`hooks: user_defines: lifeos_rust: host_library: true`; `rust/pubspec.yaml` ister, uygulama
/// istemez): böylece uygulamanın `flutter test` ve macOS koşuları Rust araç zinciri gerektirmez.
bool _wanted(BuildInput input) =>
    input.config.buildCodeAssets &&
    (const [OS.android, OS.iOS].contains(input.config.code.targetOS) ||
        input.userDefines['host_library'] == true);

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!_wanted(input)) return;
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: 'crate',
      extraCargoBuildArgs: const ['--locked'],
      extraCargoEnvironmentVariables: _androidPageSizeEnv(input.config.code),
    ).run(input: input, output: output);
    // Paket yalnız kaynak dosyaları bildirir; bunlar değişince de yeniden derlensin.
    output.dependencies.addAll([
      for (final file in const [
        'Cargo.toml',
        'Cargo.lock',
        'rust-toolchain.toml',
      ])
        input.packageRoot.resolve('crate/$file'),
    ]);
  });
}
