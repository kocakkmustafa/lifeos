//! FTS5 planlayıcı testleri: 10.000 sentetik kayıtta isabet/gecikme ölçümü,
//! Türkçe İ/ı katlaması karşılaştırması, K7 (ücretsiz profil), enjeksiyon.
//! Ölçüm tablosu: `cargo test --release search -- --nocapture`.
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use std::collections::BTreeSet;
use std::sync::{Mutex, MutexGuard};
use std::time::Instant;

use rusqlite::{params, params_from_iter, types::Value, Connection};

use super::*;

const N: usize = 10_000;

// (kanonik yazım) Türkçe kavramlar; katlanmış biçimleri birbirinden farklı olmalı.
const TR: &[&str] = &[
    "istanbul",
    "ıspanak",
    "ışık",
    "şeker",
    "çay",
    "dağ",
    "göz",
    "üzüm",
    "öğrenci",
    "uyku",
    "sağlık",
    "çalışma",
    "koşu",
    "yürüyüş",
    "kahvaltı",
    "akşam",
    "bütçe",
    "alışveriş",
    "ıhlamur",
    "iş",
    "gün",
    "ağrı",
    "yağmur",
    "çocuk",
    "ölçüm",
    "ısınma",
    "ilaç",
    "şarkı",
    "toplantı",
    "güneş",
];
const EN: &[&str] = &[
    "sleep",
    "running",
    "water",
    "budget",
    "coffee",
    "meeting",
    "project",
    "health",
    "study",
    "travel",
    "garden",
    "invoice",
    "library",
    "workout",
    "breakfast",
    "weekend",
    "doctor",
    "recipe",
    "journal",
    "habit",
];
const KINDS: &[&str] = &["note", "task", "expense", "workout", "journal"];

struct Lcg(u64);
impl Lcg {
    fn next(&mut self) -> u64 {
        self.0 = self
            .0
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        self.0 >> 33
    }
    fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
}

fn tr_upper(s: &str) -> String {
    s.chars()
        .flat_map(|c| match c {
            'i' => vec!['İ'],
            'ı' => vec!['I'],
            o => o.to_uppercase().collect(),
        })
        .collect()
}
fn ascii_tr(s: &str) -> String {
    s.chars()
        .map(|c| match c {
            'ı' => 'i',
            'ş' => 's',
            'ç' => 'c',
            'ğ' => 'g',
            'ü' => 'u',
            'ö' => 'o',
            o => o,
        })
        .collect()
}
/// 0 kanonik, 1 Türkçe büyük, 2 ASCII, 3 ASCII büyük.
fn variant(w: &str, v: usize) -> String {
    match v {
        0 => w.to_string(),
        1 => tr_upper(w),
        2 => ascii_tr(w),
        _ => ascii_tr(w).to_uppercase(),
    }
}

struct Rec {
    id: i64,
    kind: &'static str,
    day: i64,
    words: Vec<usize>, // sözlük indeksi (TR ++ EN)
    body: String,
}

fn vocab() -> Vec<&'static str> {
    TR.iter().chain(EN.iter()).copied().collect()
}

fn gen_records() -> Vec<Rec> {
    let v = vocab();
    let mut g = Lcg(0x5EED_1234);
    (0..N)
        .map(|i| {
            let n = 3 + g.below(4);
            let words: Vec<usize> = (0..n).map(|_| g.below(v.len())).collect();
            let body = words
                .iter()
                .map(|&w| variant(v[w], g.below(4)))
                .collect::<Vec<_>>()
                .join(" ");
            let d = i % 360;
            Rec {
                id: i as i64 + 1,
                kind: KINDS[g.below(KINDS.len())],
                day: 20240000 + (d / 30 + 1) as i64 * 100 + (d % 30 + 1) as i64,
                words,
                body,
            }
        })
        .collect()
}

fn load(conn: &Connection, recs: &[Rec]) {
    for s in schema_statements() {
        conn.execute(s, []).unwrap();
    }
    conn.execute_batch("BEGIN").unwrap();
    let mut st = conn
        .prepare("INSERT INTO search_docs(id,ref,kind,day,body,folded) VALUES (?1,?2,?3,?4,?5,?6)")
        .unwrap();
    for r in recs {
        // `ref` = id'nin metni: sonuçlar `d.ref` olarak döner, testler sayıya geri çevirir.
        st.execute(params![
            r.id,
            r.id.to_string(),
            r.kind,
            r.day,
            r.body,
            fold(&r.body)
        ])
        .unwrap();
    }
    drop(st);
    conn.execute_batch("COMMIT").unwrap();
}

