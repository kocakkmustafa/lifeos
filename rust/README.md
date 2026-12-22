# lifeos_rust (LIFE-143, R-00 zemin denemesi)

Uygulama koduna bağlı DEĞİLDİR. Amaç: `flutter_rust_bridge` 2.13.0 + Dart build hook (native assets) ile Rust kaynaktan derlenip iOS ve Android'e paketlenebilir mi, boyut ve 16 KB hizası ne, panik köprüde nasıl davranıyor.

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
cd rust && dart test                                 # köprü + hata + panik testleri
```

## Kurallar
- Üretilmiş kod değişmeden commit'lenmez: `generate` sonrası `git diff` boş olmalıdır.
- `panic = "abort"` YOK: panik Dart istisnasına döner (`dart test` bunu doğrular).
- Sır, ağ, dosya erişimi ve yan etki yok; işlevler saf. Denetim: `crate/clippy.toml` ve `crate/tests/gate.rs`.
- Hedefe bağlı kod (`#[cfg(target_os = …)]`) kendi kaynağımızda yok; kapı düşürür.
- Yeni gönderilen bağımlılık `crate/deny-shipped.toml` listesine bilerek eklenir.
- Cihazda (iOS/Android) yükleme ve açılış testi H1'dedir (K-89).
