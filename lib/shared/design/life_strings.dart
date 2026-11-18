// LIFE-UI-03 — Bugün / Keşfet / İçgörü ortak ekran metinleri.
//
// ARB'ye YAZILMAZ (çok dilli çeviri LIFE-UX-05/UI-09 çatısındadır; sohbet ve
// Nehir metinleriyle aynı desen). TR varsayılan, EN yedek. Kaynak: tasarım
// notu "Gümüş Erik" (sohbet bağlantı satırı, güven metinleri) ve tuval
// panoları Main / Kesfet / Icgoru.
import 'package:flutter/widgets.dart';

class LifeStrings {
  const LifeStrings(this.tr);

  final bool tr;

  static LifeStrings of(BuildContext context) =>
      LifeStrings(Localizations.localeOf(context).languageCode == 'tr');

  String _s(String t, String e) => tr ? t : e;

  // Sohbet bağlantı satırı: ekranlar gösterir, sohbet yazar.
  String get chatAdd => _s('Sohbette ekle', 'Add in chat');
  String get chatChange => _s('Sohbette değiştir', 'Change in chat');
  String get chatReply => _s('Sohbette yanıtla', 'Reply in chat');
  String get chatFix => _s('Sohbette düzelt', 'Fix in chat');
  String get chatAsk => _s('Sohbette sor', 'Ask in chat');
  String get chatAddOrChange =>
      _s('Sohbette ekle / değiştir', 'Add / change in chat');

  // Güven metinleri
  String get notMedical =>
      _s('Bu bir tıbbi tavsiye değildir.', 'This is not medical advice.');
  String get notInvestment =>
      _s('Yatırım tavsiyesi değildir.', 'This is not investment advice.');
  String get correlationNote => _s(
    'Örüntüler korelasyondur, nedensellik değil. Teşhis ya da tavsiye değil, '
        'izlemeye değer bir sinyal.',
    'Patterns are correlations, not causes. Not a diagnosis or advice, just '
        'a signal worth watching.',
  );

  // Bugün
  String get today => _s('Bugün', 'Today');
  String get goalsLabel => _s('Günün hedefleri', "Today's goals");
  String get search => _s('Ara', 'Search');
  String tasksProgress(int pct) =>
      _s('İş tamamlama %$pct', 'Tasks done $pct%');
  String get tasksName => _s('Günlük işler', 'Daily tasks');
  String get waterName => _s('Su', 'Water');
  String get caloriesIn => _s('Alınan kalori', 'Calories in');
  String tasksValue(int done, int total) =>
      _s('$done / $total iş', '$done / $total tasks');
  String get routines => _s('Rutinler', 'Routines');
  String routinesDone(int done, int total) =>
      _s('$done / $total tamam', '$done / $total done');
  String get routinesEmpty => _s(
    'Henüz rutin yok. Sohbette kurabilirsin.',
    'No routines yet. You can set one up in chat.',
  );
  String get tasksTitle => _s('Bugünün görevleri', "Today's tasks");

  // Keşfet
  String get discover => _s('Keşfet', 'Discover');
  String areaCount(int n) => _s('$n alan', '$n areas');

  // İçgörü
  String get insights => _s('İçgörü', 'Insights');
  String get patternsTag => _s('Örüntü', 'Pattern');
  String get insightTag => _s('İçgörü', 'Insight');
  String get suggestionTag => _s('Öneri', 'Suggestion');
}