fn run(conn: &Connection, plan: &SearchPlan) -> Vec<i64> {
    let vals: Vec<Value> = plan
        .params
        .iter()
        .map(|p| match p {
            Param::Text(s) => Value::Text(s.clone()),
            Param::Int(i) => Value::Integer(*i),
        })
        .collect();
    let mut st = conn.prepare(&plan.sql).unwrap();
    let rows = st
        .query_map(params_from_iter(vals), |r| r.get::<_, String>(0))
        .unwrap();
    rows.map(|r| r.unwrap().parse::<i64>().unwrap()).collect()
}

fn intent(text: &str, mode: TextMode) -> SearchIntent {
    SearchIntent {
        text: text.to_string(),
        mode,
        limit: MAX_LIMIT_FOR_TESTS,
        ..Default::default()
    }
}
const MAX_LIMIT_FOR_TESTS: u32 = 10_000;

#[derive(Default, Clone, Copy)]
struct Score {
    tp: usize,
    fp: usize,
    fnn: usize,
}
impl Score {
    fn add(&mut self, got: &[i64], exp: &BTreeSet<i64>) {
        let g: BTreeSet<i64> = got.iter().copied().collect();
        self.tp += g.intersection(exp).count();
        self.fp += g.difference(exp).count();
        self.fnn += exp.difference(&g).count();
    }
    fn precision(&self) -> f64 {
        if self.tp + self.fp == 0 {
            1.0
        } else {
            self.tp as f64 / (self.tp + self.fp) as f64
        }
    }
    fn recall(&self) -> f64 {
        if self.tp + self.fnn == 0 {
            1.0
        } else {
            self.tp as f64 / (self.tp + self.fnn) as f64
        }
    }
}

fn pct(sorted: &[u128], p: f64) -> u128 {
    let i = ((sorted.len() as f64 * p).ceil() as usize).saturating_sub(1);
    sorted[i.min(sorted.len() - 1)]
}

fn expected_concept(recs: &[Rec], c: usize) -> BTreeSet<i64> {
    recs.iter()
        .filter(|r| r.words.contains(&c))
        .map(|r| r.id)
        .collect()
}

// ---------- birim testleri ----------

#[test]
fn fold_turkish_cases() {
    for s in ["İstanbul", "ISTANBUL", "istanbul", "Istanbul", "ıstanbul"] {
        assert_eq!(fold(s), "istanbul", "{s}");
    }
    for s in ["ıspanak", "Ispanak", "ISPANAK", "İspanak"] {
        assert_eq!(fold(s), "ispanak", "{s}");
    }
    assert_eq!(fold("IŞIK"), "isik");
    assert_eq!(fold("şçğüö ŞÇĞÜÖ"), "scguo scguo");
    // ayrışık (NFD) İ ve ş
    assert_eq!(fold("I\u{0307}stanbul"), "istanbul");
    assert_eq!(fold("s\u{0327}eker"), "seker");
    // Türkçe dışı aksanı katlama dokunmaz; unicode61 remove_diacritics 2 halleder.
    assert_eq!(fold("Café"), "café");
}

#[test]
fn fold_vocab_has_no_collisions() {
    let v = vocab();
    let set: BTreeSet<String> = v.iter().map(|w| fold(w)).collect();
    assert_eq!(set.len(), v.len());
    for w in &v {
        for k in 0..4 {
            assert_eq!(fold(&variant(w, k)), fold(w));
        }
    }
}

