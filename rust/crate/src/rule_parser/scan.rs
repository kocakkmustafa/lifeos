//! Jeton dizisi üzerinde alan tarayıcıları. Kural: emin değilsek `Cand::Amb`.

use super::number::{numword, parse_number, Num, NumWord};
use super::tables::{currency_symbol, lookup_month, lookup_unit, lookup_weekday, Tag, UnitKind};
use super::text::{Kind, Tok};
use super::types::{Amount, Currency, Decimal, Lang, LocalDate, Quantity, Unit};

pub(super) enum Cand<T> {
    V(T),
    Amb,
}

enum Nv {
    D(Decimal),
    Amb,
}

pub(super) struct Ctx<'a> {
    toks: &'a [Tok],
    used: Vec<bool>,
    lang: Lang,
}

fn is_magnitude_word(w: &str) -> bool {
    matches!(
        w,
        "k" | "bn"
            | "mn"
            | "million"
            | "billion"
            | "trillion"
            | "thousand"
            | "bin"
            | "milyon"
            | "milyar"
    )
}

/// Tek karakterli kesir ("½", "¾"): ayrıştırıcı kesir okumaz; değeri belirsiz sayılır.
fn is_vulgar_fraction(c: char) -> bool {
    matches!(
        c,
        '½' | '⅓'
            | '⅔'
            | '¼'
            | '¾'
            | '⅕'
            | '⅖'
            | '⅗'
            | '⅘'
            | '⅙'
            | '⅚'
            | '⅐'
            | '⅛'
            | '⅜'
            | '⅝'
            | '⅞'
            | '⅑'
            | '⅒'
    )
}

fn digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

fn small(s: &str, max_len: usize) -> Option<u8> {
    if digits(s) && s.len() <= max_len {
        s.parse().ok()
    } else {
        None
    }
}

fn year4(s: &str) -> Option<i32> {
    if digits(s) && s.len() == 4 {
        s.parse().ok()
    } else {
        None
    }
}

fn date_cand(y: i32, m: u8, d: u8) -> Cand<LocalDate> {
    LocalDate::new(y, m, d).map_or(Cand::Amb, Cand::V)
}

impl<'a> Ctx<'a> {
    pub(super) fn new(toks: &'a [Tok], lang: Lang) -> Self {
        Self {
            toks,
            used: vec![false; toks.len()],
            lang,
        }
    }

    fn tr(&self) -> bool {
        self.lang != Lang::En
    }

    fn en(&self) -> bool {
        self.lang != Lang::Tr
    }

    fn free(&self, i: usize) -> bool {
        self.used.get(i).is_some_and(|u| !*u)
    }

    fn mark(&mut self, from: usize, len: usize) {
        for k in from..from + len {
            if let Some(u) = self.used.get_mut(k) {
                *u = true;
            }
        }
    }

    fn word(&self, i: usize) -> Option<&str> {
        if !self.free(i) {
            return None;
        }
        match self.toks.get(i).map(|t| &t.kind) {
            Some(Kind::Word(w)) => Some(w.as_str()),
            _ => None,
        }
    }

    fn word_is(&self, i: usize, w: &str) -> bool {
        self.word(i) == Some(w)
    }

    fn raw(&self, i: usize) -> Option<&str> {
        if self.free(i) {
            self.toks.get(i).map(|t| t.raw.as_str())
        } else {
            None
        }
    }

    fn numraw(&self, i: usize) -> Option<&str> {
        if !self.free(i) {
            return None;
        }
        match self.toks.get(i).map(|t| &t.kind) {
            Some(Kind::Num(s)) => Some(s.as_str()),
            _ => None,
        }
    }

    fn sym(&self, i: usize) -> Option<char> {
        if !self.free(i) {
            return None;
        }
        match self.toks.get(i).map(|t| &t.kind) {
            Some(Kind::Sym(c)) => Some(*c),
            _ => None,
        }
    }

    fn unit_at(&self, i: usize) -> Option<(UnitKind, Tag)> {
        lookup_unit(self.word(i)?, self.raw(i)?, self.lang)
    }

    /// Para simgesi ya da para sözcüğü.
    fn currency_at(&self, i: usize) -> Option<(Currency, Option<Tag>)> {
        if let Some(c) = self.sym(i).and_then(currency_symbol) {
            return Some((c, None));
        }
        match self.unit_at(i)? {
            (UnitKind::Cur(c), tag) => Some((c, Some(tag))),
            _ => None,
        }
    }

    /// `on` (TR 10) İngilizce edat ile karışmasın: yalnız TR kipinde ya da TR'ye özgü birimle.
    fn on_ok(&self, single_on: bool, tag: Option<Tag>) -> bool {
        !single_on || self.lang == Lang::Tr || (self.lang == Lang::Auto && tag == Some(Tag::Tr))
    }

    /// Birimden sonra `/` gelirse oran (km/sa, TL/ay): alan sayılmaz.
    fn is_rate(&self, end: usize) -> bool {
        self.sym(end) == Some('/')
    }

