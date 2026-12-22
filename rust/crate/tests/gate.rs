//! Kapı testleri (LIFE-203/210): sürüm kilidi ve gönderilen kitaplıktaki yasak semboller.
//! `cargo test` içinde koşar; böylece `rust/gates.sh` ek adım istemez.
// Test kodunda unwrap/panic bilinçli; dosya okuma ve süreç yasağı (clippy.toml) çekirdek içindir, bu dosya için değil.
#![allow(
    clippy::unwrap_used,
    clippy::panic,
    clippy::indexing_slicing,
    clippy::disallowed_methods,
    clippy::disallowed_types
)]

use std::path::{Path, PathBuf};
use std::process::Command;

/// Koşan crate'in kökü. `env!` değil: başka worktree'den kopyalanan sıcak `target` eski yolu taşır
/// ve test yanlış ağacı denetler.
fn crate_dir() -> PathBuf {
    std::env::var_os("CARGO_MANIFEST_DIR").unwrap().into()
}

/// `rust/crate` altındaki (ya da ona göreli) dosya; yoksa test düşer.
fn read(rel: &str) -> String {
    let path = crate_dir().join(rel);
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// `before` ile `after` arasındaki ilk metin.
fn between<'a>(text: &'a str, before: &str, after: &str) -> &'a str {
    text.split_once(before)
        .and_then(|(_, rest)| rest.split_once(after))
        .map(|(value, _)| value)
        .unwrap_or_else(|| panic!("bulunamadı: {before:?}"))
}

/// pubspec.lock'taki paketin sürümü.
fn pub_lock_version<'a>(lock: &'a str, package: &str) -> &'a str {
    let (_, entry) = lock
        .split_once(&format!("\n  {package}:\n"))
        .unwrap_or_else(|| panic!("pubspec.lock: {package} yok"));
    between(entry, "\n    version: \"", "\"")
}

#[test]
fn bridge_version_is_identical_in_rust_and_dart() {
    let manifest = read("Cargo.toml");
    let pinned = between(&manifest, "\nflutter_rust_bridge = \"=", "\"");
    let cargo_lock = read("Cargo.lock");
    let pubspec = read("../pubspec.yaml");
    let pub_lock = read("../pubspec.lock");
    let rust_glue = read("src/frb_generated.rs");
    let dart_glue = read("../lib/src/rust/frb_generated.dart");

    let found = [
        (
            "Cargo.lock",
            between(
                &cargo_lock,
                "name = \"flutter_rust_bridge\"\nversion = \"",
                "\"",
            ),
        ),
        (
            "pubspec.yaml",
            between(&pubspec, "\n  flutter_rust_bridge: ", "\n"),
        ),
        (
            "pubspec.yaml (hooks)",
            between(&pubspec, "\n  flutter_rust_bridge_hooks: ", "\n"),
        ),
        (
            "pubspec.lock",
            pub_lock_version(&pub_lock, "flutter_rust_bridge"),
        ),
        (
            "pubspec.lock (hooks)",
            pub_lock_version(&pub_lock, "flutter_rust_bridge_hooks"),
        ),
        (
            "frb_generated.rs",
            between(&rust_glue, "CODEGEN_VERSION: &str = \"", "\""),
        ),
        (
            "frb_generated.dart",
            between(&dart_glue, "get codegenVersion => '", "'"),
        ),
    ];
    for (file, version) in found {
        assert_eq!(version, pinned, "{file} ile Cargo.toml köprü sürümü farklı");
    }
    assert_eq!(
        between(&rust_glue, "CODEGEN_CONTENT_HASH: i32 = ", ";"),
        between(&dart_glue, "get rustContentHash => ", ";"),
        "köprünün iki yarısı farklı üretimden"
    );

    // Uygulama köprüye henüz bağlı değil; bağlandığında (LIFE-204) onun kilidi de aynı sürümde olmalı.
    let app_lock = read("../../pubspec.lock");
    if app_lock.contains("\n  flutter_rust_bridge:\n") {
        assert_eq!(pub_lock_version(&app_lock, "flutter_rust_bridge"), pinned);
    }
}

#[test]
fn running_toolchain_is_the_pinned_one() {
    let file = read("rust-toolchain.toml");
    let channel = between(&file, "\nchannel = \"", "\"");
    assert_eq!(
        channel
            .split('.')
            .filter(|p| p.parse::<u32>().is_ok())
            .count(),
        3,
        "kesin sürüm (x.y.z) değil: {channel}"
    );
    // rustup dışı bir cargo ya da RUSTUP_TOOLCHAIN, sabit sürüm dosyasını sessizce yok sayar.
    let cargo = std::env::var("CARGO").unwrap();
    let out = Command::new(cargo).arg("--version").output().unwrap();
    let version = String::from_utf8(out.stdout).unwrap();
    assert_eq!(
        version.split(' ').nth(1),
        Some(channel),
        "koşan araç zinciri rust-toolchain.toml ile aynı değil"
    );
}

#[test]
fn dependency_list_covers_every_shipped_target() {
    let list = |text: &str| {
        between(text, "\ntargets = [", "]")
            .split('"')
            .skip(1)
            .step_by(2)
            .map(str::to_owned)
            .collect::<std::collections::BTreeSet<_>>()
    };
    assert_eq!(
        list(&read("deny-shipped.toml")),
        list(&read("rust-toolchain.toml"))
    );
}