#[test]
fn planner_shapes() {
    let p = plan_search(&intent("Istanbul şeker", TextMode::Free)).unwrap();
    assert_eq!(p.params[0], Param::Text("\"istanbul\" \"seker\"".into()));
    assert!(p.sql.contains("MATCH ?1"));
    assert!(!p.sql.contains("istanbul"));

    let p = plan_search(&intent("ışık yeşil", TextMode::Phrase)).unwrap();
    assert_eq!(p.params[0], Param::Text("\"isik yesil\"".into()));

    let p = plan_search(&intent("ıspa", TextMode::Prefix)).unwrap();
    assert_eq!(p.params[0], Param::Text("\"ispa\"*".into()));

    let p = plan_search(&SearchIntent {
        text: "su".into(),
        kinds: vec!["task".into(), "note".into()],
        from_day: Some(20240101),
        to_day: Some(20240131),
        limit: 5,
        ..Default::default()
    })
    .unwrap();
    assert!(p.sql.contains("d.kind IN (?2, ?3)"));
    assert!(p.sql.contains("d.day >= ?4") && p.sql.contains("d.day <= ?5"));
    assert!(p.sql.ends_with("LIMIT ?6"));
    assert_eq!(p.params.len(), 6);
    assert_eq!(p.params[5], Param::Int(5));

    // yalnız süzgeç: MATCH yok
    let p = plan_search(&SearchIntent {
        kinds: vec!["note".into()],
        ..Default::default()
    })
    .unwrap();
    assert!(!p.sql.contains("MATCH"));
}

#[test]
fn planner_errors_no_panic() {
    for t in ["", "   ", "!!! ... ---", "\"\"", "*", "()", ":::"] {
        assert_eq!(
            plan_search(&intent(t, TextMode::Free)),
            Err(PlanError::EmptyQuery),
            "{t:?}"
        );
    }
    let long = "a".repeat(planner::MAX_QUERY_CHARS + 1);
    assert_eq!(
        plan_search(&intent(&long, TextMode::Free)),
        Err(PlanError::QueryTooLong)
    );
    let r = SearchIntent {
        from_day: Some(2),
        to_day: Some(1),
        ..Default::default()
    };
    assert_eq!(plan_search(&r), Err(PlanError::InvalidRange));
    let k = SearchIntent {
        text: "a".into(),
        kinds: vec![String::new()],
        ..Default::default()
    };
    assert_eq!(plan_search(&k), Err(PlanError::EmptyKind));
    let k = SearchIntent {
        text: "a".into(),
        kinds: (0..40).map(|i| i.to_string()).collect(),
        ..Default::default()
    };
    assert_eq!(plan_search(&k), Err(PlanError::TooManyKinds));
}

#[test]
fn very_long_query_is_capped_and_runs() {
    let words: Vec<String> = (0..1000).map(|i| format!("w{i}")).collect();
    let text = words.join(" ");
    let text: String = text.chars().take(planner::MAX_QUERY_CHARS).collect();
    let plan = plan_search(&intent(&text, TextMode::Free)).unwrap();
    match &plan.params[0] {
        Param::Text(m) => assert_eq!(m.matches('"').count(), planner::MAX_TOKENS * 2),
        _ => panic!(),
    }
    let conn = Connection::open_in_memory().unwrap();
    load(&conn, &[]);
    assert!(run(&conn, &plan).is_empty());
}

// ---------- 10k ölçüm ----------

/// 10k kayıt yükleyen ağır testler cargo'nun paralel iş parçacıklarında aynı anda
/// koşmasın (paylaşılan 2 çekirdekli CI'da gecikme ölçümü kararsızlaşır).
/// Zehirlenmiş kilitte de devam edilir.
static HEAVY: Mutex<()> = Mutex::new(());

fn serial() -> MutexGuard<'static, ()> {
    HEAVY.lock().unwrap_or_else(|e| e.into_inner())
}

fn build() -> (Connection, Vec<Rec>) {
    let recs = gen_records();
    let conn = Connection::open_in_memory().unwrap();
    load(&conn, &recs);
    (conn, recs)
}

fn timed(conn: &Connection, i: &SearchIntent, lat: &mut Vec<u128>) -> Vec<i64> {
    let plan = plan_search(i).unwrap();
    let t = Instant::now();
    let got = run(conn, &plan);
    lat.push(t.elapsed().as_micros());
    got
}

