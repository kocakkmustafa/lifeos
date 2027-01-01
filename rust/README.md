# lifeos_rust (LIFE-143, LIFE-204)

Uygulamanın Rust çekirdeği ve `flutter_rust_bridge` 2.13.0 köprüsü. Uygulama onu yalnız `lib/core/rust/rust_core.dart` üzerinden başlatır: kitaplık yoksa, bozuksa, sürümü farklıysa, hata verirse ya da süresinde yüklenmezse açılış sürer ve mevcut Dart kodu hesaplar.

Kitaplık yalnız iOS ve Android paketine derlenir. Uygulamanın `flutter test`, macOS ve Linux koşularında kitaplık yoktur; bu paketin kendi `dart test` koşusu ana makine kitaplığını derler (`pubspec.yaml`, `host_library`).

Uygulamada Rust ile hesaplanan: bağlantı taramasının istatistik kısmı (`api/insights.rs`, `lib/core/rust/rust_insights.dart`; arka plan isolate'inde, L2-224). Öteki köprü işlevlerini uygulama çağırmaz: Dart eşleri aynı örneklerde aynı sonucu verir ve tek kayıt için köprüden geçmekten hızlıdır.

## Yerleşim
- `crate/`: Rust kütüphanesi (`cdylib` + `staticlib`), `rust-toolchain.toml` ile 1.100.1'e sabit.
- `hook/build.dart`: Rust'ı derleyen kanca (`FlutterRustBridgeNativeAssetsBuilder`, `cratePath: 'crate'`).
- `lib/src/rust/`: ÜRETİLMİŞ Dart köprüsü. Elle değiştirilmez.
- `crate/src/frb_generated.rs`: ÜRETİLMİŞ. Elle değiştirilmez.

## Komutlar (yalnız ana makinede, cihaz gerekmez)
```
export PATH="$HOME/.cargo/bin:$PATH"
cd rust/crate && cargo fmt --check && cargo clippy --locked --all-targets -- -D warnings && cargo test --locked && cargo deny --locked check && cargo deny --config deny-shipped.toml --locked check bans
bash rust/gates.sh                                   # üstteki satırın tamamı; sembolleri denetlenen hedefleri yazar
cd rust && flutter_rust_bridge_codegen generate      # köprüyü yeniden üretir (sürüm 2.13.0 olmalı)
cd rust && dart test                                 # köprü + hata testleri
```

## Kurallar
- Üretilmiş kod değişmeden commit'lenmez: `generate` sonrası `git diff` boş olmalıdır.
- `panic = "abort"` YOK: panik Dart istisnasına döner (`crate/tests/gate.rs` ayarı denetler).
- Bir işlevin sonucu, imzası ya da taşıdığı tür değişirse `Cargo.toml` sürümü ile `kRustCoreVersion` birlikte artar. Köprünün içerik özeti yalnız işlev adlarını kapsar (codegen 2.13.0); eklenen, silinen ya da adı değişen işlevi yakalar.
- Sır, ağ, dosya erişimi ve yan etki yok; işlevler saf. Denetim: `crate/clippy.toml` ve `crate/tests/gate.rs`.
- Hedefe bağlı kod (`#[cfg(target_os = …)]`) kendi kaynağımızda yok; kapı düşürür.
- Yeni gönderilen bağımlılık `crate/deny-shipped.toml` listesine bilerek eklenir.
- Cihazda (iOS/Android) yükleme ve açılış testi H1'dedir (K-89).
