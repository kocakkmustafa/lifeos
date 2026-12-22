//! Köprünün kendisi: sürüm bildirimi ve R-00 örnek işlevi.
//!
//! `init` işlevi bilerek yok: köprünün hazır kurulumu (`setup_default_user_utils`) ortam değişkeni
//! yazar ve bütün düzeylerde sistem günlüğüne kayıt açar; uygulama günlüğüne içerik girmez (LIFE-204).

/// Kayıt türü adını normalize eder: baş/son boşluk atılır, küçük harf, iç boşluk `_` olur.
/// Boş ya da izinsiz karakter içeren ad hata verir (Dart tarafında istisna olur).
#[flutter_rust_bridge::frb(sync)]
pub fn normalize_kind(input: String) -> Result<String, String> {
    let trimmed = input.trim();
    if trimmed.is_empty() {
        return Err("kind is empty".to_string());
    }
    let mut out = String::with_capacity(trimmed.len());
    for ch in trimmed.chars() {
        if ch.is_alphanumeric() {
            out.extend(ch.to_lowercase());
        } else if ch == ' ' || ch == '_' || ch == '-' {
            out.push('_');
        } else {
            return Err(format!("invalid character in kind: {ch:?}"));
        }
    }
    Ok(out)
}

/// Çalıştığı derlemeyi tanımlar (sürüm + işaretçi genişliği + işletim sistemi).
/// Uygulama başlangıçta sürümü buradan karşılaştırır (`lib/core/rust/rust_core.dart`).
#[flutter_rust_bridge::frb(sync)]
pub fn core_info() -> String {
    format!(
        "lifeos_rust {} · {}-bit · {}",
        env!("CARGO_PKG_VERSION"),
        usize::BITS,
        std::env::consts::OS
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn normalizes_basic_names() {
        assert_eq!(
            normalize_kind("  Water Intake ".into()),
            Ok("water_intake".to_string())
        );
        assert_eq!(
            normalize_kind("sleep-log".into()),
            Ok("sleep_log".to_string())
        );
    }

    #[test]
    fn rejects_empty_and_invalid() {
        assert!(normalize_kind("   ".into()).is_err());
        assert!(normalize_kind("a/b".into()).is_err());
    }

    #[test]
    fn rejects_empty_string_and_control_whitespace() {
        assert!(normalize_kind(String::new()).is_err());
        assert!(normalize_kind("a\tb".into()).is_err());
        assert!(normalize_kind("a\u{a0}b".into()).is_err());
    }

    #[test]
    fn separators_are_not_collapsed_yet() {
        // R-00 örneği: ardışık ayraçlar daraltılmaz. Gerçek tür doğrulayıcısı (LIFE-101) bunu kesinleştirir.
        assert_eq!(normalize_kind("a  b".into()), Ok("a__b".to_string()));
    }

    #[test]
    fn handles_non_ascii() {
        assert_eq!(
            normalize_kind("Uyku Süresi".into()),
            Ok("uyku_süresi".to_string())
        );
    }
}