#[test]
fn measure_10k_hits_latency_and_turkish_fold() {
    let _serial = serial();
    let (conn, recs) = build();
    let v = vocab();
    let mut lat: Vec<u128> = Vec::new();

    // Katlamasız taban: aynı kayıtlar, yalın unicode61, ham metin, ham sorgu.
    conn.execute(
        "CREATE VIRTUAL TABLE raw_fts USING fts5(body, tokenize='unicode61 remove_diacritics 2')",
        [],
    )
    .unwrap();
    for r in &recs {
        conn.execute(
            "INSERT INTO raw_fts(rowid, body) VALUES (?1, ?2)",
            params![r.id, r.body],
        )
        .unwrap();
    }
    let raw_query = |q: &str| -> Vec<i64> {
        let mut st = conn
            .prepare("SELECT rowid FROM raw_fts WHERE raw_fts MATCH ?1")
            .unwrap();
        let m = format!("\"{q}\"");
        let rows = st.query_map([m], |r| r.get::<_, i64>(0)).unwrap();
        rows.map(|r| r.unwrap()).collect()
    };

    let mut folded_tr = [Score::default(); 4];
    let mut raw_tr = [Score::default(); 4];
    let mut folded_en = Score::default();
    let mut prefix = Score::default();
    let mut combo = Score::default();
    let mut phrase = Score::default();
    // Sorgu kümesi 3 kez koşar; p95 en küçük olan koşunun gecikmeleri raporlanır
    // (paylaşılan CI'da tek seferlik gürültüyü eler). Puanlar her koşuda sıfırlanır.
    let mut best: Option<(u128, Vec<u128>)> = None;
    for _pass in 0..3 {
        lat.clear();
        folded_tr = [Score::default(); 4];
        raw_tr = [Score::default(); 4];
        folded_en = Score::default();
        prefix = Score::default();
        combo = Score::default();
        phrase = Score::default();
        // Tam terim (serbest metin), 4 yazım varyantı; TR ve EN ayrı puanlanır.
        for (c, w) in v.iter().enumerate() {
            let exp = expected_concept(&recs, c);
            for k in 0..4 {
                let q = variant(w, k);
                let got = timed(&conn, &intent(&q, TextMode::Free), &mut lat);
                if c < TR.len() {
                    folded_tr[k].add(&got, &exp);
                    raw_tr[k].add(&raw_query(&q), &exp);
                } else {
                    folded_en.add(&got, &exp);
                }
            }
        }
        // Önek: kavramın katlanmış ilk 3 harfi (+ büyük/ASCII yazım).
        for (c, w) in v.iter().enumerate() {
            // Beklenti fold()'dan bağımsız: sözlük kanonik küçük harftir, ASCII karşılığı
            // (üreteç bilgisi, `ascii_tr`) önek ve eşleşme ölçütüdür.
            let p3: String = ascii_tr(w).chars().take(3).collect();
            let exp: BTreeSet<i64> = recs
                .iter()
                .filter(|r| r.words.iter().any(|&x| ascii_tr(v[x]).starts_with(&p3)))
                .map(|r| r.id)
                .collect();
            let q = variant(&p3, c % 4);
            let got = timed(&conn, &intent(&q, TextMode::Prefix), &mut lat);
            prefix.add(&got, &exp);
        }
        // İki terim VE + tür süzgeci + gün aralığı + ifade.
        let mut g = Lcg(77);
        for _ in 0..200 {
            let (a, b) = (g.below(v.len()), g.below(v.len()));
            let kind = KINDS[g.below(KINDS.len())];
            let (d0, d1) = (
                20240100 + g.below(400) as i64,
                20240700 + g.below(400) as i64,
            );
            let q = format!(
                "{} {}",
                variant(v[a], g.below(4)),
                variant(v[b], g.below(4))
            );
            let i = SearchIntent {
                text: q.clone(),
                kinds: vec![kind.to_string()],
                from_day: Some(d0),
                to_day: Some(d1),
                limit: MAX_LIMIT_FOR_TESTS,
                ..Default::default()
            };
            let exp: BTreeSet<i64> = recs
                .iter()
                .filter(|r| r.words.contains(&a) && r.words.contains(&b))
                .filter(|r| r.kind == kind && r.day >= d0 && r.day <= d1)
                .map(|r| r.id)
                .collect();
            combo.add(&timed(&conn, &i, &mut lat), &exp);

            let exp: BTreeSet<i64> = recs
                .iter()
                .filter(|r| r.words.windows(2).any(|w| w[0] == a && w[1] == b))
                .map(|r| r.id)
                .collect();
            let got = timed(&conn, &intent(&q, TextMode::Phrase), &mut lat);
            phrase.add(&got, &exp);
        }
        lat.sort_unstable();
        let this_p95 = pct(&lat, 0.95);
        if best.as_ref().is_none_or(|(b, _)| this_p95 < *b) {
            best = Some((this_p95, lat.clone()));
        }
    }
    lat = best.unwrap().1;
    let (p50, p95, mx) = (pct(&lat, 0.5), pct(&lat, 0.95), *lat.last().unwrap());
    let prof = if cfg!(debug_assertions) {
        "debug"
    } else {
        "release"
    };
    println!(
        "\n=== FTS5 olcum ({prof}, {N} kayit, {} sorgu) ===",
        lat.len()
    );
    println!("{:<34}{:>10}{:>10}", "sorgu kumesi", "precision", "recall");
    let row = |n: &str, s: &Score| println!("{:<34}{:>9.4}{:>10.4}", n, s.precision(), s.recall());
    row("EN tam terim (katlamali)", &folded_en);
    let names = [
        "kanonik (ışık)",
        "TR buyuk (IŞIK)",
        "ASCII (isik)",
        "ASCII buyuk (ISIK)",
    ];
    for (n, s) in names.iter().zip(raw_tr.iter()) {
        row(&format!("TR {n} KATLAMASIZ"), s);
    }
    for (n, s) in names.iter().zip(folded_tr.iter()) {
        row(&format!("TR {n} katlamali"), s);
    }
    row("onek (3 harf, katlamali)", &prefix);
    row("VE+tur+gun araligi", &combo);
    row("tam ifade", &phrase);
    println!("gecikme us: p50={p50} p95={p95} max={mx}  (esik: release 150000, debug 500000 us)");

    assert_eq!(folded_en.recall(), 1.0);
    assert_eq!(folded_en.precision(), 1.0);
    for (k, s) in folded_tr.iter().enumerate() {
        assert_eq!(s.recall(), 1.0, "katlamali TR recall k={k}");
        assert_eq!(s.precision(), 1.0, "katlamali TR precision k={k}");
    }
    let raw_recall: f64 = raw_tr.iter().map(Score::recall).sum::<f64>() / 4.0;
    let fold_recall: f64 = folded_tr.iter().map(Score::recall).sum::<f64>() / 4.0;
    println!("TR ortalama recall: katlamasiz={raw_recall:.4} katlamali={fold_recall:.4}");
    assert!(
        raw_recall < 0.9,
        "katlamasiz taban beklenenden iyi: {raw_recall}"
    );
    for s in [&prefix, &combo, &phrase] {
        assert_eq!(s.recall(), 1.0);
        assert_eq!(s.precision(), 1.0);
    }
    // Debug'ta gömülü SQLite -O0 derlenir (ölçüm ~76 ms); eşik profile göre cömert.
    let limit_us: u128 = if cfg!(debug_assertions) {
        500_000
    } else {
        150_000
    };
    assert!(p95 < limit_us, "p95 {p95} us (eşik {limit_us})");
}