    /// EN sıra eki ("15th"): varsa atlanmış konum.
    fn is_ordinal_suffix(&self, k: usize) -> bool {
        self.en() && matches!(self.word(k), Some("st" | "nd" | "rd" | "th"))
    }

    /// Gün aralığı bağlacı: tire ya da sözcük ("15 to 20", "Dec 15 and 16", "15 ve 20 Aralık").
    fn range_joiner(&self, j: usize) -> bool {
        self.sym(j) == Some('-')
            || (self.en()
                && matches!(
                    self.word(j),
                    Some("to" | "and" | "through" | "thru" | "until" | "till")
                ))
            || (self.tr() && matches!(self.word(j), Some("ve" | "ile")))
    }

    /// `i` jetonundan önce "<gün>[th] -" var mı ("15-20 Aralık", "15th-20th December",
    /// "15 to 20 December"): aralığın ikinci ucu.
    fn range_before(&self, i: usize) -> bool {
        let Some(dash) = i.checked_sub(1) else {
            return false;
        };
        if !self.range_joiner(dash) {
            return false;
        }
        let Some(mut p) = dash.checked_sub(1) else {
            return false;
        };
        if self.is_ordinal_suffix(p) {
            let Some(q) = p.checked_sub(1) else {
                return false;
            };
            p = q;
        }
        self.numraw(p).and_then(|r| small(r, 2)).is_some()
    }

    /// Birimden sonra birimsiz rakam ("5 dolar 50", "1 saat 30", "3 kilo 500"): alt birimi
    /// yazılmamış kuyruk; atılırsa değer yanlış olur. Kuyruk sayılır: cümle/öbek sonundaysa
    /// ya da alt birim biçimindeyse (`sub_len` hane: kuruş/sent 2, dakika/saniye 2, gram/metre 3).
    /// Ardından birim, para, büyüklük, ay adı ("250 TL 15 Aralık"), başka sözcükle sayılan nesne
    /// ("5 kg 3 elma") ya da saat biçimi ("5 km 18:30") gelen sayı kuyruk değildir. Bitişik tire
    /// ("50-60") aralıktır; boşluklu tire ("5 lira 50 - Starbucks") öbek sonudur. Kesme işareti
    /// ("5 lira 50'ye") sayının ekidir, kuyruğu bozmaz.
    fn bare_tail(&self, k: usize, sub_len: Option<usize>) -> bool {
        let Some(raw) = self.numraw(k) else {
            return false;
        };
        let glued_dash =
            self.sym(k + 1) == Some('-') && self.toks.get(k + 1).is_some_and(|t| t.glued);
        if !digits(raw)
            || self.unit_at(k + 1).is_some()
            || self.currency_at(k + 1).is_some()
            || self.magnitude_at(k + 1)
            || (raw.len() <= 2
                && self
                    .word(k + 1)
                    .is_some_and(|w| lookup_month(w, self.lang).is_some()))
            || glued_dash
            || matches!(self.sym(k + 1), Some(':' | '/'))
        {
            return false;
        }
        let at_end = match self.toks.get(k + 1) {
            None => true,
            Some(t) => matches!(
                t.kind,
                Kind::Sym(c) if matches!(c, '.' | ',' | '!' | '?' | ';' | ')' | '-')
            ),
        };
        at_end || sub_len == Some(raw.len())
    }

    /// Kuyruk doğrudan ("5 dolar 50") ya da bağlaçla ("5 dollars and 50", "1 saat ve 30") gelebilir.
    /// Dönüş: kuyruk varsa tüketilen jeton sayısı (1 ya da 2).
    fn joined_tail(&self, k: usize, sub_len: Option<usize>) -> Option<usize> {
        let joiner = (self.en() && self.word_is(k, "and")) || (self.tr() && self.word_is(k, "ve"));
        if joiner && self.bare_tail(k + 1, sub_len) {
            Some(2)
        } else if self.bare_tail(k, sub_len) {
            Some(1)
        } else {
            None
        }
    }

    fn half_suffix(&self, j: usize) -> Option<usize> {
        if self.tr() && self.word_is(j, "bucuk") {
            Some(j + 1)
        } else if self.en()
            && self.word_is(j, "and")
            && self.word_is(j + 1, "a")
            && self.word_is(j + 2, "half")
        {
            Some(j + 3)
        } else {
            None
        }
    }

