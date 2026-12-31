//! Saf kayıt doğrulayıcısı (Dart `registry_validator.dart` ile birebir davranış).
//! Saat enjekte edilir (`now_ms`); I/O yok.

use serde_json::{Map, Value};

use super::envelope::{Envelope, EnvelopeFormatError, Violation};
use super::kinds::{
    kind_known, lookup_kind, lookup_metric, FieldType, KindSpec, ASSET_CLASSES, KIND_ASSET,
    KIND_INFERENCE, KIND_MEASUREMENT, KIND_MOVEMENT, MOVEMENT_DIRECTIONS, VISIBLE_GROUPS,
};

/// Zaman damgası üst sınırı: 9999-12-31T23:59:59.999Z.
pub const MAX_TIMESTAMP_MS: i64 = 253_402_300_799_999;
pub const MIN_UTC_OFFSET_MINUTES: i64 = -12 * 60;
pub const MAX_UTC_OFFSET_MINUTES: i64 = 14 * 60;

const MS_PER_MINUTE: i64 = 60_000;
const MS_PER_DAY: i64 = 86_400_000;

/// Ham JSON zarfı: önce `Envelope::from_json`, sonra `validate`.
/// Üst düzey değer nesne değilse `MalformedEnvelope`. Boş liste = geçerli.
pub fn validate_json(json: &Value, now_ms: i64) -> Vec<Violation> {
    let Some(map) = json.as_object() else {
        return vec![Violation::MalformedEnvelope];
    };
    match Envelope::from_json(map) {
        Ok(e) => validate(&e, now_ms),
        Err(err) => vec![match err {
            EnvelopeFormatError::UnknownEnvelopeField => Violation::UnknownEnvelopeField,
            EnvelopeFormatError::MalformedEnvelope => Violation::MalformedEnvelope,
        }],
    }
}

/// Boş liste = geçerli. Sıra önemsizdir; yinelenen kod olabilir.
pub fn validate(e: &Envelope, now_ms: i64) -> Vec<Violation> {
    let mut v = Vec::new();
    if !is_uuid(&e.id) {
        v.push(Violation::InvalidId);
    }
    if is_blank(&e.owner_ref) {
        v.push(Violation::EmptyOwnerRef);
    }
    if e.revision < 1 {
        v.push(Violation::InvalidRevision);
    }
    // Kayıt grubu kapalı kümede olmalı (D10); yoksa tür grubu geçerlidir.
    if e.group
        .as_deref()
        .is_some_and(|g| !VISIBLE_GROUPS.contains(&g))
    {
        v.push(Violation::InvalidGroup);
    }
    if !valid_timestamp(e.occurred_at)
        || !valid_timestamp(e.recorded_at)
        || e.deleted_at.is_some_and(|d| !valid_timestamp(d))
    {
        v.push(Violation::InvalidTimestamp);
    }
    if e.recorded_at > now_ms {
        v.push(Violation::RecordedInFuture);
    }
    check_local_day(e, &mut v);

    if !kind_known(&e.kind) {
        v.push(Violation::UnknownKind);
    } else if let Some(spec) = lookup_kind(&e.kind, e.kind_version) {
        check_payload(e, spec, &mut v);
    } else {
        v.push(Violation::UnknownKindVersion);
    }
    v
}

pub fn is_valid(e: &Envelope, now_ms: i64) -> bool {
    validate(e, now_ms).is_empty()
}

/// Aynı kaydın önceki -> sonraki sürümü: kimlik/sahip/tür ve kindVersion sabit,
/// `recordedAt` geri gitmez, revizyon yalnız +1.
pub fn validate_transition(previous: &Envelope, next: &Envelope) -> Vec<Violation> {
    let mut v = Vec::new();
    if previous.id != next.id || previous.owner_ref != next.owner_ref || previous.kind != next.kind
    {
        v.push(Violation::IdentityChanged);
    }
    if previous.kind_version != next.kind_version {
        v.push(Violation::KindVersionChanged);
    }
    if next.recorded_at < previous.recorded_at {
        v.push(Violation::RecordedAtRegressed);
    }
    // Dart int 64 bit sarar; aynı davranış.
    if next.revision != previous.revision.wrapping_add(1) {
        v.push(Violation::RevisionNotIncrement);
    }
    v
}

fn valid_timestamp(t: i64) -> bool {
    (0..=MAX_TIMESTAMP_MS).contains(&t)
}

/// Dart `String.trim().isEmpty`: Unicode White_Space + U+FEFF.
pub(crate) fn is_blank(s: &str) -> bool {
    s.chars().all(|c| c.is_whitespace() || c == '\u{feff}')
}

/// `^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`
fn is_uuid(s: &str) -> bool {
    let b = s.as_bytes();
    b.len() == 36
        && b.iter().enumerate().all(|(i, c)| {
            if matches!(i, 8 | 13 | 18 | 23) {
                *c == b'-'
            } else {
                c.is_ascii_hexdigit()
            }
        })
}