/// K7: ücretsiz profil. Planlayıcı API'sinde yetki/abonelik/profil parametresi
/// yoktur (`SearchIntent` alanlarına bakın); arama hiçbir premium girdi olmadan
/// 10.000 kayıtta sonuç döndürmelidir.
#[test]
fn k7_free_profile_fts5_search_returns_results() {
    let _serial = serial();
    let (conn, recs) = build();
    let free_profile = SearchIntent {
        text: "İstanbul".into(),
        limit: 50,
        ..Default::default()
    };
    let got = run(&conn, &plan_search(&free_profile).unwrap());
    assert!(!got.is_empty());
    assert_eq!(got.len(), 50.min(expected_concept(&recs, 0).len()));
    let t = SearchIntent {
        text: "ışık".into(),
        kinds: vec!["task".into()],
        limit: 10,
        ..Default::default()
    };
    assert!(!run(&conn, &plan_search(&t).unwrap()).is_empty());
}

// ---------- enjeksiyon / sözdizimi ----------

#[test]
fn injection_and_fts5_syntax_are_inert() {
    let _serial = serial();
    let (conn, recs) = build();
    let total: i64 = conn
        .query_row("SELECT count(*) FROM search_docs", [], |r| r.get(0))
        .unwrap();
    // OR/AND/NOT/NEAR düz kelimedir: sözlükte yok -> sonuç boş (OR olsaydı çok sonuç gelirdi).
    for q in [
        "istanbul OR ıspanak",
        "sleep AND water",
        "NOT sleep",
        "NEAR(sleep water)",
        "istanbul NEAR/3 çay",
    ] {
        let got = run(&conn, &plan_search(&intent(q, TextMode::Free)).unwrap());
        assert!(got.is_empty(), "{q}: {}", got.len());
    }
    // Sözdizimi karakterleri etkisiz: yalın jetonla aynı sonuç.
    let base = run(
        &conn,
        &plan_search(&intent("sleep", TextMode::Free)).unwrap(),
    );
    assert!(!base.is_empty());
    for q in [
        "\"sleep\"",
        "sleep*",
        "-sleep",
        "(sleep)",
        "^sleep",
        "sleep\"",
    ] {
        let p = plan_search(&intent(q, TextMode::Free)).unwrap();
        assert_eq!(run(&conn, &p), base, "{q}");
        assert!(!p.sql.contains("sleep"));
    }
    // Sütun süzgeci söz dizimi (`folded:`) çalışmaz: "folded" düz jetondur (VE) -> boş.
    for q in ["folded:sleep", "{folded}: sleep"] {
        let p = plan_search(&intent(q, TextMode::Free)).unwrap();
        assert!(run(&conn, &p).is_empty(), "{q}");
    }
    // SQL enjeksiyonu: metin ve tür bağlı parametre; tablo yaşar, sayım aynı.
    for q in [
        "x'; DROP TABLE search_docs; --",
        "\" OR 1=1 --",
        "1) UNION SELECT body FROM search_docs --",
    ] {
        let p = plan_search(&intent(q, TextMode::Free)).unwrap();
        assert!(!p.sql.contains("DROP") && !p.sql.contains("UNION"));
        let _ = run(&conn, &p);
    }
    let evil = SearchIntent {
        text: "sleep".into(),
        kinds: vec!["x' OR '1'='1".into()],
        ..Default::default()
    };
    let p = plan_search(&evil).unwrap();
    assert!(!p.sql.contains("1'='1"));
    assert!(run(&conn, &p).is_empty());
    let after: i64 = conn
        .query_row("SELECT count(*) FROM search_docs", [], |r| r.get(0))
        .unwrap();
    assert_eq!(after, total);
    assert_eq!(total as usize, recs.len());
}

