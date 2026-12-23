//! Ortak vektörler: Dart testiyle aynı dosya, birebir aynı sonuç.
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use serde_json::Value;

use super::*;

const VECTORS_JSON: &str = include_str!("../../../../test/fixtures/human_code/vectors.json");

const EXPECTED_VALID: usize = 6;
const EXPECTED_INVALID: usize = 16;

fn kind_of(name: &str) -> Kind {
    match name {
        "recovery" => Kind::Recovery,
        "transfer" => Kind::Transfer,
        other => panic!("bilinmeyen tür {other}"),
    }
}

fn from_hex(hex: &str) -> Vec<u8> {
    (0..hex.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&hex[i..i + 2], 16).unwrap())
        .collect()
}

fn vectors() -> Value {
    serde_json::from_str(VECTORS_JSON).unwrap()
}

#[test]
fn vector_counts() {
    let v = vectors();
    assert_eq!(v["valid"].as_array().unwrap().len(), EXPECTED_VALID);
    assert_eq!(v["invalid"].as_array().unwrap().len(), EXPECTED_INVALID);
}

#[test]
fn valid_vectors_encode_parse_and_tolerate() {
    let v = vectors();
    for item in v["valid"].as_array().unwrap() {
        let kind = kind_of(item["kind"].as_str().unwrap());
        let bytes = from_hex(item["bytesHex"].as_str().unwrap());
        let code = item["code"].as_str().unwrap();
        assert_eq!(encode(kind, &bytes).unwrap(), code);
        assert_eq!(parse(kind, code), Some(bytes.clone()));
        for variant in item["accepts"].as_array().unwrap() {
            let variant = variant.as_str().unwrap();
            assert_eq!(parse(kind, variant), Some(bytes.clone()), "{variant}");
        }
    }
}

#[test]
fn invalid_vectors_are_rejected() {
    let v = vectors();
    for item in v["invalid"].as_array().unwrap() {
        let kind = kind_of(item["kind"].as_str().unwrap());
        let input = item["input"].as_str().unwrap();
        assert_eq!(parse(kind, input), None, "{}", item["why"]);
    }
}

/// 1000 gidiş-dönüş (Rust'a özgü; Dart'ta karşılığı vektör testleri): sabit tohumlu
/// LCG (bağımlılık yok); her tür için encode → parse özdeş baytları vermeli.
#[test]
fn seeded_roundtrip_1000() {
    let mut state: u64 = 0x5DEE_CE66_D1CE_4E5B;
    let mut next = || {
        state = state
            .wrapping_mul(6_364_136_223_846_793_005)
            .wrapping_add(1_442_695_040_888_963_407);
        (state >> 56) as u8
    };
    for i in 0..1000 {
        let bytes: Vec<u8> = (0..BYTE_LENGTH).map(|_| next()).collect();
        let kind = if i % 2 == 0 {
            Kind::Recovery
        } else {
            Kind::Transfer
        };
        let code = encode(kind, &bytes).unwrap();
        assert_eq!(code.len(), 43);
        assert_eq!(parse(kind, &code), Some(bytes.clone()), "deneme {i}");
        let other = if i % 2 == 0 {
            Kind::Transfer
        } else {
            Kind::Recovery
        };
        assert_eq!(parse(other, &code), None, "tur ayrimi {i}");
    }
}

#[test]
fn wrong_length_cannot_be_encoded() {
    assert_eq!(encode(Kind::Recovery, &[0u8; 15]), Err(BadLength));
    assert_eq!(encode(Kind::Transfer, &[0u8; 17]), Err(BadLength));
}

#[test]
fn checksum_gate_catches_every_single_symbol_change() {
    let code = encode(
        Kind::Recovery,
        &from_hex("000102030405060708090a0b0c0d0e0f"),
    )
    .unwrap();
    for (i, c) in code.char_indices().skip(4) {
        if c == '-' {
            continue;
        }
        let swapped = if c == '2' { '3' } else { '2' };
        let mut mutated = code.clone();
        mutated.replace_range(i..i + 1, &swapped.to_string());
        assert_eq!(parse(Kind::Recovery, &mutated), None, "konum {i}");
    }
}

/// L2-122: reddedilen kodlar; Dart eşi `test/core/crypto/crypto_formats_test.dart`.
#[test]
fn refused_codes_open_nothing_and_only_a_later_version_says_so() {
    let file: Value = serde_json::from_str(include_str!(
        "../../../../test/fixtures/crypto_formats/refused_codes_v1.json"
    ))
    .unwrap();
    let refused = file["refused"].as_array().unwrap();
    assert_eq!(refused.len(), 34);
    for item in refused {
        let kind = kind_of(item["kind"].as_str().unwrap());
        let input = item["input"].as_str().unwrap();
        assert_eq!(parse(kind, input), None, "{item}");
        assert_eq!(
            looks_newer(kind, input),
            item["newer"].as_bool().unwrap(),
            "{item}"
        );
    }
    for item in vectors()["valid"].as_array().unwrap() {
        let kind = kind_of(item["kind"].as_str().unwrap());
        assert!(!looks_newer(kind, item["code"].as_str().unwrap()));
    }
}
