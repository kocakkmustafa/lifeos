//! Kayıt defteri zarfı ve ihlal kodları (Dart `registry_envelope.dart` +
//! `RegistryViolation` karşılığı). Bu modül doğrulamaz; doğrulama `validator.rs`.

use serde_json::{Map, Value};

/// İhlal kodları; adlar Dart `RegistryViolation` enum adlarıdır (camelCase).
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum Violation {
    InvalidId,
    EmptyOwnerRef,
    UnknownKind,
    UnknownKindVersion,
    InvalidRevision,
    InvalidTimestamp,
    RecordedInFuture,
    InvalidUtcOffset,
    InvalidLocalDay,
    LocalDayMismatch,
    MissingPayloadField,
    WrongPayloadType,
    InvalidPayload,
    InvalidMoney,
    RevisionNotIncrement,
    IdentityChanged,
    KindVersionChanged,
    RecordedAtRegressed,
    UnknownEnvelopeField,
    MalformedEnvelope,
    InvalidGroup,
}

impl Violation {
    pub const ALL: [Violation; 21] = [
        Violation::InvalidId,
        Violation::EmptyOwnerRef,
        Violation::UnknownKind,
        Violation::UnknownKindVersion,
        Violation::InvalidRevision,
        Violation::InvalidTimestamp,
        Violation::RecordedInFuture,
        Violation::InvalidUtcOffset,
        Violation::InvalidLocalDay,
        Violation::LocalDayMismatch,
        Violation::MissingPayloadField,
        Violation::WrongPayloadType,
        Violation::InvalidPayload,
        Violation::InvalidMoney,
        Violation::RevisionNotIncrement,
        Violation::IdentityChanged,
        Violation::KindVersionChanged,
        Violation::RecordedAtRegressed,
        Violation::UnknownEnvelopeField,
        Violation::MalformedEnvelope,
        Violation::InvalidGroup,
    ];

    /// Dart enum adı (camelCase); ortak vektörlerdeki `expected` değeri.
    pub fn as_str(self) -> &'static str {
        match self {
            Violation::InvalidId => "invalidId",
            Violation::EmptyOwnerRef => "emptyOwnerRef",
            Violation::UnknownKind => "unknownKind",
            Violation::UnknownKindVersion => "unknownKindVersion",
            Violation::InvalidRevision => "invalidRevision",
            Violation::InvalidTimestamp => "invalidTimestamp",
            Violation::RecordedInFuture => "recordedInFuture",
            Violation::InvalidUtcOffset => "invalidUtcOffset",
            Violation::InvalidLocalDay => "invalidLocalDay",
            Violation::LocalDayMismatch => "localDayMismatch",
            Violation::MissingPayloadField => "missingPayloadField",
            Violation::WrongPayloadType => "wrongPayloadType",
            Violation::InvalidPayload => "invalidPayload",
            Violation::InvalidMoney => "invalidMoney",
            Violation::RevisionNotIncrement => "revisionNotIncrement",
            Violation::IdentityChanged => "identityChanged",
            Violation::KindVersionChanged => "kindVersionChanged",
            Violation::RecordedAtRegressed => "recordedAtRegressed",
            Violation::UnknownEnvelopeField => "unknownEnvelopeField",
            Violation::MalformedEnvelope => "malformedEnvelope",
            Violation::InvalidGroup => "invalidGroup",
        }
    }
}

/// Kaydın kaynağı.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Source {
    UserStated,
    ApiFetched,
    AiInferred,
    Deterministic,
    Sync,
}

impl Source {
    pub fn parse(name: &str) -> Option<Source> {
        match name {
            "userStated" => Some(Source::UserStated),
            "apiFetched" => Some(Source::ApiFetched),
            "aiInferred" => Some(Source::AiInferred),
            "deterministic" => Some(Source::Deterministic),
            "sync" => Some(Source::Sync),
            _ => None,
        }
    }

    pub fn as_str(self) -> &'static str {
        match self {
            Source::UserStated => "userStated",
            Source::ApiFetched => "apiFetched",
            Source::AiInferred => "aiInferred",
            Source::Deterministic => "deterministic",
            Source::Sync => "sync",
        }
    }
}

/// Zarf JSON'u okunamadı (Dart `EnvelopeFormatException`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EnvelopeFormatError {
    UnknownEnvelopeField,
    MalformedEnvelope,
}