fn is_currency(s: &str) -> bool {
    let b = s.as_bytes();
    b.len() == 3 && b.iter().all(u8::is_ascii_uppercase)
}

fn days_in_month(year: i64, month: i64) -> i64 {
    match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        _ => {
            if (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 {
                29
            } else {
                28
            }
        }
    }
}

/// Yalnız ASCII `YYYY-MM-DD`; gerçek takvim günü değilse `None`.
fn parse_local_day(s: &str) -> Option<(i64, i64, i64)> {
    let [y1, y2, y3, y4, b'-', m1, m2, b'-', d1, d2] = s.as_bytes() else {
        return None;
    };
    let digits = [y1, y2, y3, y4, m1, m2, d1, d2];
    if !digits.iter().all(|c| c.is_ascii_digit()) {
        return None;
    }
    let n = |a: &u8, b: &u8| i64::from(a - b'0') * 10 + i64::from(b - b'0');
    let year = n(y1, y2) * 100 + n(y3, y4);
    let month = n(m1, m2);
    let day = n(d1, d2);
    if year < 1 || !(1..=12).contains(&month) || day < 1 || day > days_in_month(year, month) {
        return None;
    }
    Some((year, month, day))
}

/// Gerçek bir takvim gününün `YYYY-MM-DD` metni.
pub(crate) fn is_local_day(s: &str) -> bool {
    parse_local_day(s).is_some()
}

pub(crate) fn is_utc_offset(minutes: i64) -> bool {
    (MIN_UTC_OFFSET_MINUTES..=MAX_UTC_OFFSET_MINUTES).contains(&minutes)
}

/// Yerel epoch ms -> (yıl, ay, gün); yıl 1..=9999 dışındaysa `None`.
fn civil_from_local_ms(local_ms: i64) -> Option<(i64, i64, i64)> {
    let z = local_ms.div_euclid(MS_PER_DAY) + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z.rem_euclid(146_097);
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let day = doy - (153 * mp + 2) / 5 + 1;
    let month = if mp < 10 { mp + 3 } else { mp - 9 };
    let year = yoe + era * 400 + i64::from(month <= 2);
    (1..=9999).contains(&year).then_some((year, month, day))
}

fn check_local_day(e: &Envelope, v: &mut Vec<Violation>) {
    if !is_utc_offset(e.utc_offset_minutes) {
        v.push(Violation::InvalidUtcOffset);
        return;
    }
    let Some(day) = parse_local_day(&e.local_day) else {
        v.push(Violation::InvalidLocalDay);
        return;
    };
    if !valid_timestamp(e.occurred_at) {
        return; // zaten InvalidTimestamp
    }
    let local_ms = e.occurred_at + e.utc_offset_minutes * MS_PER_MINUTE;
    if civil_from_local_ms(local_ms) != Some(day) {
        v.push(Violation::LocalDayMismatch);
    }
}

fn type_matches(t: FieldType, value: &Value) -> bool {
    match t {
        FieldType::Str | FieldType::Text => value.is_string(),
        FieldType::Integer => value.is_i64(),
        FieldType::Number => value.is_number(),
        FieldType::Boolean => value.is_boolean(),
        FieldType::StringList | FieldType::UuidList => value
            .as_array()
            .is_some_and(|a| a.iter().all(Value::is_string)),
        FieldType::Any => true,
    }
}

fn content_ok(t: FieldType, value: &Value) -> bool {
    let all_strings = |f: fn(&str) -> bool| {
        value
            .as_array()
            .is_some_and(|a| a.iter().all(|x| x.as_str().is_some_and(f)))
    };
    match t {
        FieldType::Str => value.as_str().is_some_and(|s| !is_blank(s)),
        FieldType::StringList => all_strings(|s| !is_blank(s)),
        FieldType::UuidList => all_strings(is_uuid),
        FieldType::Integer
        | FieldType::Number
        | FieldType::Boolean
        | FieldType::Text
        | FieldType::Any => true,
    }
}

/// Açık `null` = alan yok.
fn present<'a>(p: &'a Map<String, Value>, name: &str) -> Option<&'a Value> {
    p.get(name).filter(|v| !v.is_null())
}

fn check_payload(e: &Envelope, spec: &KindSpec, v: &mut Vec<Violation>) {
    let p = &e.payload;
    for f in spec.fields {
        match present(p, f.name) {
            None => {
                if f.required {
                    v.push(Violation::MissingPayloadField);
                }
            }
            Some(value) => {
                if !type_matches(f.ty, value) {
                    v.push(Violation::WrongPayloadType);
                } else if !content_ok(f.ty, value) {
                    v.push(Violation::InvalidPayload);
                }
            }
        }
    }
    // Şemada olmayan alan (değeri null olsa da) reddedilir.
    if p.keys().any(|k| spec.field(k).is_none()) {
        v.push(Violation::InvalidPayload);
    }
    if v.iter().any(|x| {
        matches!(
            x,
            Violation::MissingPayloadField | Violation::WrongPayloadType
        )
    }) {
        return; // tür bazlı kurallar tip güvenli değil
    }
    if e.kind_version >= 2 {
        check_version2(e.kind.as_str(), e.kind_version, p, v);
        return;
    }
    match e.kind.as_str() {
        KIND_MOVEMENT => check_movement(p, v),
        KIND_MEASUREMENT => check_measurement(p, v),
        KIND_ASSET => {
            let amount = present(p, "amountMinor");
            let currency = present(p, "currency");
            if amount.is_some() != currency.is_some() {
                v.push(Violation::InvalidMoney);
            } else if amount.is_some() {
                check_money(p, v);
            }
        }
        KIND_INFERENCE => {
            let c = present(p, "confidence").and_then(Value::as_f64);
            if !c.is_some_and(|c| (0.0..=1.0).contains(&c)) {
                v.push(Violation::InvalidPayload);
            }
        }
        _ => {}
    }
}

