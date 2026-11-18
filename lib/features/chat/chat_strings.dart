// LIFE-UI-01 — LifeOS sohbet sayfası metinleri.
//
// ARB'ye YAZILMAZ (17 dosya maliyeti LIFE-UX-05/UI-09 çatısındadır; Nehir
// metinleriyle aynı desen). TR varsayılan, EN yedek. Tuval kaynağı: Kayit
// (sohbet) ve Durum2 (yapay zekâ kapalı) panoları.
import 'package:flutter/widgets.dart';

class ChatStrings {
  const ChatStrings(this.tr);

  final bool tr;

  static ChatStrings of(BuildContext context) =>
      ChatStrings(Localizations.localeOf(context).languageCode == 'tr');

  String _s(String t, String e) => tr ? t : e;

  String get title => 'LifeOS';
  String get close => _s('Sohbeti kapat', 'Close chat');

  /// Silik rehber cümle (örnek ya da öneri DEĞİL).
  String get guide => _s(
    'Gün içinde ne yaptığını yaz, söyle ya da fotoğrafını ekle; LifeOS '
        'kaydeder. Yeni bir rutin kurmak, hedeflerini ya da görevlerini '
        'değiştirmek, kayıtların hakkında soru sormak için de buraya '
        'yazabilirsin.',
    'Write, say or photograph what you did today; LifeOS records it. You can '
        'also set up a new routine, change your goals or tasks, or ask about '
        'your records here.',
  );

  String get hint => _s('Mesaj', 'Message');
  String get hintAiOff =>
      _s('Yaz; sonra işlenir', 'Write now; processed later');

  // Yapay zekâ kapalı (D2)
  String get aiOffTitle => _s('Şu an yapay zekâ kapalı', 'AI is off right now');
  String get aiOffBody => _s(
    'Yazdığını not olarak sakladım. Yapay zekâ açılınca kayda çevirip '
        'onayına sunacağım.',
    'I saved what you wrote as a note. When AI is on, I will turn it into a '
        'record and ask for your approval.',
  );
  String pending(int n) => _s('Bekleyen $n not', '$n pending note(s)');
  String pendingReady(int n) => _s(
    'Yapay zekâ açık. Bekleyen $n notunu kayda çevireyim mi?',
    'AI is on. Shall I turn your $n pending note(s) into records?',
  );
  String get processNow => _s('Şimdi işle', 'Process now');

  // Ekle (+) menüsü
  String get add => _s('Ekle', 'Add');
  String get photo => _s('Fotoğraf', 'Photo');
  String get receipt => _s('Fiş', 'Receipt');
  String get gallery => _s('Galeri', 'Gallery');
  String get photoReceived => _s(
    'Fotoğrafı aldım. Görselden kayıt çıkarma henüz bağlı değil; ne '
        'olduğunu yazarsan kaydederim.',
    'Got your photo. Reading records from images is not connected yet; tell '
        'me what it shows and I will record it.',
  );

  // Ses
  String get voiceStart => _s('Sesle yaz', 'Dictate');
  String get voiceStop => _s('Dinlemeyi durdur', 'Stop listening');
  String get send => _s('Gönder', 'Send');

  // Onay kartı
  String candidates(int n) => _s(
    '$n kayıt çıkardım. Onaylarsan işliyorum:',
    'I found $n record(s). I will save them once you approve:',
  );
  String get approve => _s('Onayla', 'Approve');
  String get fix => _s('Düzelt', 'Edit');
  String applied(int n) => _s('$n kayıt işlendi.', '$n record(s) saved.');
  String get nothingApplied => _s(
    'Kayıt yazılamadı. Metin duruyor; tekrar deneyebilirsin.',
    'Nothing could be saved. Your text is kept; you can try again.',
  );
  String get fixHint => _s(
    'Mesajı düzeltip yeniden gönderebilirsin.',
    'Edit the message and send it again.',
  );
  String get fixKeptPending => _s(
    'Kutuda yazı var; bekleyen notun silinmedi, kalıyor.',
    'The box has text; your pending note was kept.',
  );
  String get deleteNote => _s('Notu sil', 'Delete note');
  String get noRecords => _s(
    'Bunu kayda çeviremedim. Biraz daha ayrıntı yazar mısın?',
    'I could not turn that into a record. Could you add a bit more detail?',
  );
  String get thinking => _s('Düşünüyorum…', 'Thinking…');
  String get unknownRow => _s('Anlaşılamadı', 'Not understood');
  String get saveFailed => _s(
    'Notu saklayamadım. Metin duruyor; tekrar deneyebilirsin.',
    'I could not save the note. Your text is kept; try again.',
  );
  String get twinSkipped => _s(
    'Benzer bir kayıt var; yeniden eklenmedi.',
    'A similar record exists; not added again.',
  );
  String get failedBeforeWrite => _s(
    'Kayıt işlenemedi. Hiçbir şey yazılmadı.',
    'Could not process it. Nothing was saved.',
  );
}
