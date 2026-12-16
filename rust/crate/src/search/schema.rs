//! FTS5 şeması, tetikleyiciler ve doldurma SQL'i (dizge olarak; çalıştıran Dart/Drift).
//!
//! Tasarım:
//! - `search_docs`: asıl kayıt (id, tür, gün, görüntü metni `body`, katlanmış
//!   metin `folded`). `folded` = `fold(body)`; uygulama yazarken doldurur
//!   (tetikleyici Rust çağıramaz).
//! - `search_fts`: external-content FTS5 (`content='search_docs'`); metni ikinci
//!   kez saklamaz. Yalnız `folded` dizinlenir.
//! - Tokenizer `unicode61 remove_diacritics 2`: katlama zaten ASCII'ye indirir;
//!   bu ayar Türkçe dışı dillerdeki aksanlı harfleri (é, ñ, ...) de eşler.
//!   `porter` kullanılmaz (Türkçe ekleri için anlamsız, İngilizceyi bile bozar);
//!   ek aramaları önek sorgusuyla (`TextMode::Prefix`) karşılanır.
//! - `prefix='2 3 4'`: 2-4 harflik önek sorguları dizinden gelir (hızlı).
//! - `day`: sıralanabilir tamsayı (ör. YYYYMMDD yerel gün); aralık süzgeci bununla.
//! - LIFE-103 B1: `id` yalnız FTS5 için vekil tamsayıdır; kayda bağ `ref` (hücre
//!   kimliği, TEXT, tekil). Planlayıcı `d.ref` döndürür; `cells.rowid` bağ olarak
//!   KULLANILMAZ (INTEGER PK'siz tabloda VACUUM rowid'i yeniden numaralayabilir).
//!   `sensitive` (bit maskesi) hariç tutma mekanizması, `owner` görünürlük kapsamı içindir (bkz.
//!   `planner::SearchIntent`); ikisi de LIMIT'ten önce SQL'de süzülür.
//! - Tablolar ham SQL ile kurulur (Drift tablosu değil): okunur ZIP dışa aktarımı
//!   `allTables` üzerinden gider, düz `body`/`folded` metni oraya kopyalanmaz (B4).

/// Sırayla ve ayrı ayrı çalıştırılacak şema deyimleri (her biri tek deyim).
pub fn schema_statements() -> &'static [&'static str] {
    &[
        "CREATE TABLE IF NOT EXISTS search_docs (\
         id INTEGER PRIMARY KEY, \
         ref TEXT NOT NULL UNIQUE, \
         kind TEXT NOT NULL, \
         sensitive INTEGER NOT NULL DEFAULT 0, \
         owner TEXT, \
         day INTEGER NOT NULL, \
         body TEXT NOT NULL, \
         folded TEXT NOT NULL)",
        "CREATE INDEX IF NOT EXISTS search_docs_kind_day ON search_docs(kind, day)",
        "CREATE INDEX IF NOT EXISTS search_docs_day ON search_docs(day)",
        "CREATE VIRTUAL TABLE IF NOT EXISTS search_fts USING fts5(\
         folded, \
         content='search_docs', content_rowid='id', \
         tokenize='unicode61 remove_diacritics 2', \
         prefix='2 3 4')",
        "CREATE TRIGGER IF NOT EXISTS search_docs_ai AFTER INSERT ON search_docs BEGIN \
         INSERT INTO search_fts(rowid, folded) VALUES (new.id, new.folded); END",
        "CREATE TRIGGER IF NOT EXISTS search_docs_ad AFTER DELETE ON search_docs BEGIN \
         INSERT INTO search_fts(search_fts, rowid, folded) VALUES ('delete', old.id, old.folded); END",
        "CREATE TRIGGER IF NOT EXISTS search_docs_au AFTER UPDATE ON search_docs BEGIN \
         INSERT INTO search_fts(search_fts, rowid, folded) VALUES ('delete', old.id, old.folded); \
         INSERT INTO search_fts(rowid, folded) VALUES (new.id, new.folded); END",
    ]
}

/// Var olan `search_docs` satırlarından dizini baştan kurar (ilk doldurma / onarım).
pub const REBUILD_SQL: &str = "INSERT INTO search_fts(search_fts) VALUES ('rebuild')";