    /// Yazıyla sayı: (değer, sonraki jeton, tek "on" mu, belirsiz mi). Belirsiz: bitişik küçük sayılar
    /// ("five fifty"), yinelenen büyüklük ("thousand thousand"), "and"den sonra yüz, taşma.
    fn numwords(&self, i: usize) -> Option<(u32, usize, bool, bool)> {
        let mut total = 0u32;
        let mut cur = 0u32;
        let mut j = i;
        let mut amb = false;
        let mut prev: Option<NumWord> = None;
        let mut after_and = false;
        // Aynı bin grubunda ikinci "hundred" ("one hundred five hundred") belirsiz.
        let mut hundred_seen = false;
        while let Some(nw) = self.word(j).and_then(|w| numword(w, self.lang)) {
            // Geçerli geçişler: (yirmi|otuz…|on) + (1..9); yüz yalnız başta ya da birimden sonra.
            let ok = match (prev, nw) {
                (None, _) => true,
                (Some(NumWord::Tens(t)), NumWord::Unit(u)) => (t == 10 || t >= 20) && u < 10,
                (
                    Some(NumWord::Unit(_) | NumWord::Tens(_)),
                    NumWord::Unit(_) | NumWord::Tens(_),
                ) => false,
                (Some(NumWord::Unit(_)), NumWord::Hundred) => !after_and && !hundred_seen,
                (Some(_), NumWord::Hundred) => false,
                (Some(NumWord::Thousand), NumWord::Thousand) => false,
                (Some(_), NumWord::Thousand) => total == 0,
                (Some(NumWord::Hundred | NumWord::Thousand), _) => true,
            };
            amb |= !ok;
            let next = match nw {
                NumWord::Unit(v) | NumWord::Tens(v) => cur.checked_add(v),
                NumWord::Hundred => cur.max(1).checked_mul(100),
                NumWord::Thousand => {
                    let part = cur.max(1).checked_mul(1000);
                    match part.and_then(|x| total.checked_add(x)) {
                        Some(t) => {
                            total = t;
                            Some(0)
                        }
                        None => None,
                    }
                }
            };
            match next {
                Some(c) => cur = c,
                None => amb = true,
            }
            match nw {
                NumWord::Hundred => hundred_seen = true,
                NumWord::Thousand => hundred_seen = false,
                _ => {}
            }
            prev = Some(nw);
            j += 1;
            let tens_then_hyphen_unit = matches!(nw, NumWord::Tens(_))
                && self.sym(j) == Some('-')
                && self
                    .word(j + 1)
                    .and_then(|w| numword(w, self.lang))
                    .is_some_and(|n| matches!(n, NumWord::Unit(_)));
            if tens_then_hyphen_unit {
                j += 1;
            }
            // "one hundred and fifty", "one thousand and twenty": yüz/bin'den sonra "and" bağlar.
            let and_joins = self.en()
                && matches!(nw, NumWord::Hundred | NumWord::Thousand)
                && self.word_is(j, "and")
                && self
                    .word(j + 1)
                    .and_then(|w| numword(w, self.lang))
                    .is_some_and(|n| matches!(n, NumWord::Unit(_) | NumWord::Tens(_)));
            if and_joins {
                j += 1;
                after_and = true;
            }
        }
        if j == i {
            return None;
        }
        // "on" ile başlayan dizi (tek ya da "on beş"): Auto'da EN edat olabilir, TR birimi ister (`on_ok`).
        let single_on = self.word_is(i, "on");
        // "fifty 5 dollars": yazılı sayıyı hemen izleyen rakam.
        let trailing_digits = self.numraw(j).is_some();
        let sum = total.checked_add(cur);
        Some((
            sum.unwrap_or(0),
            j,
            single_on,
            amb || sum.is_none() || trailing_digits,
        ))
    }

    /// Önünde "minus"/"eksi" sözcüğü var mı (eksi tutar/miktar desteklenmez).
    fn minus_word_before(&self, i: usize) -> bool {
        i.checked_sub(1)
            .and_then(|p| self.toks.get(p))
            .is_some_and(|t| match &t.kind {
                Kind::Word(w) => (self.en() && w == "minus") || (self.tr() && w == "eksi"),
                _ => false,
            })
    }

