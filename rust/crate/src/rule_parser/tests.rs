//! Birim testleri + derlem ölçümü (kesinlik/kapsama).
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use std::collections::BTreeMap;

use serde_json::Value;

use super::*;

fn today() -> LocalDate {
    LocalDate::new(2026, 12, 14).unwrap() // pazartesi
}

fn d(y: i32, m: u8, day: u8) -> LocalDate {
    LocalDate::new(y, m, day).unwrap()
}

fn p(s: &str, l: Lang) -> ParseResult {
    parse(s, l, today())
}

fn amt(minor: i64, currency: Currency) -> Field<Amount> {
    Field::Value(Amount { minor, currency })
}

fn qty(v: &str, unit: Unit) -> Field<Quantity> {
    let (i, f) = v.split_once('.').unwrap_or((v, ""));
    Field::Value(Quantity {
        value: Decimal::from_digits(i, f).unwrap(),
        unit,
    })
}

#[test]
fn turkish_lowercase_dotted_and_dotless_i() {
    assert_eq!(lower_tr("İSTANBUL"), "istanbul");
    assert_eq!(lower_tr("IŞIK"), "ışık");
    assert_eq!(lower_tr("DAKİKA KILO"), "dakika kılo");
    // std'nin yanlışı: I→i
    assert_ne!("KILO".to_lowercase(), lower_tr("KILO"));
}

#[test]
fn uppercase_turkish_units_parse() {
    assert_eq!(p("2 KİLO ELMA", Lang::Tr).quantity, qty("2", Unit::Kg));
    assert_eq!(
        p("45 DAKİKA YÜZDÜM", Lang::Tr).duration_seconds,
        Field::Value(2700)
    );
    assert_eq!(p("1 SAAT", Lang::Auto).duration_seconds, Field::Value(3600));
    assert_eq!(p("12 ARALIK", Lang::Tr).date, Field::Value(d(2026, 12, 12)));
}

#[test]
fn amount_tr_en() {
    assert_eq!(
        p("250 TL harcadım", Lang::Tr).amount,
        amt(25000, Currency::Try)
    );
    assert_eq!(p("₺75 kahve", Lang::Auto).amount, amt(7500, Currency::Try));
    assert_eq!(p("$12.50 lunch", Lang::En).amount, amt(1250, Currency::Usd));
    assert_eq!(p("20 euro", Lang::Auto).amount, amt(2000, Currency::Eur));
    assert_eq!(p("£120", Lang::En).amount, amt(12000, Currency::Gbp));
    assert_eq!(p("iki yüz TL", Lang::Tr).amount, amt(20000, Currency::Try));
    assert_eq!(
        p("two hundred fifty dollars", Lang::En).amount,
        amt(25000, Currency::Usd)
    );
    // olumsuz
    assert_eq!(p("5 numara ayakkabı", Lang::Tr).amount, Field::Absent);
    assert_eq!(p("I will try 5 times", Lang::En).amount, Field::Absent);
    assert_eq!(p("$1.2 million budget", Lang::En).amount, Field::Ambiguous);
    assert_eq!(p("50 TL/ay", Lang::Tr).amount, Field::Absent);
}

#[test]
fn decimal_separators() {
    assert_eq!(
        p("1.250,50 TL", Lang::Tr).amount,
        amt(125050, Currency::Try)
    );
    assert_eq!(
        p("1.250,50 TL", Lang::Auto).amount,
        amt(125050, Currency::Try)
    );
    assert_eq!(
        p("1,250.50 USD", Lang::En).amount,
        amt(125050, Currency::Usd)
    );
    assert_eq!(
        p("1,250.50 USD", Lang::Auto).amount,
        amt(125050, Currency::Usd)
    );
    assert_eq!(
        p("1.250.000 TL", Lang::Auto).amount,
        amt(125_000_000, Currency::Try)
    );
    assert_eq!(p("1.500 TL", Lang::Tr).amount, amt(150_000, Currency::Try));
    assert_eq!(p("1,500 USD", Lang::En).amount, amt(150_000, Currency::Usd));
    assert_eq!(p("2,5 kg", Lang::Tr).quantity, qty("2.5", Unit::Kg));
    assert_eq!(p("2.5 kg", Lang::En).quantity, qty("2.5", Unit::Kg));
    // dille çelişen biçim de belirsiz
    assert_eq!(p("1,250.50 TL", Lang::Tr).amount, Field::Ambiguous);
}

#[test]
fn ambiguity_cases() {
    assert_eq!(p("1.500 TL", Lang::Auto).amount, Field::Ambiguous);
    assert_eq!(p("1,500 dollars", Lang::Auto).amount, Field::Ambiguous);
    assert_eq!(p("10.000 adım", Lang::Auto).quantity, Field::Ambiguous);
    assert_eq!(p("20 dolar 30 euro", Lang::Auto).amount, Field::Ambiguous);
    assert_eq!(p("1-2 kg", Lang::Auto).quantity, Field::Ambiguous);
    assert_eq!(p("31 Şubat 2027", Lang::Tr).date, Field::Ambiguous);
    assert_eq!(p("03/04/2026", Lang::Auto).date, Field::Ambiguous);
    assert_eq!(p("03/04/2026", Lang::En).date, Field::Value(d(2026, 3, 4)));
    assert_eq!(p("03/04/2026", Lang::Tr).date, Field::Value(d(2026, 4, 3)));
    assert_eq!(
        p("12/25/2026", Lang::Auto).date,
        Field::Value(d(2026, 12, 25))
    );
    assert_eq!(p("Dec 12 and Dec 15", Lang::En).date, Field::Ambiguous);
}

