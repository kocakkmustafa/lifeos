import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

/// Android 16 KB sayfa hizası (Play: 2027-02-01'den itibaren zorunlu).
///
/// `native_toolchain_rust` 1.0.6 bu bağlayıcı bayrağını kendisi vermez (1.1.0+ verir,
/// ama 1.1.x `code_assets ^2.2.0` ister; uygulamanın kilidi 1.2.1'dedir). Bu yüzden
/// 64 bit Android hedeflerinde bayrak burada verilir. 32 bit (armv7) 16 KB cihazlarda
/// çalışmaz zorunluluğu yoktur; dokunulmaz.
const _pageSizeFlag = '-C link-arg=-Wl,-z,max-page-size=16384';

Map<String, String> _androidPageSizeEnv(CodeConfig config) {
  if (config.targetOS != OS.android) return const {};
  return switch (config.targetArchitecture) {
    Architecture.arm64 => const {
      'CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS': _pageSizeFlag,
    },
    Architecture.x64 => const {
      'CARGO_TARGET_X86_64_LINUX_ANDROID_RUSTFLAGS': _pageSizeFlag,
    },
    _ => const {},
  };
}

void main(List<String> args) async {
  await build(args, (input, output) async {
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: 'crate',
      extraCargoEnvironmentVariables: _androidPageSizeEnv(input.config.code),
    ).run(input: input, output: output);
  });
}