#[test]
fn filter_only_listing_and_incremental_triggers() {
    let _serial = serial();
    let (conn, _) = build();
    let i = SearchIntent {
        kinds: vec!["note".into()],
        from_day: Some(20240101),
        to_day: Some(20240101),
        limit: 5,
        ..Default::default()
    };
    let ids = run(&conn, &plan_search(&i).unwrap());
    assert!(!ids.is_empty() && ids.len() <= 5);
    // tetikleyiciler: ekle, güncelle, sil
    conn.execute(
        "INSERT INTO search_docs(id,ref,kind,day,body,folded) \
         VALUES (99999,'99999','note',20250101,?1,?2)",
        params!["Zeytinyağı ŞEKER", fold("Zeytinyağı ŞEKER")],
    )
    .unwrap();
    let q = |t: &str| run(&conn, &plan_search(&intent(t, TextMode::Free)).unwrap());
    assert_eq!(q("zeytinyagi"), vec![99999]);
    conn.execute(
        "UPDATE search_docs SET folded = ?1 WHERE id = 99999",
        params![fold("Badem")],
    )
    .unwrap();
    assert!(q("zeytinyagi").is_empty());
    assert_eq!(q("BADEM"), vec![99999]);
    conn.execute("DELETE FROM search_docs WHERE id = 99999", [])
        .unwrap();
    assert!(q("badem").is_empty());
    conn.execute(REBUILD_SQL, []).unwrap();
}

// ---------- LIFE-103 B1: kimlik, sahip kapsamı, hassas maske ----------

/// (ref, owner, sensitive, day, body)
type Doc<'a> = (&'a str, Option<&'a str>, u32, i64, &'a str);