impl EnvelopeFormatError {
    pub fn violation(self) -> Violation {
        match self {
            EnvelopeFormatError::UnknownEnvelopeField => Violation::UnknownEnvelopeField,
            EnvelopeFormatError::MalformedEnvelope => Violation::MalformedEnvelope,
        }
    }
}

pub const ENVELOPE_KEYS: &[&str] = &[
    "id",
    "ownerRef",
    "kind",
    "kindVersion",
    "occurredAt",
    "recordedAt",
    "localDay",
    "utcOffsetMinutes",
    "source",
    "revision",
    "deletedAt",
    "visible",
    "group",
    "payload",
];

#[derive(Debug, Clone, PartialEq)]
pub struct Envelope {
    pub id: String,
    pub owner_ref: String,
    pub kind: String,
    pub kind_version: i64,
    pub occurred_at: i64,
    pub recorded_at: i64,
    pub local_day: String,
    pub utc_offset_minutes: i64,
    pub source: Source,
    pub revision: i64,
    pub deleted_at: Option<i64>,
    pub visible: bool,
    pub group: Option<String>,
    pub payload: Map<String, Value>,
}

type FormatResult<T> = Result<T, EnvelopeFormatError>;

impl Envelope {
    /// TEK null kuralı: açık `null` = alan yok. `deletedAt`, `group`, `visible`
    /// (varsayılan true) yoksa/null ise varsayılana düşer; diğer alanlar yoksa/null
    /// ise `MalformedEnvelope`. Bilinmeyen anahtar (değeri null olsa da) ve yanlış
    /// tür reddedilir. Tamsayı alanında `1.0` tamsayı sayılmaz.
    pub fn from_json(json: &Map<String, Value>) -> FormatResult<Envelope> {
        if json.keys().any(|k| !ENVELOPE_KEYS.contains(&k.as_str())) {
            return Err(EnvelopeFormatError::UnknownEnvelopeField);
        }
        let bad = EnvelopeFormatError::MalformedEnvelope;
        let req_str = |k: &str| -> FormatResult<String> {
            json.get(k)
                .and_then(Value::as_str)
                .map(str::to_owned)
                .ok_or(bad)
        };
        let req_int =
            |k: &str| -> FormatResult<i64> { json.get(k).and_then(Value::as_i64).ok_or(bad) };
        let source = Source::parse(&req_str("source")?).ok_or(bad)?;
        let payload = json
            .get("payload")
            .and_then(Value::as_object)
            .cloned()
            .ok_or(bad)?;
        let deleted_at = match json.get("deletedAt") {
            None | Some(Value::Null) => None,
            Some(v) => Some(v.as_i64().ok_or(bad)?),
        };
        let visible = match json.get("visible") {
            None | Some(Value::Null) => true,
            Some(v) => v.as_bool().ok_or(bad)?,
        };
        let group = match json.get("group") {
            None | Some(Value::Null) => None,
            Some(v) => Some(v.as_str().ok_or(bad)?.to_owned()),
        };
        Ok(Envelope {
            id: req_str("id")?,
            owner_ref: req_str("ownerRef")?,
            kind: req_str("kind")?,
            kind_version: req_int("kindVersion")?,
            occurred_at: req_int("occurredAt")?,
            recorded_at: req_int("recordedAt")?,
            local_day: req_str("localDay")?,
            utc_offset_minutes: req_int("utcOffsetMinutes")?,
            source,
            revision: req_int("revision")?,
            deleted_at,
            visible,
            group,
            payload,
        })
    }

    /// `from_json`un tersi (Dart `toJson`): bütün alanlar yazılır, yük olduğu gibi kalır.
    pub fn to_json(&self) -> Map<String, Value> {
        let fields: [(&str, Value); 14] = [
            ("id", self.id.as_str().into()),
            ("ownerRef", self.owner_ref.as_str().into()),
            ("kind", self.kind.as_str().into()),
            ("kindVersion", self.kind_version.into()),
            ("occurredAt", self.occurred_at.into()),
            ("recordedAt", self.recorded_at.into()),
            ("localDay", self.local_day.as_str().into()),
            ("utcOffsetMinutes", self.utc_offset_minutes.into()),
            ("source", self.source.as_str().into()),
            ("revision", self.revision.into()),
            ("deletedAt", self.deleted_at.into()),
            ("visible", self.visible.into()),
            ("group", self.group.clone().into()),
            ("payload", self.payload.clone().into()),
        ];
        fields.map(|(k, v)| (k.to_owned(), v)).into_iter().collect()
    }
}
