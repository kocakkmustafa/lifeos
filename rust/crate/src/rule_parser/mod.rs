//! Kural tabanlı ayrıştırıcı (LIFE YENİ-19): TR+EN tutar, miktar+birim, süre, tarih.
//! Saf: saat okumaz, ağ/dosya yok; göreli tarihler `today` parametresine göre çözülür.
//! Emin olunmayan alan `Field::Ambiguous` döner (yanlış değer üretmekten iyidir).
//! Köprü/api DIŞINDA; uygulamaya bağlama LIFE-204'tedir.
//!
//! Sınırlar: tek değer/alan (iki farklı değer → belirsiz); yılsız tarih `today` yılını alır;
//! `1.500` gibi biçim `Lang::Auto`'da belirsizdir; gün/hafta dışı göreli süreler ve
//! büyüklük ekleri (k, M, bin, thousand: "5 bin lira") değer yerine `Ambiguous` döner;
//! göreli süreler ("3 saat sonra", "3 hours later") süre sayılmaz, "in 2 hours"/"2 saat içinde" belirsizdir;
//! eksi işaretli tutar ve alt birim ("5 dollars and 50 cents") belirsizdir; baştaki sıfırı yazılmamış
//! ondalık (".5 kg", "$.50", ",5 saat") belirsizdir, ama sözcüğe bitişik ayırıcı ayraç sayılır
//! ("1 saat,30 dk" süre birleştiricisi; bilinen sınır: "harcadım.50 dollars" $50 okunur);
//! `.5 Aralık` gibi tarih biçimi kapsam dışıdır; her para birimi 2 ondalıklı
//! kabul edilir (JPY gibi 0 ondalıklı birimler desteklenmez).
//! Kesir ("1/2 kg", "2½ kg"), "1:30 saat", birimsiz kuyruk ("5 dolar 50", "1 saat 30"), gün aralığı
//! ("15-20 Aralık", "15 to 20 December", "Aralık 15 ve 20"), saatten sonra "m" ("1h 30m": metre mi
//! dakika mı) ve miktarda büyüklük eki ("10 bin adım", "10K steps", "2M kcal") belirsizdir.
//! Bilinen yanlış pozitif (değer yerine belirsiz): birimden sonra iki haneli sayılan nesne
//! ("2 saat 20 sayfa", "1 saat ve 10 kişi"), iki haneli ekli sayı ("450 TL 12'sinde"), boşluklu
//! tireden sonra sayı ("5 km 10 - 15 dk"), sözcüklü bağlaçtan sonra sayılan nesne ("Dec 15 and 20
//! people"), saatten sonra iki haneli metre ("1 saat 30 metre"), "Beden 2 M". Bilinen sınır (yanlış değer,
//! nadir): yazıyla kuyruk ("five dollars fifty", "beş lira elli") ve tireye bitişik sözcük
//! ("5 lira 50-Starbucks") kuyruğu görülmez.
//! Bilinen sınırlar (yanlış değer değil, alan kaybı): sürede büyüklük eki ("5 bin saat") ve `Invalid`
//! sayı biçimleri ("5,5,5 kg", "1h30m") `Absent` döner; "after/within 2 hours" süre sayılır.

mod civil;
mod number;
mod scan;
mod tables;
mod text;
mod types;

#[cfg(test)]
mod tests;

pub use text::lower_tr;
pub use types::{Amount, Currency, Decimal, Field, Lang, LocalDate, ParseResult, Quantity, Unit};

/// Cümleyi ayrıştırır. `today` yalnız göreli/yılsız tarihler içindir.
pub fn parse(input: &str, lang: Lang, today: LocalDate) -> ParseResult {
    let toks = text::tokenize(input);
    let mut ctx = scan::Ctx::new(&toks, lang);
    // Sıra önemli: tarih sayıları önce tüketilir, sonra süre, tutar, miktar.
    let dates = ctx.scan_dates(today);
    let durations = ctx.scan_durations();
    let amounts = ctx.scan_amounts();
    let quantities = ctx.scan_quantities();
    ParseResult {
        amount: scan::resolve(amounts),
        quantity: scan::resolve(quantities),
        duration_seconds: scan::resolve(durations),
        date: scan::resolve(dates),
    }
}