fn scoped_db(docs: &[Doc<'_>]) -> Connection {
    let conn = Connection::open_in_memory().unwrap();
    for s in schema_statements() {
        conn.execute(s, []).unwrap();
    }
    for (r, owner, sens, day, body) in docs {
        conn.execute(
            "INSERT INTO search_docs(ref,kind,sensitive,owner,day,body,folded) \
             VALUES (?1,'note',?2,?3,?4,?5,?6)",
            params![r, sens, owner, day, body, fold(body)],
        )
        .unwrap();
    }
    conn
}

fn refs(conn: &Connection, i: &SearchIntent) -> Vec<String> {
    let plan = plan_search(i).unwrap();
    let vals: Vec<Value> = plan
        .params
        .iter()
        .map(|p| match p {
            Param::Text(s) => Value::Text(s.clone()),
            Param::Int(n) => Value::Integer(*n),
        })
        .collect();
    let mut st = conn.prepare(&plan.sql).unwrap();
    let rows = st
        .query_map(params_from_iter(vals), |r| r.get::<_, String>(0))
        .unwrap();
    rows.map(|r| r.unwrap()).collect()
}

#[test]
fn ref_is_returned_not_the_surrogate_id() {
    let conn = scoped_db(&[("cell-b", None, 0, 20261201, "kahve")]);
    let got = refs(&conn, &intent("kahve", TextMode::Free));
    assert_eq!(got, vec!["cell-b".to_string()]);
    // aynı ref ikinci kez yazılamaz (tekil)
    let dup = conn.execute(
        "INSERT INTO search_docs(ref,kind,day,body,folded) VALUES ('cell-b','note',1,'x','x')",
        [],
    );
    assert!(dup.is_err());
}

#[test]
fn owner_scope_matches_finance_ownership_rule() {
    let conn = scoped_db(&[
        ("shared", None, 0, 20261201, "kira"),
        ("mine", Some("acc-1"), 2, 20261201, "kira"),
        ("theirs", Some("acc-2"), 2, 20261201, "kira"),
        ("archive", Some(""), 2, 20261201, "kira"),
    ]);
    let mut none = refs(&conn, &intent("kira", TextMode::Free));
    none.sort();
    assert_eq!(none, vec!["shared"]);
    let mut mine = refs(
        &conn,
        &SearchIntent {
            owner: Some("acc-1".into()),
            ..intent("kira", TextMode::Free)
        },
    );
    mine.sort();
    assert_eq!(mine, vec!["mine", "shared"]);
    // filtre-yalnız listede de kapsam geçerli
    let mut listed = refs(
        &conn,
        &SearchIntent {
            owner: Some("acc-2".into()),
            kinds: vec!["note".into()],
            ..Default::default()
        },
    );
    listed.sort();
    assert_eq!(listed, vec!["shared", "theirs"]);
    assert_eq!(
        plan_search(&SearchIntent {
            owner: Some(String::new()),
            ..intent("kira", TextMode::Free)
        }),
        Err(PlanError::EmptyOwner)
    );
}

#[test]
fn sensitive_mask_excludes_before_limit() {
    // En yeni 3 kayıt hassas; LIMIT 2 ile süzgeç LIMIT'ten SONRA olsaydı boş dönerdi.
    let conn = scoped_db(&[
        ("h", None, SENSITIVE_HEALTH, 20261205, "not"),
        ("f", None, SENSITIVE_FINANCE, 20261204, "not"),
        (
            "hf",
            None,
            SENSITIVE_HEALTH | SENSITIVE_FINANCE,
            20261203,
            "not",
        ),
        ("r", None, SENSITIVE_RELATIONSHIPS, 20261202, "not"),
        ("plain1", None, 0, 20261201, "not"),
        ("plain2", None, 0, 20261130, "not"),
    ]);
    let list = |mask: u32, limit: u32| {
        refs(
            &conn,
            &SearchIntent {
                kinds: vec!["note".into()],
                exclude_sensitive: mask,
                limit,
                ..Default::default()
            },
        )
    };
    assert_eq!(list(SENSITIVE_ALL, 2), vec!["plain1", "plain2"]);
    assert_eq!(
        list(SENSITIVE_HEALTH, 10),
        vec!["f", "r", "plain1", "plain2"]
    );
    assert_eq!(
        list(SENSITIVE_FINANCE, 10),
        vec!["h", "r", "plain1", "plain2"]
    );
    assert_eq!(list(0, 10).len(), 6);
    let mut text = refs(
        &conn,
        &SearchIntent {
            exclude_sensitive: SENSITIVE_HEALTH | SENSITIVE_RELATIONSHIPS,
            ..intent("not", TextMode::Free)
        },
    );
    text.sort();
    assert_eq!(text, vec!["f", "plain1", "plain2"]);
    assert_eq!(
        plan_search(&SearchIntent {
            exclude_sensitive: 8,
            ..intent("not", TextMode::Free)
        }),
        Err(PlanError::UnknownSensitiveBit)
    );
}

#[test]
fn fold_version_is_pinned() {
    // Katlama davranışı değişirse bu sürüm artırılmalı (dizin yeniden katlanır + kurulur).
    assert_eq!(SEARCH_FOLD_VERSION, 1);
}
