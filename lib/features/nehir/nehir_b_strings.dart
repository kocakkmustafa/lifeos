// LIFE-UX-04 adım B — Anlat/Sor, onay kartı, Alanlar ve ayrıntı metinleri.
//
// ARB'ye YAZILMAZ: 17 dosya maliyeti LIFE-UX-05 biletindedir. Bu dosya 05'te
// ARB'ye taşınır. TR varsayılan, EN yedek. (Hafıza yanıtı başlıkları/sınırları
// mevcut `memory*` ARB anahtarlarından gelir; burada yeniden yazılmaz.)
import 'package:flutter/widgets.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';

class NehirB {
  const NehirB(this.tr);

  final bool tr;

  static NehirB of(BuildContext context) =>
      NehirB(Localizations.localeOf(context).languageCode == 'tr');

  String _s(String t, String e) => tr ? t : e;

  // Anlat / Sor
  String get inputHint => _s('Anlat ya da sor…', 'Tell or ask…');
  String get send => _s('Gönder', 'Send');
  String get areas => _s('Alanlar', 'Areas');
  String get notUnderstood => _s(
    'Bunu anlayamadım. Bir kayıt (ör. "bugün markete 450 TL") ya da bir soru '
        '(ör. "önümüzdeki 14 günde faturalarım?") yazabilirsin.',
    'I did not understand that. Try an entry (e.g. "450 TL at the market '
        'today") or a question (e.g. "my bills in the next 14 days?").',
  );
  String get outOfScope => _s(
    'Bunu yerel kayıtlarından yanıtlayamıyorum. Yalnız onayladığın fatura, '
        'randevu ve garanti kayıtlarını sorabilirsin.',
    'I cannot answer that from your local records. You can only ask about '
        'confirmed bills, appointments and warranties.',
  );
  String get close => _s('Kapat', 'Close');
  String get answerSources => _s('Kaynak kayıtlar', 'Source records');
  String get askedLabel => _s('Sorun', 'Your question');
  String get noWriteNote =>
      _s('Soru kayda dönüşmedi.', 'The question was not saved.');

  // Onay şeridi / kartı
  String pendingTitle(int n) =>
      _s('Onay bekleyen $n', '$n awaiting confirmation');
  String get pendingNote => _s(
    'Onaylamadığın taslaklar kaydedilmez; uygulama kapanınca düşer.',
    'Drafts you do not confirm are not saved; they are dropped when the app closes.',
  );
  String get understood => _s('Anladığım', 'What I understood');
  String get fieldKind => _s('Tür', 'Type');
  String get fieldAmount => _s('Tutar', 'Amount');
  String get fieldDate => _s('Tarih', 'Date');
  String get dateMissing => _s('Tarih? (seçilmedi)', 'Date? (not chosen)');
  String get dateAskHint => _s(
    'Bu tür için tarih gerekli; Düzelt ile seç.',
    'This type needs a date; choose it with Fix.',
  );
  String get dateIsSelectedDay => _s('seçili gün', 'selected day');
  String get timeNote => _s(
    'Saat ayrı saklanmaz; ham metinde kalır.',
    'Time is not stored separately; it stays in the raw text.',
  );
  String get confirm => _s('Onayla', 'Confirm');
  String get fix => _s('Düzelt', 'Fix');
  String get discard => _s('Vazgeç', 'Discard');
  String get checkedLabel =>
      _s('Kontrol ettim, doğru', 'I checked it, it is right');
  String get lowConfidence => _s(
    'Düşük güven: tutarı ve tarihi kontrol et.',
    'Low confidence: check the amount and date.',
  );
  String get detectedBadge =>
      _s('Algılandı · onay bekliyor', 'Detected · awaiting confirmation');
  String get detectedNotDone => _s(
    'Yalnız algılandı; onaylayana kadar kayıt değildir.',
    'Only detected; not a record until you confirm.',
  );
  String get twinTitle =>
      _s('Benzer bir kayıt zaten var.', 'A similar record already exists.');
  String get twinAdd => _s('Yine de ekle', 'Add anyway');
  String get savedDuplicate => _s(
    'Bu kayıt zaten vardı; tekrar yazılmadı.',
    'This record already existed; it was not written again.',
  );
  String get rejectedWrite => _s(
    'Kayıt yazılamadı (değer geçersiz). Hiçbir şey kaydedilmedi.',
    'Could not save (invalid value). Nothing was saved.',
  );
  String get currencyMismatch => _s(
    'Para birimi profilindekiyle uyuşmuyor; kayıt yazılmadı.',
    'The currency does not match your profile; nothing was saved.',
  );