#[test]
fn quantity_units() {
    assert_eq!(p("2 bardak su", Lang::Tr).quantity, qty("2", Unit::Glass));
    assert_eq!(p("three glasses", Lang::En).quantity, qty("3", Unit::Glass));
    assert_eq!(p("500 ml süt", Lang::Auto).quantity, qty("500", Unit::Ml));
    assert_eq!(p("750 kcal", Lang::Auto).quantity, qty("750", Unit::Kcal));
    assert_eq!(
        p("10.000 adım", Lang::Tr).quantity,
        qty("10000", Unit::Steps)
    );
    assert_eq!(p("8000 steps", Lang::En).quantity, qty("8000", Unit::Steps));
    assert_eq!(p("1,80 m", Lang::Tr).quantity, qty("1.8", Unit::M));
    // olumsuz
    assert_eq!(p("5 numara", Lang::Tr).quantity, Field::Absent);
    assert_eq!(p("version 2.1", Lang::En).quantity, Field::Absent);
    assert_eq!(p("a 5G network", Lang::En).quantity, Field::Absent);
    assert_eq!(p("3 m2 apartment", Lang::En).quantity, Field::Absent);
    assert_eq!(p("8 km/sa hız", Lang::Tr).quantity, Field::Absent);
    assert_eq!(p("2 grammar rules", Lang::En).quantity, Field::Absent);
    // "on" İngilizce edat
    assert_eq!(
        p("put it on glass table", Lang::Auto).quantity,
        Field::Absent
    );
    assert_eq!(p("on bardak su", Lang::Tr).quantity, qty("10", Unit::Glass));
}

#[test]
fn duration_forms() {
    let dur = |s: &str, l: Lang| p(s, l).duration_seconds;
    assert_eq!(dur("1 saat 20 dk yürüdüm", Lang::Tr), Field::Value(4800));
    assert_eq!(dur("1,5 saat", Lang::Tr), Field::Value(5400));
    assert_eq!(dur("90 min", Lang::En), Field::Value(5400));
    assert_eq!(dur("an hour and a half", Lang::En), Field::Value(5400));
    assert_eq!(dur("two and a half hours", Lang::En), Field::Value(9000));
    assert_eq!(dur("half an hour", Lang::En), Field::Value(1800));
    assert_eq!(dur("yarım saat", Lang::Tr), Field::Value(1800));
    assert_eq!(dur("bir buçuk saat", Lang::Tr), Field::Value(5400));
    assert_eq!(dur("iki saat", Lang::Tr), Field::Value(7200));
    assert_eq!(dur("two hours", Lang::En), Field::Value(7200));
    assert_eq!(dur("1 hour and 20 minutes", Lang::En), Field::Value(4800));
    assert_eq!(dur("1h 20min", Lang::En), Field::Value(4800));
    assert_eq!(dur("30 saniye", Lang::Tr), Field::Value(30));
    // olumsuz: göreli zaman, saat, oran
    assert_eq!(dur("3 saat önce", Lang::Tr), Field::Absent);
    assert_eq!(dur("10 hours ago", Lang::En), Field::Absent);
    assert_eq!(dur("Saat 5'te buluşalım", Lang::Tr), Field::Absent);
    assert_eq!(dur("meeting at 10:30", Lang::En), Field::Absent);
    assert_eq!(dur("5 min/day", Lang::En), Field::Absent);
}

#[test]
fn date_absolute() {
    let dt = |s: &str, l: Lang| p(s, l).date;
    assert_eq!(dt("12 Aralık", Lang::Tr), Field::Value(d(2026, 12, 12)));
    assert_eq!(
        dt("12 Aralık 2027", Lang::Tr),
        Field::Value(d(2027, 12, 12))
    );
    assert_eq!(dt("Dec 12", Lang::En), Field::Value(d(2026, 12, 12)));
    assert_eq!(
        dt("December 12, 2025", Lang::En),
        Field::Value(d(2025, 12, 12))
    );
    assert_eq!(
        dt("12th of December", Lang::En),
        Field::Value(d(2026, 12, 12))
    );
    assert_eq!(dt("12.12.2026", Lang::Auto), Field::Value(d(2026, 12, 12)));
    assert_eq!(dt("2026-12-12", Lang::Auto), Field::Value(d(2026, 12, 12)));
    assert_eq!(
        dt("23 Nisan 1920'de", Lang::Tr),
        Field::Value(d(1920, 4, 23))
    );
    // yıl sanılan tutar
    assert_eq!(
        dt("12 Aralık 2000 TL", Lang::Tr),
        Field::Value(d(2026, 12, 12))
    );
    // olumsuz
    assert_eq!(dt("Aralık ayı güzel", Lang::Tr), Field::Absent);
    assert_eq!(dt("version 2.1", Lang::En), Field::Absent);
    assert_eq!(dt("7/24 hizmet", Lang::Tr), Field::Absent);
}

#[test]
fn date_relative() {
    let dt = |s: &str, l: Lang| p(s, l).date;
    // bugün pazartesi 2026-12-14
    assert_eq!(dt("bugün", Lang::Tr), Field::Value(d(2026, 12, 14)));
    assert_eq!(dt("dün", Lang::Tr), Field::Value(d(2026, 12, 13)));
    assert_eq!(dt("YARIN", Lang::Tr), Field::Value(d(2026, 12, 15)));
    assert_eq!(dt("geçen salı", Lang::Tr), Field::Value(d(2026, 12, 8)));
    assert_eq!(
        dt("geçen pazartesi", Lang::Tr),
        Field::Value(d(2026, 12, 7))
    );
    assert_eq!(dt("last Tuesday", Lang::En), Field::Value(d(2026, 12, 8)));
    assert_eq!(dt("next Friday", Lang::En), Field::Value(d(2026, 12, 18)));
    assert_eq!(dt("3 gün önce", Lang::Tr), Field::Value(d(2026, 12, 11)));
    assert_eq!(dt("3 days ago", Lang::En), Field::Value(d(2026, 12, 11)));
    assert_eq!(dt("in 3 days", Lang::En), Field::Value(d(2026, 12, 17)));
    assert_eq!(dt("2 hafta sonra", Lang::Tr), Field::Value(d(2026, 12, 28)));
    assert_eq!(dt("yesterday", Lang::En), Field::Value(d(2026, 12, 13)));
    assert_eq!(dt("20 gün sonra", Lang::Tr), Field::Value(d(2027, 1, 3)));
    // olumsuz
    assert_eq!(dt("salı günü toplantı", Lang::Tr), Field::Absent);
    assert_eq!(dt("3 gün sürdü", Lang::Tr), Field::Absent);
    // saat okunmaz: aynı girdi farklı today ile farklı sonuç
    assert_eq!(
        parse("yarın", Lang::Tr, d(2027, 2, 28)).date,
        Field::Value(d(2027, 3, 1))
    );
}

