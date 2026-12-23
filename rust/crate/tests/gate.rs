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

use std::collections::BTreeSet;
use std::io::Write as _;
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

    // Uygulamanın kendi kilidi (LIFE-204).
    let app_lock = read("../../pubspec.lock");
    assert_eq!(pub_lock_version(&app_lock, "flutter_rust_bridge"), pinned);
}

/// Uygulama, sürümü farklı kitaplığı reddeder; iki sayı ayrışırsa Rust sessizce hiç kullanılmaz.
#[test]
fn app_expects_this_crate_version() {
    let app = read("../../lib/core/rust/rust_core.dart");
    assert_eq!(
        between(&app, "const String kRustCoreVersion = '", "'"),
        between(&read("Cargo.toml"), "\nversion = \"", "\""),
    );
}

/// `abort` olursa Rust paniği Dart istisnasına dönmez, uygulamayı kapatır.
#[test]
fn panic_unwinds_into_the_bridge() {
    let manifest = read("Cargo.toml");
    let (_, release) = manifest.split_once("\n[profile.release]\n").unwrap();
    assert!(release.lines().any(|line| line == "panic = \"unwind\""));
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

/// Dosyadaki `targets = [...]` listesi.
fn targets(rel: &str) -> BTreeSet<String> {
    between(&read(rel), "\ntargets = [", "]")
        .split('"')
        .skip(1)
        .step_by(2)
        .map(str::to_owned)
        .collect()
}

#[test]
fn dependency_list_covers_every_shipped_target() {
    assert_eq!(targets("deny-shipped.toml"), targets("rust-toolchain.toml"));
}

/// `src` altındaki elle yazılmış dosyalar: (göreli yol, yorum satırları ve boşlukları atılmış metin).
fn own_sources() -> Vec<(String, String)> {
    let root = crate_dir().join("src");
    let (mut dirs, mut files) = (vec![root.clone()], Vec::new());
    while let Some(dir) = dirs.pop() {
        for entry in std::fs::read_dir(&dir).unwrap() {
            let path = entry.unwrap().path();
            let rel = path.strip_prefix(&root).unwrap().display().to_string();
            if path.is_dir() {
                dirs.push(path);
            } else if rel.ends_with(".rs") && rel != "frb_generated.rs" {
                files.push((rel, compact(&std::fs::read_to_string(&path).unwrap())));
            }
        }
    }
    assert!(files.iter().any(|(rel, _)| rel == "lib.rs"));
    files
}

fn compact(source: &str) -> String {
    source
        .lines()
        .filter(|line| !line.trim_start().starts_with("//"))
        .flat_map(str::chars)
        .filter(|c| !c.is_whitespace())
        .collect()
}

/// Koşullu derlemede yalnız `#[cfg(test)]` ve `cfg!(debug_assertions)` izinli. Hedefe bağlı kod
/// (`target_os = "android"`, `unix` …) ana makinede ne clippy'ye ne sembol testine görünür;
/// `include!` ve `#[path]` da kodu bu taramanın dışına taşır.
fn hidden_code(source: &str) -> Vec<String> {
    let rest = source
        .replace("#[cfg(test)]", "")
        .replace("cfg!(debug_assertions)", "");
    [
        "cfg(",
        "cfg!",
        "cfg_attr(",
        "cfg_select!",
        "include!",
        "#[path",
    ]
    .iter()
    .flat_map(|needle| rest.match_indices(needle))
    .map(|(at, _)| rest[at..].chars().take(60).collect())
    .collect()
}

#[test]
fn own_source_has_no_target_dependent_code() {
    for (file, source) in own_sources() {
        let found = hidden_code(&source);
        assert!(found.is_empty(), "{file}: koşullu derleme {found:?}");
    }
    // Karşı örnekler: tarama kaçırmaz, izinliyi de yakalamaz.
    for bad in [
        "#[cfg(target_os = \"android\")]",
        "#[cfg(all(test, unix))]",
        "if cfg!(target_os = \"ios\") {}",
        "#[cfg_attr(target_os = \"ios\", allow(dead_code))]",
        "include!(\"gizli.txt\");",
    ] {
        assert!(!hidden_code(&compact(bad)).is_empty(), "{bad}");
    }
    assert!(hidden_code(&compact("#[cfg(test)]\nmod tests;\n// cfg(unix)")).is_empty());
}

/// Yasağı susturmaya izinli tek yer, bağlı olduğu öğeyle birlikte.
const ALLOWED_SILENCERS: &[(&str, &str)] = &[
    (
        "lib.rs",
        "#[allow(unsafe_code,clippy::unwrap_used,clippy::expect_used,clippy::indexing_slicing,clippy::panic)]modfrb_generated;",
    ),
];

/// `denied` içindeki bir kuralı susturan özniteliklerin listeleri.
fn silencers(source: &str, denied: &[String]) -> Vec<String> {
    ["allow(", "expect(", "warn("]
        .iter()
        .flat_map(|level| source.match_indices(level))
        // Öznitelik: `#[allow(` ya da `#![allow(`; `.expect(` çağrısı değil.
        .filter(|(at, _)| source[..*at].ends_with("#[") || source[..*at].ends_with("#!["))
        .map(|(at, level)| between(&source[at..], level, ")").to_owned())
        .filter(|list| list.split(',').any(|lint| denied.iter().any(|d| d == lint)))
        .collect()
}

#[test]
fn denied_lints_are_silenced_only_where_listed() {
    let manifest = read("Cargo.toml");
    let section = |name: &str, prefix: &str| -> Vec<String> {
        let (_, rest) = manifest.split_once(&format!("\n[lints.{name}]\n")).unwrap();
        rest.lines()
            .take_while(|line| !line.starts_with('['))
            .filter_map(|line| line.strip_suffix(" = \"deny\""))
            .map(|lint| format!("{prefix}{lint}"))
            .collect()
    };
    let mut denied = section("rust", "");
    denied.extend(section("clippy", "clippy::"));
    assert_eq!(denied.len(), 7, "yasak kural sayısı değişti: {denied:?}");
    // Bu kuralları kapsayan gruplar.
    for group in [
        "warnings",
        "clippy::all",
        "clippy::style",
        "clippy::restriction",
    ] {
        denied.push(group.to_owned());
    }

    for (file, mut source) in own_sources() {
        // `tests.rs` muaf, çünkü yalnız `#[cfg(test)]` ile bağlanır; bağ burada denetlenir.
        assert_eq!(
            source.matches("modtests;").count(),
            source.matches("#[cfg(test)]modtests;").count(),
            "{file}: `mod tests;` #[cfg(test)] altında değil"
        );
        if file.rsplit('/').next() == Some("tests.rs") {
            continue;
        }
        for (_, allowed) in ALLOWED_SILENCERS.iter().filter(|(f, _)| *f == file) {
            assert_eq!(source.matches(allowed).count(), 1, "{file}: {allowed}");
            source = source.replace(allowed, "");
        }
        let found = silencers(&source, &denied);
        assert!(found.is_empty(), "{file}: susturulan yasak {found:?}");
    }
    // Karşı örnekler.
    for bad in ["#[allow(dead_code, clippy::panic)]", "#![expect(warnings)]"] {
        assert_eq!(silencers(&compact(bad), &denied).len(), 1, "{bad}");
    }
    assert!(silencers(&compact("#[allow(dead_code)] x.expect(\"a\")"), &denied).is_empty());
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
    "link",
    "linkat",
    "symlink",
    "symlinkat",
    "chmod",
    "fchmod",
    "fchmodat",
];

/// Dizin okuma yalnız ELF'te aranır: Apple'da std'nin panik izi `opendir`'i kendisi içe aktarır.
const FORBIDDEN_ELF: &[&str] = &["opendir", "fdopendir"];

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

fn is_elf(library: &Path) -> bool {
    library.extension().is_some_and(|e| e == "so")
}

fn undefined_symbols(library: &Path) -> Vec<String> {
    let elf = is_elf(library);
    // Linux'taki `nm` Android ikilisini okuyamayabilir; CI, NDK'nın llvm-nm'ini NM ile verir.
    let out = Command::new(std::env::var_os("NM").unwrap_or_else(|| "nm".into()))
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

/// Koşan araç zincirinin ana makine üçlüsü (örn. `x86_64-unknown-linux-gnu`).
fn host_triple() -> String {
    let out = Command::new(std::env::var("CARGO").unwrap())
        .arg("-vV")
        .output()
        .unwrap();
    between(&String::from_utf8(out.stdout).unwrap(), "\nhost: ", "\n").to_owned()
}

/// Geçen testte de görünür: libtest yalnız `print!` ailesini tutar, doğrudan stderr yazımını tutmaz.
fn report(line: &str) {
    writeln!(std::io::stderr(), "semboller · {line}").unwrap();
}

/// Ana makine kitaplığı her koşuda denetlenir. iOS/Android ikilileri için cargo'nun yazdığı yolları ver
/// (`target/<hedef>/release/...`; hedef yoldan okunur):
/// `LIFEOS_RUST_LIBS=a.so:b.dylib cargo test --locked --test gate`.
#[test]
fn library_imports_no_forbidden_symbol() {
    let mut unchecked = targets("rust-toolchain.toml");
    let extra = std::env::var_os("LIFEOS_RUST_LIBS").unwrap_or_default();
    let mut libraries = vec![(host_triple(), build_host_library())];
    for path in std::env::split_paths(&extra).filter(|p| !p.as_os_str().is_empty()) {
        let target = path
            .components()
            .filter_map(|c| c.as_os_str().to_str())
            .find(|c| unchecked.contains(*c))
            .unwrap_or_else(|| panic!("{}: yolda gönderilen hedef yok", path.display()))
            .to_owned();
        libraries.push((target, path));
    }
    for (target, library) in libraries {
        let symbols = undefined_symbols(&library);
        // Boş ya da ayrıştırılamayan çıktı "temiz" sayılmasın: her ikili bellek ayırır.
        assert!(
            symbols.iter().any(|s| s == "malloc"),
            "{}: nm çıktısı okunamadı",
            library.display()
        );
        let hits: Vec<_> = symbols
            .iter()
            .filter(|s| {
                FORBIDDEN.contains(&s.as_str())
                    || (is_elf(&library) && FORBIDDEN_ELF.contains(&s.as_str()))
            })
            .collect();
        assert!(
            hits.is_empty(),
            "{}: yasak sembol {hits:?}",
            library.display()
        );
        let shipped = if unchecked.remove(&target) {
            "gönderilen hedef"
        } else {
            "gönderilen hedef DEĞİL"
        };
        report(&format!(
            "denetlendi: {target} ({shipped}) {}",
            library.display()
        ));
    }
    report(&format!("denetlenmeyen gönderilen hedefler: {unchecked:?}"));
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