/// Çekirdek ağ açmaz, süreç başlatmaz, dosya değiştirmez (rust/README.md "Kurallar").
/// `open`/`read`/`mmap` burada YOK: std'nin panik izi (backtrace) onları içe aktarır; kendi kodumuzdaki
/// dosya açmayı clippy.toml yakalar.
const FORBIDDEN: &[&str] = &[
    // ağ
    "socket",
    "socketpair",
    "connect",
    "connectx",
    "bind",
    "listen",
    "accept",
    "accept4",
    "send",
    "sendto",
    "sendmsg",
    "recv",
    "recvfrom",
    "recvmsg",
    "getaddrinfo",
    "gethostbyname",
    // süreç
    "fork",
    "vfork",
    "execv",
    "execve",
    "execvp",
    "posix_spawn",
    "posix_spawnp",
    "system",
    "popen",
    // dosya değiştirme
    "creat",
    "fopen",
    "ftruncate",
    "ftruncate64",
    "mkdir",
    "rename",
    "renameat",
    "rmdir",
    "unlink",
    "unlinkat",
];

/// `nm -u` satırından yalın ad: `U connect@GLIBC_2.17` (ELF) ve `_connect$NOCANCEL` (Mach-O) → `connect`.
fn symbol_name(line: &str, elf: bool) -> &str {
    let raw = line.split_whitespace().last().unwrap_or("");
    let raw = if elf {
        raw
    } else {
        raw.strip_prefix('_').unwrap_or(raw)
    };
    raw.split(['@', '$']).next().unwrap_or(raw)
}

fn undefined_symbols(library: &Path) -> Vec<String> {
    let elf = library.extension().is_some_and(|e| e == "so");
    let out = Command::new("nm")
        .args(if elf { &["-D", "-u"][..] } else { &["-u"][..] })
        .arg(library)
        .output()
        .unwrap_or_else(|e| panic!("nm koşmadı: {e}"));
    assert!(
        out.status.success(),
        "nm {}: {}",
        library.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    String::from_utf8(out.stdout)
        .unwrap()
        .lines()
        .map(|line| symbol_name(line, elf).to_owned())
        .collect()
}

/// Gönderilen profille (release) ana makine kitaplığı. `cargo test` cdylib derlemez; burada derlenir.
fn build_host_library() -> PathBuf {
    let out = Command::new(std::env::var("CARGO").unwrap())
        .args(["build", "--locked", "--release", "--lib"])
        .arg("--message-format=json")
        .current_dir(crate_dir())
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "kitaplık derlenmedi: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    // Yolu cargo söyler; hedef dizin düzeni sürüme göre değişir.
    String::from_utf8(out.stdout)
        .unwrap()
        .lines()
        .filter_map(|line| serde_json::from_str::<serde_json::Value>(line).ok())
        .filter(|message| message["target"]["name"] == "lifeos_rust")
        .filter_map(|message| message["filenames"].as_array().cloned())
        .flatten()
        .filter_map(|file| file.as_str().map(PathBuf::from))
        .find(|file| {
            file.to_string_lossy()
                .ends_with(std::env::consts::DLL_SUFFIX)
        })
        .unwrap_or_else(|| panic!("cargo kitaplık yolunu bildirmedi"))
}

/// Ana makine kitaplığı her koşuda denetlenir. iOS/Android ikilileri için yolları ver:
/// `LIFEOS_RUST_LIBS=a.so:b.dylib cargo test --locked --test gate`.
#[test]
fn library_imports_no_forbidden_symbol() {
    let host = build_host_library();
    let extra = std::env::var_os("LIFEOS_RUST_LIBS").unwrap_or_default();
    let libraries: Vec<PathBuf> = std::iter::once(host)
        .chain(std::env::split_paths(&extra).filter(|p| !p.as_os_str().is_empty()))
        .collect();
    for library in libraries {
        let symbols = undefined_symbols(&library);
        // Boş ya da ayrıştırılamayan çıktı "temiz" sayılmasın: her ikili bellek ayırır.
        assert!(
            symbols.iter().any(|s| s == "malloc"),
            "{}: nm çıktısı okunamadı",
            library.display()
        );
        let hits: Vec<_> = symbols
            .iter()
            .filter(|s| FORBIDDEN.contains(&s.as_str()))
            .collect();
        assert!(
            hits.is_empty(),
            "{}: yasak sembol {hits:?}",
            library.display()
        );
    }
}

#[test]
fn symbol_names_are_read_from_both_formats() {
    assert_eq!(
        symbol_name("         U connect@GLIBC_2.17", true),
        "connect"
    );
    assert_eq!(symbol_name("                 U socket", true), "socket");
    assert_eq!(symbol_name("_connect$NOCANCEL", false), "connect");
    assert_eq!(symbol_name("_posix_spawnp", false), "posix_spawnp");
    // Karşı örnek: benzer ad yasak ada kısaltılmaz.
    assert!(!FORBIDDEN.contains(&symbol_name("_CFSocketCreate", false)));
}