    /// Sayı (rakamla ya da yazıyla) → (değer, sonraki jeton, tek "on" mu).
    fn num_at(&self, i: usize) -> Option<(Nv, usize, bool)> {
        // "½ saat", "2½ kg": tek karakterli kesir okunmaz → belirsiz (kesir yok sayılırsa değer yanlış olur).
        let frac = |k: usize| self.sym(k).is_some_and(is_vulgar_fraction);
        if frac(i) {
            return Some((Nv::Amb, i + 1, false));
        }
        if self.numraw(i).is_some() && frac(i + 1) {
            return Some((Nv::Amb, i + 2, false));
        }
        // ".5 kg", "$.50", ",5 saat": baştaki sıfırı yazılmamış ondalık. Ayırıcının anlamı dile
        // göre değişir (TR'de `.` binlik), tam sayı gibi okumak büyüklüğü bozar → belirsiz.
        // Ayırıcı sözcüğe/sayıya bitişikse ("1 saat,30 dk", "Elma,5 kg") ayraçtır, dokunulmaz.
        let glued_num =
            |k: usize| self.numraw(k).is_some() && self.toks.get(k).is_some_and(|t| t.glued);
        let lead_sep = |s: usize| {
            matches!(self.sym(s), Some('.' | ','))
                && glued_num(s + 1)
                && (!self.toks.get(s).is_some_and(|t| t.glued)
                    || s.checked_sub(1)
                        .and_then(|p| self.toks.get(p))
                        .is_some_and(|t| matches!(t.kind, Kind::Sym(_))))
        };
        if lead_sep(i) {
            return Some((Nv::Amb, i + 2, false));
        }
        if i.checked_sub(1).is_some_and(lead_sep) {
            return Some((Nv::Amb, i + 1, false));
        }
        let (mut nv, mut j, single_on) = if let Some(raw) = self.numraw(i) {
            let nv = match parse_number(raw, self.lang) {
                Num::Val(d) => Nv::D(d),
                Num::Ambiguous => Nv::Amb,
                Num::Invalid => return None,
            };
            (nv, i + 1, false)
        } else {
            // "5 bin lira": rakamdan sonra gelen yazı sayısı (bin) tek başına okunmaz.
            if i.checked_sub(1).is_some_and(|p| self.numraw(p).is_some()) {
                return None;
            }
            let (v, j, on, amb) = self.numwords(i)?;
            // Auto'da "on two hundred dollars": önündeki "on" edat ya da TR 10 olabilir; kuyruk belirsiz.
            let on_before = self.lang == Lang::Auto
                && i.checked_sub(1)
                    .and_then(|p| self.toks.get(p))
                    .is_some_and(|t| matches!(&t.kind, Kind::Word(w) if w == "on"));
            let nv = if amb || on_before {
                Nv::Amb
            } else {
                Nv::D(Decimal::from_int(i64::from(v)))
            };
            (nv, j, on)
        };
        if let Nv::D(d) = nv {
            if let (Some(k), Some(h)) = (self.half_suffix(j), d.plus_half()) {
                nv = Nv::D(h);
                j = k;
            }
        }
        // Aralık ("1-2 kg", "50 - 60 TL"), kesir ("1/2 kg", "3/4 hour") ve saat:dakika ("1:30 saat"):
        // ikinci sayı ayrı değer değildir, tek değer üretme.
        // ':' yalnız iki yanına bitişikken ("1:30"); "Gün 3: 5 km" numaralı satırdır.
        let glued = |k: usize| self.toks.get(k).is_some_and(|t| t.glued);
        let joins = |s: usize| match self.sym(s) {
            Some('-' | '/' | '⁄') => true,
            Some(':') => glued(s) && glued(s + 1),
            _ => false,
        };
        let before = i.checked_sub(1).is_some_and(joins)
            && i.checked_sub(2).is_some_and(|p| self.numraw(p).is_some());
        let after = joins(j) && self.numraw(j + 1).is_some();
        // Eksi işaretli ("-250 TL": rakama bitişik tire) ve büyüklük ekinden sonra gelen ("5 bin 250 TL") sayı: belirsiz.
        let negative = i
            .checked_sub(1)
            .is_some_and(|p| self.sym(p) == Some('-') && self.toks.get(i).is_some_and(|t| t.glued));
        let after_magnitude = i
            .checked_sub(1)
            .is_some_and(|p| self.word(p).is_some_and(is_magnitude_word));
        // "five and fifty dollars": sayıdan sonra "and" ile gelen sayı bileşik olabilir; belirsiz.
        let after_and_number = i.checked_sub(2).is_some_and(|p| {
            self.en()
                && self
                    .toks
                    .get(p + 1)
                    .is_some_and(|t| matches!(&t.kind, Kind::Word(w) if w == "and"))
                && self.toks.get(p).is_some_and(|t| match &t.kind {
                    Kind::Num(_) => true,
                    Kind::Word(w) => numword(w, self.lang).is_some(),
                    Kind::Sym(_) => false,
                })
        });
        let negative = negative || self.minus_word_before(i);
        // "fifty 5 dollars": rakamdan önce yazılı sayı ("on" edat olabilir, sayılmaz) → bileşik, belirsiz.
        let after_written = self.numraw(i).is_some()
            && i.checked_sub(1)
                .and_then(|p| self.toks.get(p))
                .is_some_and(|t| {
                    matches!(&t.kind, Kind::Word(w) if w != "on" && numword(w, self.lang).is_some())
                });
        let negative = negative || after_written;
        if before || after || negative || after_magnitude || after_and_number {
            nv = Nv::Amb;
        }
        Some((nv, j, single_on))
    }

