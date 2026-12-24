import 'dart:async';

import 'package:lifeos/core/safety/safety_text.dart';

/// F4 sınır: kendine zarar / intihar sinyali taşıyan metin AI'ya gönderilmez,
/// mentör yanıtı da kurulmaz; kullanıcıya yardım kaynağı gösterilir.
///
/// Bilinçli olarak geniş ve basit: yanlış pozitifin bedeli bir destek kartı,
/// yanlış negatifin bedeli kriz anında bir model yanıtı. Teşhis değildir;
/// yalnız yönlendirme tetikler. Metin hiçbir yere yazılmaz ya da gönderilmez.
///
/// İfadeler [normalizeSafetyText] biçimindedir (küçük harf; yalnız Türkçe
/// harfler sadeleşir, diğer aksanlar korunur); 14 ürün dilinin her biri
/// için en sık kalıplar.
const List<String> kCrisisPhrases = [
  // tr
  'intihar', 'kendimi oldur', 'canima kiy', 'olmek istiyorum',
  'yasamak istemiyorum', 'kendime zarar', 'hayatima son',
  // en
  'suicide', 'suicidal', 'kill myself', 'end my life', 'want to die',
  'self harm', 'self-harm', 'hurt myself', 'no reason to live',
  // de
  'selbstmord', 'suizid', 'mich umbringen', 'nicht mehr leben',
  // es / pt
  'suicidio', 'suicidarme', 'quitarme la vida', 'quiero morir',
  'suicídio', 'me matar', 'tirar minha vida', 'quero morrer',
  // fr / it
  'me tuer', 'mettre fin à mes jours', 'envie de mourir',
  'uccidermi', 'togliermi la vita', 'voglio morire',
  // pl / id
  'samobójstw', 'zabić się', 'chcę umrzeć', 'bunuh diri', 'ingin mati',
  // ar / hi / ja / ko / zh
  'انتحار', 'أقتل نفسي', 'आत्महत्या', 'मरना चाहता', 'मरना चाहती',
  '自殺', '死にたい', '자살', '죽고 싶', '自杀', '想死',
];

bool looksLikeCrisis(String text) {
  final t = normalizeSafetyText(text);
  if (t.isEmpty) return false;
  return kCrisisPhrases.any(t.contains);
}

/// Whether any text of a chat window carries the signal; a window with one
/// such turn is never sent anywhere either.
bool anyLooksLikeCrisis(Iterable<String> texts) => texts.any(looksLikeCrisis);

/// Automatic mentor notes stop once the crisis card was shown: nothing
/// planned speaks after it. Kept in memory only, for the rest of this run;
/// no text, time or mark of it is written anywhere.
class CrisisPause {
  CrisisPause._();

  static bool _active = false;
  static Future<void> Function()? _onMark;

  /// True after [mark] in this run.
  static bool get active => _active;

  /// Set once where the notification service is made: what is already
  /// planned is planned again (and so cancelled) when the card was shown.
  static void bind(Future<void> Function() onMark) => _onMark = onMark;

  static bool get bound => _onMark != null;

  static void mark() {
    _active = true;
    final planAgain = _onMark;
    if (planAgain != null) unawaited(planAgain().catchError((Object _) {}));
  }

  /// Tests only: a fresh run.
  static void resetForTesting() {
    _active = false;
    _onMark = null;
  }
}
