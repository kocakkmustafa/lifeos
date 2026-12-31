// LIFE-UX-04 adım B / LIFE-019b — Anlat/Sor, onay kartı, Alanlar ve ayrıntı
// metinleri. Metinler ARB'dedir (`nehir*` anahtarları); bu sınıf yalnız ince
// bir sarmalayıcıdır. (Hafıza yanıtı başlıkları/sınırları mevcut `memory*` ARB
// anahtarlarından gelir; burada yeniden yazılmaz.)
import 'package:flutter/widgets.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureExplicitCurrencyCode;
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class NehirB {
  const NehirB(this.l);

  final AppLocalizations l;

  static NehirB of(BuildContext context) =>
      NehirB(AppLocalizations.of(context)!);

  // Anlat / Sor
  String get inputHint => l.nehirInputHint;
  String get send => l.nehirSend;
  String get areas => l.nehirAreasTitle;
  String get notUnderstood => l.nehirNotUnderstood;
  String get outOfScope => l.nehirOutOfScope;
  String get planNotSaved => l.routePlanNotSaved;
  String get negationNotSaved => l.routeNegationNotSaved;
  String get changeAsk => l.routeChangeAsk;
  String get close => l.nehirClose;
  String get answerSources => l.nehirAnswerSources;
  String get askedLabel => l.nehirAskedLabel;
  String get noWriteNote => l.nehirNoWriteNote;

  // Onay şeridi / kartı
  String pendingTitle(int n) => l.nehirPendingTitle(n);
  String get pendingNote => l.nehirPendingNote;
  String get understood => l.nehirUnderstood;
  String get fieldKind => l.nehirFieldKind;
  String get fieldAmount => l.nehirFieldAmount;
  String get fieldDate => l.nehirFieldDate;
  String get dateMissing => l.nehirDateMissing;
  String get dateAskHint => l.nehirDateAskHint;
  String get dateIsSelectedDay => l.nehirDateIsSelectedDay;
  String get timeNote => l.nehirTimeNote;
  String get confirm => l.nehirConfirm;
  String get fix => l.nehirFix;
  String get discard => l.nehirDiscard;
  String get checkedLabel => l.nehirCheckedLabel;
  String get lowConfidence => l.nehirLowConfidence;
  String get detectedBadge => l.nehirStatusDetected;
  String get detectedNotDone => l.nehirDetectedNotDone;
  String get twinTitle => l.nehirTwinTitle;
  String get twinAdd => l.nehirTwinAdd;
  String get savedDuplicate => l.nehirSavedDuplicate;
  String get rejectedWrite => l.nehirRejectedWrite;
  String get healthRefused => l.healthConsentRefused;
  String get currencyMismatch => l.nehirCurrencyMismatch;

  /// [dugme]: iletinin yanında duran düğmenin kendi yazısı; yoksa [fix].
  String currencyUnclear({String? dugme}) =>
      l.nehirCurrencyUnclear(dugme ?? fix);

  /// [metinKodu]: kullanıcı metnindeki birim (TRY/USD/EUR); [profilKodu]:
  /// profilin para birimi. Tutar dönüştürülmez; eyleme dönük metin.
  String currencyMismatchDetail(
    String metinKodu,
    String profilKodu, {
    String? dugme,
  }) =>
      // Üretilen çağrının sırası: metin, düğme, profil.
      l.nehirCurrencyMismatchDetail(metinKodu, dugme ?? fix, profilKodu);

  /// Aday birimi (tl/usd/eur) → ISO kodu; bilinmeyen null.
  static String? unitCode(String? unit) =>
      switch ((unit ?? '').trim().toLowerCase()) {
        'tl' || '₺' || 'try' || 'lira' => 'TRY',
        'usd' || r'$' => 'USD',
        'eur' || '€' => 'EUR',
        _ => null,
      };

  String get writeError => l.nehirWriteError;
  String get savedOk => l.nehirSavedOk;
  String get futureMeasureNote => l.nehirFutureMeasureNote;
  String willBeSavedOn(String target) => l.nehirWillBeSavedOn(target);

  // Düzelt iletişim kutusu
  String get fixTitle => l.nehirFixTitle;
  String get amountField => l.nehirAmountField;
  String get pickDate => l.nehirPickDate;
  String get save => l.nehirSave;
  String get invalidAmount => l.nehirInvalidAmount;

  // Alanlar
  String get areasTitle => l.nehirAreasTitle;
  String get areaFinance => l.nehirAreaFinance;
  String get areaHealth => l.nehirAreaHealth;
  String get areaEducation => l.nehirAreaEducation;
  String get areaLife => l.nehirAreaLife;
  String get areaAssets => l.nehirAreaAssets;
  String get areaDiscover => l.nehirTabDiscover;

  // Satır ayrıntısı
  String get detailTitle => l.nehirDetailTitle;
  String get detailSource => l.nehirSourcePrefix;
  String get detailRaw => l.nehirDetailRaw;
  String get detailConfirmedAt => l.nehirDetailConfirmedAt;
  String get detailConfidence => l.nehirDetailConfidence;
  String get detailEdits => l.nehirDetailEdits;
  String get detailNoEdits => l.nehirDetailNoEdits;
  String kindLabel(CandidateKind k) => nehirKindLabel(l, k);

  static String amountText(CaptureCandidate c) {
    final a = c.amount;
    if (a == null) return '';
    final n = a == a.roundToDouble() ? '${a.toInt()}' : a.toStringAsFixed(2);
    // YENİ-70a: metinde açık para birimi varsa onun kodu gösterilir (aday
    // birimi finans için hep 'tl'dir); belirsizse (¥) birim yazılmaz.
    if (captureCandidateNeedsCurrencyContext(c)) {
      final code = captureExplicitCurrencyCode(c.raw);
      if (code == null) return n;
      return '$n ${code == 'TRY' ? 'TL' : code}';
    }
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