    fn scan<T>(&mut self, f: impl Fn(&Ctx<'a>, usize) -> Option<(Cand<T>, usize)>) -> Vec<Cand<T>> {
        let mut out = Vec::new();
        let mut i = 0usize;
        while i < self.toks.len() {
            if !self.free(i) {
                i += 1;
                continue;
            }
            match f(self, i) {
                Some((c, len)) if len > 0 => {
                    self.mark(i, len);
                    out.push(c);
                    i += len;
                }
                _ => i += 1,
            }
        }
        out
    }

    // ---------------- tarih ----------------

    pub(super) fn scan_dates(&mut self, today: LocalDate) -> Vec<Cand<LocalDate>> {
        self.scan(|c, i| c.date_at(i, today))
    }

    fn ordinal_skip(&self, j: usize) -> usize {
        let mut k = j;
        if self.en() && matches!(self.word(k), Some("st" | "nd" | "rd" | "th")) {
            k += 1;
        }
        if self.en() && self.word_is(k, "of") {
            k += 1;
        }
        k
    }

    /// Ay adından sonra isteğe bağlı yıl: `2026` ya da `, 2026`. Yıl sayısı bir birimin sayısıysa (2000 TL) yıl değil.
    fn year_after(&self, j: usize, today: LocalDate) -> (i32, usize) {
        let (cand, len) = match (self.numraw(j), self.sym(j), self.numraw(j + 1)) {
            (Some(y), _, _) => (year4(y), 1),
            (None, Some(','), Some(y)) => (year4(y), 2),
            _ => (None, 0),
        };
        let at = j + len - 1;
        match cand {
            Some(y)
                if (1900..=2200).contains(&y)
                    && self.currency_at(at + 1).is_none()
                    && self.unit_at(at + 1).is_none() =>
            {
                (y, len)
            }
            _ => (today.year, 0),
        }
    }

    fn date_at(&self, i: usize, today: LocalDate) -> Option<(Cand<LocalDate>, usize)> {
        self.date_iso(i)
            .or_else(|| self.date_dotted(i))
            .or_else(|| self.date_slash(i))
            .or_else(|| self.date_day_month(i, today))
            .or_else(|| self.date_month_day(i, today))
            .or_else(|| self.date_relative(i, today))
    }

    fn date_iso(&self, i: usize) -> Option<(Cand<LocalDate>, usize)> {
        let y = year4(self.numraw(i)?)?;
        if self.sym(i + 1) != Some('-') || self.sym(i + 3) != Some('-') {
            return None;
        }
        let m = small(self.numraw(i + 2)?, 2)?;
        let d = small(self.numraw(i + 4)?, 2)?;
        Some((date_cand(y, m, d), 5))
    }

    fn date_dotted(&self, i: usize) -> Option<(Cand<LocalDate>, usize)> {
        let raw = self.numraw(i)?;
        let parts: Vec<&str> = raw.split('.').collect();
        if parts.len() != 3 || raw.contains(',') {
            return None;
        }
        let d = small(parts.first()?, 2)?;
        let m = small(parts.get(1)?, 2)?;
        let y = year4(parts.get(2)?)?;
        Some((date_cand(y, m, d), 1))
    }

    fn date_slash(&self, i: usize) -> Option<(Cand<LocalDate>, usize)> {
        let a = small(self.numraw(i)?, 2)?;
        if self.sym(i + 1) != Some('/') || self.sym(i + 3) != Some('/') {
            return None;
        }
        let b = small(self.numraw(i + 2)?, 2)?;
        let y = year4(self.numraw(i + 4)?)?;
        let (m, d) = if a > 12 {
            (b, a)
        } else if b > 12 || a == b {
            (a, b)
        } else {
            match self.lang {
                Lang::Tr => (b, a),
                Lang::En => (a, b),
                Lang::Auto => return Some((Cand::Amb, 5)),
            }
        };
        Some((date_cand(y, m, d), 5))
    }

    fn date_day_month(&self, i: usize, today: LocalDate) -> Option<(Cand<LocalDate>, usize)> {
        let d = small(self.numraw(i)?, 2)?;
        let j = self.ordinal_skip(i + 1);
        let m = lookup_month(self.word(j)?, self.lang)?;
        let (y, ylen) = self.year_after(j + 1, today);
        // "15-20 Aralık": gün aralığının ucu tek tarih değildir.
        if self.range_before(i) {
            return Some((Cand::Amb, j + 1 + ylen - i));
        }
        Some((date_cand(y, m, d), j + 1 + ylen - i))
    }

    fn date_month_day(&self, i: usize, today: LocalDate) -> Option<(Cand<LocalDate>, usize)> {
        let m = lookup_month(self.word(i)?, self.lang)?;
        let d = small(self.numraw(i + 1)?, 2)?;
        // "Aralık 15-20", "December 15th - 20th": gün aralığı tek tarih değildir. "Aralık 15 - 250 TL"
        // ayraçtır: ikinci uç gün biçiminde değilse ya da ardından birim/para geliyorsa dokunulmaz.
        let dash = if self.is_ordinal_suffix(i + 2) {
            i + 3
        } else {
            i + 2
        };
        let end_day = self.numraw(dash + 1).and_then(|r| small(r, 2));
        if self.range_joiner(dash)
            && end_day.is_some_and(|e| (1..=31).contains(&e))
            && self.unit_at(dash + 2).is_none()
            && self.currency_at(dash + 2).is_none()
            && self.sym(dash + 2) != Some(':')
        {
            let end = if self.is_ordinal_suffix(dash + 2) {
                dash + 3
            } else {
                dash + 2
            };
            return Some((Cand::Amb, end - i));
        }
        let j = self.ordinal_skip(i + 2);
        if self.unit_at(j).is_some() || self.currency_at(j).is_some() {
            return None;
        }
        let (y, ylen) = self.year_after(j, today);
        Some((date_cand(y, m, d), j + ylen - i))
    }

    fn rel_unit(&self, j: usize) -> Option<i64> {
        let w = self.word(j)?;
        if self.tr() && w == "gun" {
            Some(1)
        } else if self.tr() && w == "hafta" {
            Some(7)
        } else if self.en() && (w == "day" || w == "days") {
            Some(1)
        } else if self.en() && (w == "week" || w == "weeks") {
            Some(7)
        } else {
            None
        }
    }

    fn date_relative(&self, i: usize, today: LocalDate) -> Option<(Cand<LocalDate>, usize)> {
        if let Some(w) = self.word(i) {
            let offset = match w {
                "bugun" if self.tr() => Some(0),
                "dun" if self.tr() => Some(-1),
                "yarin" if self.tr() => Some(1),
                "today" if self.en() => Some(0),
                "yesterday" if self.en() => Some(-1),
                "tomorrow" if self.en() => Some(1),
                _ => None,
            };
            if let Some(o) = offset {
                return Some((Cand::V(today.add_days(o)), 1));
            }
            let dir = match w {
                "gecen" if self.tr() => Some(-1),
                "gelecek" | "onumuzdeki" if self.tr() => Some(1),
                "last" if self.en() => Some(-1),
                "next" if self.en() => Some(1),
                _ => None,
            };
            if let Some(dir) = dir {
                let target = i64::from(lookup_weekday(self.word(i + 1)?, self.lang)?);
                let now = i64::from(today.weekday());
                let mut delta = ((target - now) * dir).rem_euclid(7);
                if delta == 0 {
                    delta = 7;
                }
                return Some((Cand::V(today.add_days(delta * dir)), 2));
            }
            if self.en() && w == "in" {
                let (nv, j, _) = self.num_at(i + 1)?;
                let mult = self.rel_unit(j)?;
                return Some((Self::rel_date(&nv, mult, 1, today), j + 1 - i));
            }
        }
        let (nv, j, _) = self.num_at(i)?;
        let mult = self.rel_unit(j)?;
        let dir = match self.word(j + 1)? {
            "once" if self.tr() => -1,
            "sonra" if self.tr() => 1,
            "ago" if self.en() => -1,
            "later" if self.en() => 1,
            _ => return None,
        };
        Some((Self::rel_date(&nv, mult, dir, today), j + 2 - i))
    }

    fn rel_date(nv: &Nv, mult: i64, dir: i64, today: LocalDate) -> Cand<LocalDate> {
        match nv {
            Nv::D(d) => match d.as_int() {
                Some(n) if (0..=10_000).contains(&n) => Cand::V(today.add_days(n * mult * dir)),
                _ => Cand::Amb,
            },
            Nv::Amb => Cand::Amb,
        }
    }

    // ---------------- süre ----------------

    pub(super) fn scan_durations(&mut self) -> Vec<Cand<i64>> {
        self.scan(|c, i| c.duration_at(i))
    }

    /// Tek parça: "20 dk", "an hour", "yarım saat", "half an hour". Dönüş: (saniye, sonraki, çarpan).
    fn dur_part(&self, i: usize) -> Option<(Cand<i64>, usize, i64)> {
        if self.en() && matches!(self.word(i), Some("a" | "an")) {
            if let (Some((UnitKind::Dur(m), Tag::En)), Some(w)) =
                (self.unit_at(i + 1), self.word(i + 1))
            {
                if w.len() >= 4 {
                    return Some((Cand::V(m), i + 2, m));
                }
            }
        }
        if self.tr() && self.word_is(i, "yarim") {
            if let Some((UnitKind::Dur(m), _)) = self.unit_at(i + 1) {
                if m >= 60 {
                    return Some((Cand::V(m / 2), i + 2, m));
                }
            }
        }
        if self.en() && self.word_is(i, "half") {
            let k = if matches!(self.word(i + 1), Some("a" | "an")) {
                i + 2
            } else {
                i + 1
            };
            if let Some((UnitKind::Dur(m), _)) = self.unit_at(k) {
                if m >= 60 {
                    return Some((Cand::V(m / 2), k + 1, m));
                }
            }
        }
        let (nv, j, on) = self.num_at(i)?;
        let (UnitKind::Dur(m), tag) = self.unit_at(j)? else {
            return None;
        };
        if !self.on_ok(on, Some(tag)) {
            return None;
        }
        let cand = match nv {
            Nv::D(d) => d.rounded_times(m).map_or(Cand::Amb, Cand::V),
            Nv::Amb => Cand::Amb,
        };
        Some((cand, j + 1, m))
    }

    fn duration_at(&self, i: usize) -> Option<(Cand<i64>, usize)> {
        let (first, mut j, mut last_mult) = self.dur_part(i)?;
        let mut total = first;
        loop {
            let joiner = (self.word_is(j, "and") && self.en())
                || (self.word_is(j, "ve") && self.tr())
                || self.sym(j) == Some(',');
            let k = if joiner { j + 1 } else { j };
            let Some((part, nj, m)) = self.dur_part(k) else {
                break;
            };
            total = match (total, part) {
                (Cand::V(a), Cand::V(b)) => a.checked_add(b).map_or(Cand::Amb, Cand::V),
                _ => Cand::Amb,
            };
            j = nj;
            last_mult = m;
        }
        if self.en()
            && self.word_is(j, "and")
            && self.word_is(j + 1, "a")
            && self.word_is(j + 2, "half")
        {
            total = match total {
                Cand::V(a) => a.checked_add(last_mult / 2).map_or(Cand::Amb, Cand::V),
                Cand::Amb => Cand::Amb,
            };
            j += 3;
        }
        // "1 saat 30", "5 dk 30": saat/dakikadan sonra iki haneli kuyruk alt birimdir.
        let sub = matches!(last_mult, 60 | 3600).then_some(2);
        // "1h 30m", "2 hours 30 m": `m` metre de dakika da olabilir; saatten sonra belirsizdir.
        // Bağlaçlı biçim de ("2 hours and 30 m", "1 saat ve 30 m", "1h, 30m").
        let mj = if (self.en() && self.word_is(j, "and"))
            || (self.tr() && self.word_is(j, "ve"))
            || self.sym(j) == Some(',')
        {
            j + 1
        } else {
            j
        };
        let minute_or_metre = last_mult == 3600
            && self.numraw(mj).is_some_and(|r| digits(r) && r.len() <= 2)
            && matches!(self.unit_at(mj + 1), Some((UnitKind::Qty(Unit::M), _)));
        if minute_or_metre {
            total = Cand::Amb;
            j = mj + 2;
        }
        // "1 saat 30", "2 hours and 30", "2 saat ve 30": birimsiz kuyruk.
        if let Some(n) = self.joined_tail(j, sub) {
            total = Cand::Amb;
            j += n;
        }
        // Göreli zaman süre değildir: "2 saat önce", "3 hours ago", "3 saat sonra",
        // "3 hours later", "3 hours from now".
        let relative = (self.tr() && (self.word_is(j, "once") || self.word_is(j, "sonra")))
            || (self.en()
                && (self.word_is(j, "ago")
                    || self.word_is(j, "later")
                    || (self.word_is(j, "from") && self.word_is(j + 1, "now"))));
        if relative || self.is_rate(j) {
            // "1h 30m ago": süre yok, ama "30 m" metre diye ayrı miktar okunmasın (jetonlar tüketilir).
            if minute_or_metre {
                return Some((Cand::Amb, j - i));
            }
            return None;
        }
        // "in 2 hours" (gelecek) ile "ran in 55 minutes" (geçen süre) ayırt edilemez; "2 saat içinde" de öyle.
        let in_before = self.en() && i.checked_sub(1).is_some_and(|p| self.word_is(p, "in"));
        if in_before || (self.tr() && self.word_is(j, "icinde")) {
            total = Cand::Amb;
        }
        Some((total, j - i))
    }

    // ---------------- tutar ----------------

    pub(super) fn scan_amounts(&mut self) -> Vec<Cand<Amount>> {
        self.scan(|c, i| c.amount_at(i))
    }

    /// Büyüklük eki: k, bn, mn, M, million, thousand, bin, milyon…
    fn magnitude_at(&self, j: usize) -> bool {
        match self.word(j) {
            Some("m") => self.raw(j) == Some("M"),
            Some(w) => is_magnitude_word(w),
            None => false,
        }
    }

    /// Tutardan sonra "50 cents" / "50 kuruş": alt birim eklenmiş; döner: bitiş jetonu.
    fn cents_follow(&self, end: usize) -> Option<usize> {
        // Ayraç: boş, "and"/"ve", ",", "&" ya da ", and".
        let mut k = end;
        if matches!(self.sym(k), Some(',' | '&')) {
            k += 1;
        }
        if self.word_is(k, "and") || self.word_is(k, "ve") {
            k += 1;
        }
        // Alt birim sayısı rakamla ("50 cents") ya da yazıyla ("fifty cents", "elli sent").
        let after_num = if self.numraw(k).is_some() {
            k + 1
        } else {
            self.numwords(k)?.1
        };
        matches!(
            self.word(after_num),
            Some("cent" | "cents" | "kurus" | "sent" | "pence")
        )
        .then_some(after_num + 1)
    }

    fn amount_cand(nv: &Nv, currency: Currency) -> Cand<Amount> {
        match nv {
            Nv::D(d) => d
                .exact_times(100)
                .map_or(Cand::Amb, |minor| Cand::V(Amount { minor, currency })),
            Nv::Amb => Cand::Amb,
        }
    }

    fn amount_at(&self, i: usize) -> Option<(Cand<Amount>, usize)> {
        // Önce para: "$12,50", "₺75", "USD 99,99".
        let prefix = self.currency_at(i).filter(|(_, tag)| match tag {
            None => true,
            Some(_) => self
                .raw(i)
                .is_some_and(|r| r.chars().all(|c| c.is_uppercase()) && r.chars().count() >= 2),
        });
        if let Some((cur, _)) = prefix {
            if let Some((nv, j, _)) = self.num_at(i + 1) {
                if self.is_rate(j) {
                    return None;
                }
                // "-$250", "-₺75", "- $250": eksi tutar desteklenmez. Ayraç tire ("Yemek - $250") değer sayılır.
                let minus_before = i.checked_sub(1).is_some_and(|p| self.sym(p) == Some('-'));
                let glued = self.toks.get(i).is_some_and(|t| t.glued);
                if (minus_before && (glued || i == 1)) || self.minus_word_before(i) {
                    return Some((Cand::Amb, j - i));
                }
                // "$5k", "$5M", "$5 thousand", "₺5 bin": büyüklük eki → belirsiz.
                if self.magnitude_at(j) {
                    return Some((Cand::Amb, j - i));
                }
                if let Some(end) = self.cents_follow(j) {
                    return Some((Cand::Amb, end - i));
                }
                if let Some(n) = self.joined_tail(j, Some(2)) {
                    return Some((Cand::Amb, j + n - i));
                }
                return Some((Self::amount_cand(&nv, cur), j - i));
            }
        }
        // Sonra para: "250 TL", "50$", "iki yüz dolar".
        let (nv, j, on) = self.num_at(i)?;
        if self.magnitude_at(j) && self.currency_at(j + 1).is_some() {
            return Some((Cand::Amb, j + 2 - i));
        }
        let (cur, tag) = self.currency_at(j)?;
        if !self.on_ok(on, tag) || self.is_rate(j + 1) {
            return None;
        }
        if let Some(end) = self.cents_follow(j + 1) {
            return Some((Cand::Amb, end - i));
        }
        if let Some(n) = self.joined_tail(j + 1, Some(2)) {
            return Some((Cand::Amb, j + 1 + n - i));
        }
        // Satır başı "- 250 TL": eksi tutar olabilir; metin ortasındaki ayraç tire ("Yemek - 250 TL") değer sayılır.
        if i == 1 && self.sym(0) == Some('-') {
            return Some((Cand::Amb, j + 1 - i));
        }
        Some((Self::amount_cand(&nv, cur), j + 1 - i))
    }

    // ---------------- miktar ----------------

    pub(super) fn scan_quantities(&mut self) -> Vec<Cand<Quantity>> {
        self.scan(|c, i| c.quantity_at(i))
    }

    fn quantity_at(&self, i: usize) -> Option<(Cand<Quantity>, usize)> {
        let (nv, j, on) = self.num_at(i)?;
        // "10 bin adım", "10K steps", "2M kcal": büyüklük eki desteklenmez; "M" metre de okunmaz.
        if self.magnitude_at(j) {
            if matches!(self.unit_at(j + 1), Some((UnitKind::Qty(_), _))) {
                return Some((Cand::Amb, j + 2 - i));
            }
            if self.raw(j) == Some("M") {
                return Some((Cand::Amb, j + 1 - i));
            }
        }
        let (UnitKind::Qty(unit), tag) = self.unit_at(j)? else {
            return None;
        };
        if !self.on_ok(on, Some(tag)) || self.is_rate(j + 1) {
            return None;
        }
        // "3 kilo 500", "2 km 300": kg/km/l'den sonra üç haneli kuyruk gram/metre/ml'dir.
        let sub = matches!(unit, Unit::Kg | Unit::Km | Unit::L).then_some(3);
        if let Some(n) = self.joined_tail(j + 1, sub) {
            return Some((Cand::Amb, j + 1 + n - i));
        }
        let cand = match nv {
            Nv::D(value) => Cand::V(Quantity { value, unit }),
            Nv::Amb => Cand::Amb,
        };
        Some((cand, j + 1 - i))
    }
}

pub(super) fn resolve<T: PartialEq>(cands: Vec<Cand<T>>) -> super::types::Field<T> {
    use super::types::Field;
    let mut found: Option<T> = None;
    for c in cands {
        match c {
            Cand::Amb => return Field::Ambiguous,
            Cand::V(v) => match &found {
                None => found = Some(v),
                Some(p) if *p != v => return Field::Ambiguous,
                Some(_) => {}
            },
        }
    }
    found.map_or(Field::Absent, Field::Value)
}