#[test]
fn review_conditions() {
    let dur = |s: &str, l: Lang| p(s, l).duration_seconds;
    let amount = |s: &str, l: Lang| p(s, l).amount;
    // taşma: ayrıntı checked_add ile Ambiguous
    assert_eq!(
        dur("153722867280912930 minutes and a half", Lang::En),
        Field::Ambiguous
    );
    // göreli zaman süre değildir
    assert_eq!(dur("3 hours later", Lang::En), Field::Absent);
    assert_eq!(dur("3 hours from now", Lang::En), Field::Absent);
    assert_eq!(dur("3 saat sonra", Lang::Tr), Field::Absent);
    assert_eq!(dur("in 2 hours", Lang::En), Field::Ambiguous);
    assert_eq!(dur("2 saat içinde", Lang::Tr), Field::Ambiguous);
    // büyüklük ekleri
    for s in [
        "$5k",
        "$5M",
        "$5 thousand",
        "₺5 bin",
        "5 bin lira",
        "5 million dollars",
        "5 bin 250 TL",
        "Beş bin 250 TL",
    ] {
        assert_eq!(amount(s, Lang::Auto), Field::Ambiguous, "{s}");
    }
    assert_eq!(
        amount("yüz bin lira", Lang::Tr),
        amt(10_000_000, Currency::Try)
    );
    // eksi işaret, alt birim
    assert_eq!(amount("-250 TL", Lang::Auto), Field::Ambiguous);
    assert_eq!(
        amount("Yemek - 250 TL", Lang::Tr),
        amt(25000, Currency::Try)
    );
    assert_eq!(amount("5 dollars and 50 cents", Lang::En), Field::Ambiguous);
    assert_eq!(amount("5 TL 50 kuruş", Lang::Tr), Field::Ambiguous);
}