/// Sürüm 2 (L2-047; Dart `_checkVersion2`): sürüm 1 alanları isteğe bağlıdır;
/// biri varsa sürüm 1 kuralı onlara aynen uygulanır.
///
/// Sürüm 3 (L2-230): para listesinin hareketi `amount` ve `currency` taşır, küçük birim tutarı yoktur;
/// ölçümde sürüm 1 kuralını yalnız `metric` ve `absent` ister.
fn check_version2(kind: &str, version: i64, p: &Map<String, Value>, v: &mut Vec<Violation>) {
    match kind {
        KIND_MOVEMENT => {
            if let Some(d) = present(p, "direction") {
                if !d.as_str().is_some_and(|d| MOVEMENT_DIRECTIONS.contains(&d)) {
                    v.push(Violation::InvalidPayload);
                }
            }
            let amount = present(p, "amountMinor");
            let currency = present(p, "currency");
            if amount.is_some() != currency.is_some() && (version < 3 || currency.is_none()) {
                v.push(Violation::InvalidMoney);
            } else if amount.is_some() {
                check_money(p, v);
                if amount.and_then(Value::as_i64).is_some_and(|a| a <= 0) {
                    v.push(Violation::InvalidMoney);
                }
            }
        }
        KIND_MEASUREMENT => {
            let asks: &[&str] = if version < 3 {
                &["metric", "unit", "value", "absent"]
            } else {
                &["metric", "absent"]
            };
            if asks.iter().any(|k| present(p, k).is_some()) {
                check_measurement(p, v);
            }
        }
        KIND_ASSET => {
            let class_ok = present(p, "assetClass")
                .and_then(Value::as_str)
                .is_some_and(|c| ASSET_CLASSES.contains(&c));
            if !class_ok {
                v.push(Violation::InvalidPayload);
            }
            // `currency` tek başına eski bir satırın metnidir; tutar varsa
            // para kuralı geçerlidir.
            if present(p, "amountMinor").is_some() {
                check_money(p, v);
            }
        }
        _ => {}
    }
}

/// Ölçüm: metrik bilinen sayısal bir tür, birim eşleşir, değer min/max/tamsayı
/// kısıtlarına uyar; `value` ile `absent` birlikte olamaz, ikisi de yoksa geçersiz.
fn check_measurement(p: &Map<String, Value>, v: &mut Vec<Violation>) {
    let has_value = present(p, "value").is_some();
    let absent = present(p, "absent").and_then(Value::as_bool) == Some(true);
    if has_value == absent {
        v.push(Violation::InvalidPayload);
    }
    let spec = present(p, "metric")
        .and_then(Value::as_str)
        .and_then(lookup_metric);
    let Some(spec) = spec else {
        v.push(Violation::InvalidPayload);
        return;
    };
    if present(p, "unit").and_then(Value::as_str) != Some(spec.unit) {
        v.push(Violation::InvalidPayload);
    }
    let Some(value) = present(p, "value").and_then(Value::as_f64) else {
        return;
    };
    if value < spec.min || value > spec.max || (spec.integer && value.fract() != 0.0) {
        v.push(Violation::InvalidPayload);
    }
}

/// Movement: para zorunlu, tutar > 0, yön `in`/`out`.
fn check_movement(p: &Map<String, Value>, v: &mut Vec<Violation>) {
    let dir_ok = present(p, "direction")
        .and_then(Value::as_str)
        .is_some_and(|d| MOVEMENT_DIRECTIONS.contains(&d));
    if !dir_ok {
        v.push(Violation::InvalidPayload);
    }
    check_money(p, v);
    if present(p, "amountMinor")
        .and_then(Value::as_i64)
        .is_some_and(|a| a <= 0)
    {
        v.push(Violation::InvalidMoney);
    }
}

fn check_money(p: &Map<String, Value>, v: &mut Vec<Violation>) {
    let amount_ok = present(p, "amountMinor").is_some_and(Value::is_i64);
    let currency_ok = present(p, "currency")
        .and_then(Value::as_str)
        .is_some_and(is_currency);
    if !amount_ok || !currency_ok {
        v.push(Violation::InvalidMoney);
    }
}
