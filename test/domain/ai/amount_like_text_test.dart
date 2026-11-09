// SINIR: çıplak (para birimi/sembol/yüzde olmayan) sayı YALNIZ binlik/ondalık
// ayraçlı gruplu biçimde tutardır (4.250, 1,200.00, 3.999,90); düz 120/4250
// tutar DEĞİL (yanlış-pozitif gürültü kararı).
// BİLİNEN SINIR: gruplu sayı para olmasa da tutar sayılır ('1.250 km', '1.000
// adım'); sözcükle yazılan tutar ('bin lira') yakalanmaz. IP/sürüm ('10.0.0.100',
// '1.2.3.400') ve '0.500' biçimi gruplu kuraldan çıkarılmıştır. Para KODLARI
// (TL, TRY, USD...) yalnız BÜYÜK harfle; 'Try 5 minutes' tutar değildir.
// SEC-LIFE-03: kaynaksız (grounded:false) model cevabında tutar-benzeri metin
// tespiti. Saf, tablo güdümlü; yanlış-pozitif sınırı negatif tabloda sabit.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/ai/amount_like_text.dart';

const _positives = <String>[
  // Bitişik yazım, ek, ek para birimleri, Unicode rakamlar.
  'Ödedim 100TL',
  'Spent 45EUR',
  'Fiyat TL100',
  'Total USD1200',
  '5000원 썼어요',
  '500円 使いました',
  '100元 花费',
  'Cost ₹500',
  'Cost ₹५००',
  '120 zł wydano',
  'Paid 80 CHF',
  'Paid 80 CAD and 5 AUD',
  '300 PLN',
  '900 INR',
  '2000 KRW',
  '700 JPY',
  '60 CNY',
  '1500 RUB',
  '40 SEK',
  '100 liraya aldım',
  '50 dolardan fazla',
  '50 liradan az',
  '20 euroya',
  '١٢٠٠ USD',
  'Cost ₩5000',
  'Cost ¥300',
  'Bu ay 4.250 TL harcadınız',
  r'You spent $120 this month',
  '€ 15,50 market harcaması',
  '1,200.00 USD total',
  '₺99 abonelik',
  'Harcamanız yüzde 12 arttı',
  'Toplam 3.999,90 TL',
  'Spent 45 EUR on food',
  '£8.75 for coffee',
  'Gelirin %12 kadarını harcadın',
  'Rent is 15,000 TRY',
  'Bakiye 250 lira',
  'Payment of 30 GBP is due',
  'Spending is up 12% vs last month',
  'Kira 12.500 olarak ödendi',
  'Toplam 4.250 oldu',
  'Sum was 1,200.00 today',
  'Net 3.999,90 kaldı',
  'Maaşın 25.000 oldu',
  r'About $ 7 per day',
  '3 TL fark var',
];

const _negatives = <String>[
  'Try 5 minutes of breathing',
  'try 10 push-ups',
  'Europe 2024 trip',
  'Europe 5 days',
  'Avrupa 3 gün',
  'dolap 3 raf',
  'HTML5 5 items',
  'IP 10.0.0.100',
  '0.500 kg',
  'Version 1.2.3.400',
  '3 bardak su içtin',
  'Yıl 2024 idi',
  'Saat 10:30 gibi uyudun',
  'Kasım 9 tarihinde',
  'Take 2 steps forward',
  'You slept 7 hours',
  'Day 15 of your streak',
  'Toplantı 09.11.2026 günü',
  'Date 2026-11-09 noted',
  'Version 2.5 is out',
  'Bugün 5 km yürüdün',
  '10 dakika meditasyon yap',
  'Saat 14.30 civarı',
  'Hello world',
  'Settle in and rest at ease',
  'Bugün 25 Ekim',
  '120 dakika yürüdün',
  '350 kalori yaktın',
  '500 ml su içtin',
  '4250 adım attın',
  'Kira 12500 olarak ödendi',
  'You walked 1500 steps',
  '',
  'Kayıtların henüz yok; önce birkaç kayıt ekle.',
];

void main() {
  test('bilinen sınır: gruplu sayı tutar sayılır, sözcükle tutar kaçar', () {
    expect(containsAmountLikeText('1.250 km yürüdün'), isTrue);
    expect(containsAmountLikeText('1.000 adım attın'), isTrue);
    expect(containsAmountLikeText('bin lira harcadın'), isFalse);
  });

  test('ön koşul: tablolar >=15 pozitif, >=15 negatif', () {
    expect(_positives.length, greaterThanOrEqualTo(15));
    expect(_negatives.length, greaterThanOrEqualTo(15));
  });
  for (final p in _positives) {
    test(
      'tutar-benzeri: "$p"',
      () => expect(containsAmountLikeText(p), isTrue),
    );
  }
  for (final n in _negatives) {
    test('tutar DEĞİL: "$n"', () => expect(containsAmountLikeText(n), isFalse));
  }
}