/// Codex P2 #1: eksi işaretli önek paralı tutar kesin değer olmaz.
#[test]
fn codex_p2_negative_prefix_currency() {
    for (s, l) in [
        ("-$250", Lang::En),
        ("- $250", Lang::En),
        ("-₺75", Lang::Auto),
        ("-USD 250", Lang::Auto),
        ("Spent -$250 today", Lang::En),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
    // ayraç tire ve eksi olmayanlar bozulmaz
    assert_eq!(
        p("Lunch - $250", Lang::En).amount,
        amt(25000, Currency::Usd)
    );
    assert_eq!(p("$250", Lang::En).amount, amt(25000, Currency::Usd));
    // para simgesinden sonra eksi: kesin değer yok
    assert_ne!(p("USD -250", Lang::Auto).amount, amt(25000, Currency::Usd));
    assert!(!matches!(p("USD -250", Lang::Auto).amount, Field::Value(_)));
}

/// Codex P2 #2: "and" ile bağlanan yazıyla sayılar.
#[test]
fn codex_p2_and_in_number_words() {
    assert_eq!(
        p("one hundred and fifty dollars", Lang::En).amount,
        amt(15000, Currency::Usd)
    );
    assert_eq!(
        p("a hundred and fifty dollars", Lang::En).amount,
        amt(15000, Currency::Usd)
    );
    assert_eq!(
        p("two hundred and fifty dollars", Lang::Auto).amount,
        amt(25000, Currency::Usd)
    );
    assert_eq!(
        p("one thousand and twenty steps", Lang::En).quantity,
        qty("1020", Unit::Steps)
    );
    // sayı and sayı: bölünüp parça değer üretilmez
    assert_eq!(
        p("five and fifty dollars", Lang::En).amount,
        Field::Ambiguous
    );
    assert_eq!(p("5 and 50 dollars", Lang::En).amount, Field::Ambiguous);
    // TR bozulmaz
    assert_eq!(
        p("yüz elli lira", Lang::Tr).amount,
        amt(15000, Currency::Try)
    );
    // "and a half" ve süre birleştirici bozulmaz
    assert_eq!(
        p("two and a half hours", Lang::En).duration_seconds,
        Field::Value(9000)
    );
    assert_eq!(
        p("1 hour and 15 minutes", Lang::En).duration_seconds,
        Field::Value(4500)
    );
}

/// Codex P2 #3: yazıyla alt birim eklenmiş bileşik tutar.
#[test]
fn codex_p2_written_subunit() {
    for (s, l) in [
        ("5 dollars and fifty cents", Lang::En),
        ("5 dollars fifty cents", Lang::En),
        ("$5 and fifty cents", Lang::En),
        ("5 dolar elli sent", Lang::Tr),
        ("5 lira elli kuruş", Lang::Tr),
        ("5 lira ve elli kuruş", Lang::Tr),
        ("5 dollars and 50 cents", Lang::En),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(p("5 dolar", Lang::Tr).amount, amt(500, Currency::Usd));
}

/// Codex P2 #5 (PR #528; bulgu tren #546'da, text.rs:60): baştaki sıfırı yazılmamış ondalık tam sayı okunmaz.
#[test]
fn codex_p2_leading_decimal_separator() {
    // Dilden bağımsız birim ve simgeler: her kipte belirsiz.
    for l in [Lang::En, Lang::Tr, Lang::Auto] {
        assert_eq!(p(".5 kg", l).quantity, Field::Ambiguous, ".5 kg {l:?}");
        assert_eq!(p("$.50", l).amount, Field::Ambiguous, "$.50 {l:?}");
        assert_eq!(p(",5 kg elma", l).quantity, Field::Ambiguous, ",5 kg {l:?}");
        assert_eq!(p(",50 TL", l).amount, Field::Ambiguous, ",50 TL {l:?}");
        assert_eq!(p("₺,50", l).amount, Field::Ambiguous, "₺,50 {l:?}");
    }
    // EN sözcükleri
    for l in [Lang::En, Lang::Auto] {
        assert_eq!(p(".50 dollars", l).amount, Field::Ambiguous, "{l:?}");
        assert_eq!(p("ran .5 km today", l).quantity, Field::Ambiguous, "{l:?}");
        assert_eq!(p(".5 hours", l).duration_seconds, Field::Ambiguous, "{l:?}");
    }
    // TR sözcükleri
    for l in [Lang::Tr, Lang::Auto] {
        assert_eq!(p(",50 lira", l).amount, Field::Ambiguous, "{l:?}");
        assert_eq!(
            p("bugün ,5 km yürüdüm", l).quantity,
            Field::Ambiguous,
            "{l:?}"
        );
        assert_eq!(
            p(",5 saat yürüdüm", l).duration_seconds,
            Field::Ambiguous,
            "{l:?}"
        );
        assert_eq!(
            p(".5 saat koştum", l).duration_seconds,
            Field::Ambiguous,
            "{l:?}"
        );
    }
    // sözcüğe/sayıya bitişik ayırıcı ayraçtır: değer kalır
    assert_eq!(
        p("1 saat,30 dk", Lang::Tr).duration_seconds,
        Field::Value(5400)
    );
    assert_eq!(
        p("2 hours,30 min", Lang::En).duration_seconds,
        Field::Value(9000)
    );
    assert_eq!(p("Elma,5 kg", Lang::Tr).quantity, qty("5", Unit::Kg));
    assert_eq!(p("Lunch.5 kg", Lang::En).quantity, qty("5", Unit::Kg));
    // ayırıcıdan sonra boşluk: ayrı sayı, değer kalır
    assert_eq!(p("Lunch. 5 kg", Lang::En).quantity, qty("5", Unit::Kg));
    assert_eq!(p("Elma, 5 kg", Lang::Tr).quantity, qty("5", Unit::Kg));
    // baştaki sıfır yazılınca değer
    assert_eq!(p("0.5 kg", Lang::En).quantity, qty("0.5", Unit::Kg));
    assert_eq!(p("0,5 kg", Lang::Tr).quantity, qty("0.5", Unit::Kg));
    assert_eq!(p("$0.50", Lang::En).amount, amt(50, Currency::Usd));
    assert_eq!(p("0,50 TL", Lang::Tr).amount, amt(50, Currency::Try));
}

/// Codex P2 #6 (PR #528; bulgu tren #555'te, scan.rs:327): eğik çizgili kesrin paydası ayrı sayı okunmaz.
#[test]
fn codex_p2_slash_fraction_tail() {
    for l in [Lang::En, Lang::Tr, Lang::Auto] {
        assert_eq!(p("1/2 kg", l).quantity, Field::Ambiguous, "1/2 kg {l:?}");
        assert_eq!(
            p("3 / 4 kg", l).quantity,
            Field::Ambiguous,
            "3 / 4 kg {l:?}"
        );
        assert_eq!(p("1/2 TL", l).amount, Field::Ambiguous, "1/2 TL {l:?}");
    }
    for l in [Lang::En, Lang::Auto] {
        assert_eq!(p("1/2 hour", l).duration_seconds, Field::Ambiguous, "{l:?}");
        assert_eq!(p("walked 1 1/2 km", l).quantity, Field::Ambiguous, "{l:?}");
    }
    for l in [Lang::Tr, Lang::Auto] {
        assert_eq!(
            p("1/2 saat yürüdüm", l).duration_seconds,
            Field::Ambiguous,
            "{l:?}"
        );
    }
    // birimden sonra gelen eğik çizgi oran (mevcut is_rate); tarih biçimi değişmez
    assert_eq!(p("5 kg/2 gün", Lang::Tr).quantity, Field::Absent);
    assert_eq!(p("elma 1/2 ve 2 kg", Lang::Tr).quantity, qty("2", Unit::Kg));
    assert_eq!(p("03/04/2026", Lang::En).date, Field::Value(d(2026, 3, 4)));
    assert_eq!(p("2 kg", Lang::En).quantity, qty("2", Unit::Kg));
}

/// Karşıt inceleme (TUR 19): birimsiz kuyruk, gün aralığı, tek karakterli kesir yanlış değer üretmez.
#[test]
fn adversarial_tail_range_fraction() {
    for (s, l) in [
        ("5 dolar 50", Lang::Tr),
        ("5 lira 50", Lang::Tr),
        ("$5 50", Lang::En),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(p("3 kilo 500", Lang::Tr).quantity, Field::Ambiguous);
    assert_eq!(p("3 kg 500", Lang::En).quantity, Field::Ambiguous);
    assert_eq!(p("1 saat 30", Lang::Tr).duration_seconds, Field::Ambiguous);
    assert_eq!(p("2 hours 15", Lang::En).duration_seconds, Field::Ambiguous);
    for (s, l) in [
        ("15-20 Aralık", Lang::Tr),
        ("15 - 20 Aralık", Lang::Tr),
        ("Aralık 15-20", Lang::Tr),
        ("December 15-20", Lang::En),
    ] {
        assert_eq!(p(s, l).date, Field::Ambiguous, "{s}");
    }
    for l in [Lang::En, Lang::Tr, Lang::Auto] {
        assert_eq!(p("2½ kg", l).quantity, Field::Ambiguous, "{l:?}");
        assert_eq!(p("½ kg", l).quantity, Field::Ambiguous, "{l:?}");
        assert_eq!(p("1⁄2 kg", l).quantity, Field::Ambiguous, "{l:?}");
    }
    assert_eq!(
        p("1½ saat 30 dk", Lang::Tr).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(p("½ hour", Lang::En).duration_seconds, Field::Ambiguous);
    for (s, l) in [
        ("10 bin adım", Lang::Tr),
        ("10K steps", Lang::En),
        ("2M kcal", Lang::En),
        ("10M adım", Lang::Auto),
    ] {
        assert_eq!(p(s, l).quantity, Field::Ambiguous, "{s}");
    }
    assert_eq!(p("1:30 saat", Lang::Tr).duration_seconds, Field::Ambiguous);
    assert_eq!(p("0:45 hours", Lang::En).duration_seconds, Field::Ambiguous);
    assert_eq!(p("5 m", Lang::En).quantity, qty("5", Unit::M));
    assert_eq!(p("5 M", Lang::En).quantity, Field::Ambiguous);
    assert_eq!(
        p("1 saat 30 koştum", Lang::Tr).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(p("2 km 300 yürüdüm", Lang::Tr).quantity, Field::Ambiguous);
    assert_eq!(p("5 dolar 50.", Lang::Tr).amount, Field::Ambiguous);
    assert_eq!(p("December 15th - 20th", Lang::En).date, Field::Ambiguous);
    assert_eq!(p("15th-20th December", Lang::En).date, Field::Ambiguous);
    // karşıt inceleme 2. tur: sayılan nesne, saat, numaralı satır, ayraç tire değer kalır
    assert_eq!(p("5 kg 3 elma", Lang::Tr).quantity, qty("5", Unit::Kg));
    assert_eq!(
        p("2 saat 3 tur", Lang::Tr).duration_seconds,
        Field::Value(7200)
    );
    assert_eq!(
        p("Ödedim 50 TL 2 kişi", Lang::Tr).amount,
        amt(5000, Currency::Try)
    );
    assert_eq!(p("5 km 3 kez", Lang::Tr).quantity, qty("5", Unit::Km));
    assert_eq!(
        p("Koştum 5 km 18:30'da", Lang::Tr).quantity,
        qty("5", Unit::Km)
    );
    assert_eq!(p("50 TL 14:30", Lang::Tr).amount, amt(5000, Currency::Try));
    assert_eq!(
        p("Gün 3: 5 km koştum", Lang::Tr).quantity,
        qty("5", Unit::Km)
    );
    assert_eq!(p("Hafta 2: 10 km", Lang::Tr).quantity, qty("10", Unit::Km));
    let r = p("Aralık 15 - 250 TL market", Lang::Tr);
    assert_eq!(r.date, Field::Value(d(2026, 12, 15)));
    assert_eq!(r.amount, amt(25000, Currency::Try));
    // ardından birim/para gelen sayı ayrı alandır; tam biçimler değer kalır
    assert_eq!(
        p("1 saat 30 dk", Lang::Tr).duration_seconds,
        Field::Value(5400)
    );
    assert_eq!(p("5 kg 3 saat", Lang::Tr).quantity, qty("5", Unit::Kg));
    assert_eq!(
        p("5 kg 3 saat", Lang::Tr).duration_seconds,
        Field::Value(10800)
    );
    assert_eq!(p("20 Aralık", Lang::Tr).date, Field::Value(d(2026, 12, 20)));
    assert_eq!(
        p("December 15", Lang::En).date,
        Field::Value(d(2026, 12, 15))
    );
}

/// Karşıt inceleme (TUR 20): boşluklu tire, kesme eki, "1h 30m", sözcüklü gün aralığı yanlış değer
/// üretmez; tutardan/süreden sonra gelen tarih ve gün ucundan sonra saat değer kalır.
#[test]
fn adversarial_round3_tail_joiners() {
    // boşluklu tire öbek sonudur; kesme eki kuyruğu bozmaz
    for s in [
        "Kahve 5 lira 50 - Starbucks",
        "5 lira 50'ye aldım",
        "5 lira 50 - 60 arası",
    ] {
        assert_eq!(p(s, Lang::Tr).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(
        p("2 saat 30 - spor", Lang::Tr).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(p("3 kg 500 - market", Lang::Tr).quantity, Field::Ambiguous);
    // bitişik tire aralıktır, kuyruk değildir (değişmedi)
    assert_eq!(
        p("5 lira 50-60 arası", Lang::Tr).amount,
        amt(500, Currency::Try)
    );
    // saatten sonra "m": metre mi dakika mı belli değil
    for (s, l) in [
        ("Ran 1h 30m", Lang::En),
        ("2 hours 30 m", Lang::En),
        ("1 saat 30 m", Lang::Tr),
    ] {
        let r = p(s, l);
        assert_eq!(r.duration_seconds, Field::Ambiguous, "{s}");
        assert_eq!(r.quantity, Field::Absent, "{s}");
    }
    assert_eq!(
        p("walked 1 hour, 300 m", Lang::En).quantity,
        qty("300", Unit::M)
    );
    // bağlaçtan sonra birimsiz kuyruk
    assert_eq!(
        p("2 hours and 30", Lang::En).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(
        p("1 saat ve 30", Lang::Tr).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(
        p("5 dk 30 koştum", Lang::Tr).duration_seconds,
        Field::Ambiguous
    );
    assert_eq!(
        p("2 hours and 30 minutes", Lang::En).duration_seconds,
        Field::Value(9000)
    );
    // ay adından önceki iki haneli sayı tarihtir, kuyruk değil
    let r = p("250 TL 15 Aralık", Lang::Tr);
    assert_eq!(r.amount, amt(25000, Currency::Try));
    assert_eq!(r.date, Field::Value(d(2026, 12, 15)));
    let r = p("Fatura 450 TL 12 Mart'ta", Lang::Tr);
    assert_eq!(r.amount, amt(45000, Currency::Try));
    assert_eq!(r.date, Field::Value(d(2026, 3, 12)));
    assert_eq!(p("$50 15 Dec", Lang::En).amount, amt(5000, Currency::Usd));
    let r = p("2 saat 20 Aralık", Lang::Tr);
    assert_eq!(r.duration_seconds, Field::Value(7200));
    assert_eq!(r.date, Field::Value(d(2026, 12, 20)));
    // sözcüklü gün aralığı
    for (s, l) in [
        ("15 to 20 December", Lang::En),
        ("Dec 15 to 20", Lang::En),
        ("Dec 15 and 16", Lang::En),
        ("December 15th through 20th", Lang::En),
        ("15 ve 20 Aralık", Lang::Tr),
        ("Aralık 15 ile 20", Lang::Tr),
    ] {
        assert_eq!(p(s, l).date, Field::Ambiguous, "{s}");
    }
    // gün ucundan sonra saat, birim ya da para gelirse ayraçtır
    let r = p("Aralık 15 - 18:30 toplantı", Lang::Tr);
    assert_eq!(r.date, Field::Value(d(2026, 12, 15)));
    let r = p("Aralık 15 - 25 TL", Lang::Tr);
    assert_eq!(r.date, Field::Value(d(2026, 12, 15)));
    assert_eq!(r.amount, amt(2500, Currency::Try));
    // karşıt inceleme 4. tur: "m" göreli zamanda metre okunmaz; bağlaçlı kuyruk tutar ve miktarda da
    for (s, l) in [("Ran 1h 30m ago", Lang::En), ("1 saat 30 m önce", Lang::Tr)] {
        let r = p(s, l);
        assert_eq!(r.quantity, Field::Absent, "{s}");
        assert_eq!(r.duration_seconds, Field::Ambiguous, "{s}");
    }
    for (s, l) in [
        ("Ran 2 hours and 30 m", Lang::En),
        ("1h, 30m", Lang::En),
        ("1 saat ve 30 m", Lang::Tr),
    ] {
        let r = p(s, l);
        assert_eq!(r.duration_seconds, Field::Ambiguous, "{s}");
        assert_eq!(r.quantity, Field::Absent, "{s}");
    }
    let r = p("1 saat 500 metre yürüdüm", Lang::Tr);
    assert_eq!(r.duration_seconds, Field::Value(3600));
    assert_eq!(r.quantity, qty("500", Unit::M));
    assert_eq!(p("5 dollars and 50", Lang::En).amount, Field::Ambiguous);
    assert_eq!(p("$5 and 50", Lang::En).amount, Field::Ambiguous);
    assert_eq!(p("5 lira ve 50", Lang::Tr).amount, Field::Ambiguous);
    assert_eq!(p("3 kg ve 500", Lang::Tr).quantity, Field::Ambiguous);
    assert_eq!(
        p("5 dollars and 50 cents", Lang::En).amount,
        Field::Ambiguous
    );
    assert_eq!(p("3 kg ve 2 elma", Lang::Tr).quantity, qty("3", Unit::Kg));
    // üç haneli kuyruk ay adıyla gün sayılmaz
    assert_eq!(p("3 kg 500 Mart", Lang::Tr).quantity, Field::Ambiguous);
    for l in [Lang::Tr, Lang::Auto] {
        assert_eq!(
            p("5 lira 50 - Starbucks", l).amount,
            Field::Ambiguous,
            "{l:?}"
        );
        let r = p("250 TL 15 Aralık", l);
        assert_eq!(r.amount, amt(25000, Currency::Try), "{l:?}");
    }
    // (süre burada önceden de belirsiz: "<sayı> and <sayı>" bileşik sayı olabilir)
    let r = p("Dec 15 and 2 hours", Lang::En);
    assert_eq!(r.date, Field::Value(d(2026, 12, 15)));
}

/// Codex P2 #4: EN birimlerde yalnız çekimler ("" ve "s"); kelime başı eşleşmesi yok.
#[test]
fn codex_p2_en_unit_suffixes() {
    for s in [
        "a secondary task",
        "2 secondary tasks",
        "an hourly rate",
        "2 hourly checks",
        "a minuteman",
        "3 minutely",
    ] {
        assert_eq!(p(s, Lang::En).duration_seconds, Field::Absent, "{s}");
        assert_eq!(p(s, Lang::Auto).duration_seconds, Field::Absent, "{s}");
    }
    assert_eq!(p("5 metered parking", Lang::En).quantity, Field::Absent);
    assert_eq!(p("a second", Lang::En).duration_seconds, Field::Value(1));
    assert_eq!(p("5 seconds", Lang::En).duration_seconds, Field::Value(5));
    assert_eq!(p("an hour", Lang::En).duration_seconds, Field::Value(3600));
    assert_eq!(p("2 hours", Lang::En).duration_seconds, Field::Value(7200));
    assert_eq!(p("3 minutes", Lang::En).duration_seconds, Field::Value(180));
    assert_eq!(p("three glasses", Lang::En).quantity, qty("3", Unit::Glass));
    assert_eq!(p("2 meters", Lang::En).quantity, qty("2", Unit::M));
    assert_eq!(p("3 kilometres", Lang::En).quantity, qty("3", Unit::Km));
    // TR ekleri eskisi gibi
    assert_eq!(
        p("5 saatte", Lang::Tr).duration_seconds,
        Field::Value(18000)
    );
    assert_eq!(
        p("20 dakikada", Lang::Tr).duration_seconds,
        Field::Value(1200)
    );
    assert_eq!(
        p("3 saniyede", Lang::Auto).duration_seconds,
        Field::Value(3)
    );
    assert_eq!(p("2 bardakta", Lang::Tr).quantity, qty("2", Unit::Glass));
}

/// İnceleme koşulu 1: virgül ve & ile ayrılmış alt birim.
#[test]
fn review2_separated_subunit() {
    for (s, l) in [
        ("5 dollars, 50 cents", Lang::En),
        ("$5, fifty cents", Lang::En),
        ("5 TL, 50 kuruş", Lang::Tr),
        ("5 dollars & 50 cents", Lang::En),
        ("5 dollars, and 50 cents", Lang::En),
        ("5 lira, elli kuruş", Lang::Tr),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
}

/// İnceleme koşulları 2, 3, 4: sırasız/bitişik sayı sözcükleri ve doyma.
#[test]
fn review2_adjacent_number_words() {
    for (s, l) in [
        ("five fifty dollars", Lang::En),
        ("two fifty dollars", Lang::En),
        ("ten five dollars", Lang::En),
        ("one hundred and five hundred dollars", Lang::En),
        ("one thousand thousand dollars", Lang::En),
        ("beş elli lira", Lang::Tr),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(
        p("ten thousand thousand thousand steps", Lang::En).quantity,
        Field::Ambiguous
    );
    // geçerli bileşikler korunur
    for (s, l, minor, cur) in [
        ("twenty five dollars", Lang::En, 2500, Currency::Usd),
        ("twenty-five dollars", Lang::En, 2500, Currency::Usd),
        ("yirmi beş lira", Lang::Tr, 2500, Currency::Try),
        ("on beş lira", Lang::Tr, 1500, Currency::Try),
        ("yüz elli lira", Lang::Tr, 15000, Currency::Try),
        ("eleven hundred dollars", Lang::En, 110_000, Currency::Usd),
        (
            "two thousand and five dollars",
            Lang::En,
            200_500,
            Currency::Usd,
        ),
        (
            "five thousand five hundred dollars",
            Lang::En,
            550_000,
            Currency::Usd,
        ),
        (
            "one hundred and five thousand dollars",
            Lang::En,
            10_500_000,
            Currency::Usd,
        ),
    ] {
        assert_eq!(p(s, l).amount, amt(minor, cur), "{s}");
    }
}

/// İnceleme koşulu 5: "minus"/"eksi" sözcüğü ve satır başı tire.
#[test]
fn review2_minus_words() {
    for (s, l) in [
        ("minus 250 dollars", Lang::En),
        ("minus $250", Lang::En),
        ("eksi 250 lira", Lang::Tr),
        ("eksi iki yüz lira", Lang::Tr),
        ("- 250 TL", Lang::Tr),
    ] {
        assert_eq!(p(s, l).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(
        p("Yemek - 250 TL", Lang::Tr).amount,
        amt(25000, Currency::Try)
    );
}

/// İnceleme tur 3, madde 1: Auto kipinde EN edat "on" TR "on" (10) sayılmaz.
#[test]
fn review3_auto_on_preposition() {
    assert_eq!(
        p("Spent it on two hundred dollars", Lang::Auto).amount,
        Field::Ambiguous
    );
    assert_eq!(p("on five dollars", Lang::Auto).amount, Field::Ambiguous);
    assert_eq!(
        p("on two hours", Lang::Auto).duration_seconds,
        Field::Ambiguous
    );
    // TR bozulmaz
    assert_eq!(
        p("on beş lira", Lang::Auto).amount,
        amt(1500, Currency::Try)
    );
    assert_eq!(
        p("on iki saat", Lang::Auto).duration_seconds,
        Field::Value(43_200)
    );
    assert_eq!(p("on beş lira", Lang::Tr).amount, amt(1500, Currency::Try));
    assert_eq!(
        p("on iki saat", Lang::Tr).duration_seconds,
        Field::Value(43_200)
    );
    assert_eq!(p("on beş euro", Lang::Tr).amount, amt(1500, Currency::Eur));
    assert_eq!(p("on beş euro", Lang::Auto).amount, Field::Ambiguous);
}

/// İnceleme tur 3, madde 2 ve 4: aynı grupta ikinci yüz; yazılı sayıyı izleyen rakam.
#[test]
fn review3_repeated_hundred_and_trailing_digit() {
    for s in [
        "one hundred five hundred dollars",
        "two hundred five hundred dollars",
        "fifty 5 dollars",
    ] {
        assert_eq!(p(s, Lang::En).amount, Field::Ambiguous, "{s}");
    }
    assert_eq!(
        p("two hundred thousand five hundred dollars", Lang::En).amount,
        amt(20_050_000, Currency::Usd)
    );
}

#[test]
fn non_field_numbers() {
    for s in [
        "Chapter 3 was long",
        "Top 10 songs",
        "Room 5 is booked",
        "Windows 11 update",
        "5 yıldızlı otel",
        "Telefon 0532 123 45 67",
        "Takım 3-1 kazandı",
    ] {
        let r = p(s, Lang::Auto);
        assert_eq!(r.amount, Field::Absent, "{s}");
        assert_eq!(r.quantity, Field::Absent, "{s}");
        assert_eq!(r.duration_seconds, Field::Absent, "{s}");
        assert_eq!(r.date, Field::Absent, "{s}");
    }
}

#[test]
fn decimal_display_and_calendar() {
    assert_eq!(Decimal::from_digits("0", "50").unwrap().to_string(), "0.5");
    assert_eq!(Decimal::from_digits("10", "000").unwrap().to_string(), "10");
    assert_eq!(Decimal::from_digits("0", "05").unwrap().to_string(), "0.05");
    assert!(LocalDate::new(2027, 2, 29).is_none());
    assert!(LocalDate::new(2028, 2, 29).is_some());
    assert_eq!(d(2026, 12, 14).weekday(), 1);
    assert_eq!(d(2026, 12, 31).add_days(1), d(2027, 1, 1));
}

// ---------------- derlem ----------------

const CORPUS: &str = include_str!("../../tests/fixtures/rule_parser_corpus.json");

fn lang_of(s: &str) -> Lang {
    match s {
        "tr" => Lang::Tr,
        "en" => Lang::En,
        _ => Lang::Auto,
    }
}

const FIELDS: [&str; 4] = ["amount", "quantity", "duration", "date"];

fn render(r: &ParseResult, field: &str) -> Field<String> {
    fn map<T>(f: &Field<T>, g: impl Fn(&T) -> String) -> Field<String> {
        match f {
            Field::Absent => Field::Absent,
            Field::Ambiguous => Field::Ambiguous,
            Field::Value(v) => Field::Value(g(v)),
        }
    }
    match field {
        "amount" => map(&r.amount, |a| format!("{} {}", a.minor, a.currency.code())),
        "quantity" => map(&r.quantity, |q| {
            format!("{} {}", q.value, q.unit.canonical())
        }),
        "duration" => map(&r.duration_seconds, |s| s.to_string()),
        _ => map(&r.date, |x| x.to_string()),
    }
}

#[derive(Default, Clone, Copy)]
struct Tally {
    produced: u32,
    correct: u32,
    expected: u32,
}

fn pct(a: u32, b: u32) -> f64 {
    if b == 0 {
        1.0
    } else {
        f64::from(a) / f64::from(b)
    }
}

#[test]
fn corpus_precision_and_coverage() {
    let corpus: Value = serde_json::from_str(CORPUS).unwrap();
    let cases = corpus.as_array().unwrap();
    assert!(cases.len() >= 200, "derlem en az 200 cümle olmalı");

    let mut by_lang: BTreeMap<String, Tally> = BTreeMap::new();
    let mut by_field: BTreeMap<String, Tally> = BTreeMap::new();
    let mut total = Tally::default();
    let (mut n_amb_expected, mut amb_hit) = (0u32, 0u32);
    let mut failures: Vec<String> = Vec::new();
    let mut lang_counts: BTreeMap<String, u32> = BTreeMap::new();

    for c in cases {
        let text = c["text"].as_str().unwrap();
        let sentence_lang = c["lang"].as_str().unwrap();
        let mode = c.get("mode").and_then(Value::as_str).unwrap_or("auto");
        *lang_counts.entry(sentence_lang.to_string()).or_default() += 1;
        let r = parse(text, lang_of(mode), today());
        let amb: Vec<&str> = c
            .get("ambiguous")
            .and_then(Value::as_array)
            .map(|a| a.iter().map(|v| v.as_str().unwrap()).collect())
            .unwrap_or_default();
        for f in FIELDS {
            let expected: Option<String> = c.get(f).map(|v| match v {
                Value::String(s) => s.clone(),
                other => other.to_string(),
            });
            let got = render(&r, f);
            let is_amb_expected = amb.contains(&f);
            let mut t = Tally::default();
            if expected.is_some() {
                t.expected = 1;
            }
            if is_amb_expected {
                n_amb_expected += 1;
                if got == Field::Ambiguous {
                    amb_hit += 1;
                }
            }
            if let Field::Value(v) = &got {
                t.produced = 1;
                if expected.as_deref() == Some(v.as_str()) {
                    t.correct = 1;
                } else {
                    failures.push(format!("[{sentence_lang}/{mode}] {text:?} {f}: beklenen {expected:?}, üretilen {v}"));
                }
            } else if expected.is_some() {
                failures.push(format!("[{sentence_lang}/{mode}] {text:?} {f}: beklenen {expected:?}, {got:?} (kapsama kaçağı)"));
            } else if is_amb_expected && got != Field::Ambiguous {
                failures.push(format!(
                    "[{sentence_lang}/{mode}] {text:?} {f}: belirsiz beklenirdi, {got:?}"
                ));
            }
            for tally in [
                &mut total,
                by_lang.entry(sentence_lang.to_string()).or_default(),
                by_field.entry(f.to_string()).or_default(),
            ] {
                tally.produced += t.produced;
                tally.correct += t.correct;
                tally.expected += t.expected;
            }
        }
    }

    println!("--- derlem raporu ---");
    println!("cümle dağılımı: {lang_counts:?}");
    println!(
        "TOPLAM  kesinlik {:.4} ({}/{})  kapsama {:.4} ({}/{})",
        pct(total.correct, total.produced),
        total.correct,
        total.produced,
        pct(total.correct, total.expected),
        total.correct,
        total.expected
    );
    for (k, t) in &by_lang {
        println!(
            "dil {k:<3} kesinlik {:.4} ({}/{})  kapsama {:.4} ({}/{})",
            pct(t.correct, t.produced),
            t.correct,
            t.produced,
            pct(t.correct, t.expected),
            t.correct,
            t.expected
        );
    }
    for (k, t) in &by_field {
        println!(
            "alan {k:<9} kesinlik {:.4} ({}/{})  kapsama {:.4} ({}/{})",
            pct(t.correct, t.produced),
            t.correct,
            t.produced,
            pct(t.correct, t.expected),
            t.correct,
            t.expected
        );
    }
    println!("belirsiz beklenen {n_amb_expected}, doğru belirsiz {amb_hit}");
    for f in &failures {
        println!("SAPMA {f}");
    }

    println!("toplam cümle {}", cases.len());
    // Belirsiz beklenen alanda Absent ya da Value çıkması da hatadır.
    assert_eq!(
        amb_hit, n_amb_expected,
        "belirsiz beklenen alanların hepsi Ambiguous olmalı"
    );
    assert!(lang_counts.get("tr").copied().unwrap_or(0) >= 100);
    assert!(lang_counts.get("en").copied().unwrap_or(0) >= 100);
    assert!(
        pct(total.correct, total.produced) >= 0.98,
        "kesinlik < 0.98"
    );
    assert!(
        pct(total.correct, total.expected) >= COVERAGE_FLOOR,
        "kapsama tabanın altına düştü"
    );
}

/// Ölçülen kapsamanın biraz altı (gerilemeyi kilitler).
const COVERAGE_FLOOR: f64 = 0.99;