  /// [metinKodu]: kullanıcı metnindeki birim (TRY/USD/EUR); [profilKodu]:
  /// profilin para birimi. Tutar dönüştürülmez; eyleme dönük metin.
  String currencyMismatchDetail(String metinKodu, String profilKodu) => _s(
    'Metinde $metinKodu, profilin $profilKodu; birimi değiştirmeden '
        'kaydedilmez. Düzelt ile tutarı ya da metni değiştir.',
    'Your text says $metinKodu, your profile is $profilKodu; it is not saved '
        'unless the unit is changed. Use Fix to change the amount or text.',
  );

  /// Aday birimi (tl/usd/eur) → ISO kodu; bilinmeyen null.
  static String? unitCode(String? unit) =>
      switch ((unit ?? '').trim().toLowerCase()) {
        'tl' || '₺' || 'try' || 'lira' => 'TRY',
        'usd' || r'$' => 'USD',
        'eur' || '€' => 'EUR',
        _ => null,
      };

  String get writeError => _s(
    'Yazarken hata oldu; kayıt geri alındı.',
    'An error occurred; the entry was rolled back.',
  );
  String get savedOk => _s('Kaydedildi.', 'Saved.');
  String get futureMeasureNote => _s(
    'Gelecek güne kayıt yok, yalnız plan: gerçekleşen harcama/ölçüm '
        'gelecek güne yazılmaz. Bugünü ya da geçmiş bir günü seç.',
    'No entries on a future day, plans only: an actual expense/measurement '
        'is not saved on a future day. Pick today or a past day.',
  );
  String willBeSavedOn(String target) =>
      _s('$target gününe kaydedilecek.', 'Will be saved on $target.');

  // Düzelt iletişim kutusu
  String get fixTitle => _s('Kaydı düzelt', 'Fix the entry');
  String get amountField => _s('Tutar / değer', 'Amount / value');
  String get pickDate => _s('Tarih seç', 'Pick date');
  String get save => _s('Kaydet', 'Save');
  String get invalidAmount =>
      _s('Geçerli bir sayı gir.', 'Enter a valid number.');

  // Alanlar
  String get areasTitle => _s('Alanlar', 'Areas');
  String get areaFinance => _s('Finans', 'Finance');
  String get areaHealth => _s('Sağlık', 'Health');
  String get areaEducation => _s('Eğitim & İş', 'Education & Work');
  String get areaLife => _s('Yaşam', 'Life');
  String get areaAssets => _s('Varlıklar', 'Assets');
  String get areaDiscover => _s('Keşfet', 'Discover');

  // Satır ayrıntısı
  String get detailTitle => _s('Kayıt ayrıntısı', 'Entry details');
  String get detailSource => _s('Kaynak', 'Source');
  String get detailRaw => _s('Ham metin', 'Raw text');
  String get detailConfirmedAt => _s('Onay zamanı', 'Confirmed at');
  String get detailConfidence => _s('Güven', 'Confidence');
  String get detailEdits => _s('Düzeltme geçmişi', 'Edit history');
  String get detailNoEdits => _s('Düzeltme yok', 'No edits');
  String get detailFixDisabled => _s(
    'Onaylı bir kaydın sonradan düzeltilmesi bu sürümde yok '
        '(ADR-0002 açık sınır). Kayıt yanlışsa kaynak ve ham metni '
        'yukarıdan kontrol edebilirsin; kaydı değiştirmek için henüz bir yol '
        'sunulmuyor.',
    'Fixing a confirmed entry afterwards is not available in this version '
        '(open limit, ADR-0002). If the entry is wrong you can check its '
        'source and raw text above; there is no way to change it yet.',
  );

  String kindLabel(CandidateKind k) => switch (k) {
    CandidateKind.expense => _s('Harcama', 'Expense'),
    CandidateKind.income => _s('Gelir', 'Income'),
    CandidateKind.water => _s('Su', 'Water'),
    CandidateKind.sleep => _s('Uyku', 'Sleep'),
    CandidateKind.caffeine => _s('Kafein', 'Caffeine'),
    CandidateKind.workout => _s('Egzersiz', 'Workout'),
    CandidateKind.steps => _s('Adım', 'Steps'),
    CandidateKind.mood => _s('Ruh hâli', 'Mood'),
    CandidateKind.bill => _s('Fatura', 'Bill'),
    CandidateKind.appointment => _s('Randevu', 'Appointment'),
    CandidateKind.warranty => _s('Garanti', 'Warranty'),
    CandidateKind.receipt => _s('Dekont / fiş', 'Receipt'),
    CandidateKind.unknown => _s('Anlaşılamadı', 'Unknown'),
  };

  static String amountText(CaptureCandidate c) {
    final a = c.amount;
    if (a == null) return '';
    final n = a == a.roundToDouble() ? '${a.toInt()}' : a.toStringAsFixed(2);
    final raw = (c.unit ?? '').trim();
    final u = switch (raw.toLowerCase()) {
      'tl' => 'TL',
      'usd' => 'USD',
      'eur' => 'EUR',
      _ => raw,
    };
    return u.isEmpty ? n : '$n $u';
  }
}
