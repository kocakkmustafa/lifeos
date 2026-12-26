import 'package:lifeos/features/brain/domain/people_suggest.dart';

/// FK3 — kişi kartı (karar 2026-11-02: "Olsun, cihazda").
///
/// Yalnız cihazda, şifreli ana kutuda durur; sunucuya, senkrona ya da AI'ya
/// gitmez. Kart yalnız kullanıcı onay kartında bir öneriyi seçince eklenir.
/// Mentör hafızasında "ilişkiler" (K3) kapalıysa öneri üretilmez ve kartlar
/// gösterilmez.
class PersonMention {
  const PersonMention({required this.date, required this.snippet, this.story});

  /// `YYYY-MM-DD`
  final String date;
  final String snippet;

  /// The record of the story that said it (L2-080); null when it was not
  /// told in a story. Only that story's change moves or takes it away.
  final String? story;

  Map<String, Object?> toJson() => {
    'date': date,
    'snippet': snippet,
    'story': ?story,
  };

  static PersonMention fromJson(Map<String, Object?> j) => PersonMention(
    date: j['date']! as String,
    snippet: j['snippet']! as String,
    story: j['story'] is String ? j['story']! as String : null,
  );
}

class PersonCard {
  const PersonCard({
    required this.id,
    required this.name,
    required this.isRole,
    required this.createdAt,
    required this.mentions,
  });

  final String id;
  final String name;
  final bool isRole;
  final DateTime createdAt;

  /// Eskiden yeniye; en çok [kMaxPersonMentions].
  final List<PersonMention> mentions;

  String? get lastSeen => mentions.isEmpty ? null : mentions.last.date;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'isRole': isRole,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'mentions': [for (final m in mentions) m.toJson()],
  };

  static PersonCard fromJson(Map<String, Object?> j) => PersonCard(
    id: j['id']! as String,
    name: j['name']! as String,
    isRole: j['isRole'] as bool? ?? false,
    createdAt: DateTime.parse(j['createdAt']! as String),
    mentions: [
      for (final m in (j['mentions'] as List? ?? const []))
        PersonMention.fromJson(Map<String, Object?>.from(m as Map)),
    ],
  );
}

const int kMaxPersonMentions = 200;
const int kPersonSnippetLength = 140;

String personDateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Seçilen önerileri kartlara bağlar. L2-083: aynı ad kendiliğinden
/// birleşmez; anma yalnız kişinin seçtiği karta ([into]) eklenir, yoksa yeni
/// kart açılır. Aynı gün + metin tekrar eklenmez. Saf; çağıran saklar.
List<PersonCard> linkPeople(
  List<PersonCard> cards,
  Set<PersonSuggestion> chosen, {
  required DateTime date,
  required String text,
  required String Function() newId,
  Map<String, String> into = const {},
  String? story,
}) {
  final out = [...cards];
  final day = personDateKey(date);
  var t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (t.length > kPersonSnippetLength) {
    t = '${t.substring(0, kPersonSnippetLength).trimRight()}…';
  }
  final mention = PersonMention(date: day, snippet: t, story: story);
  for (final p in chosen) {
    // L2-083: equal names never merge by themselves; only the card the
    // person picked for this name ([into]) gets the mention.
    final pick = into[p.name];
    final i = pick == null ? -1 : out.indexWhere((c) => c.id == pick);
    if (i < 0) {
      // The same entry linked again is not a new person: a card of this
      // name that already holds this mention keeps the only copy.
      if (out.any(
        (c) =>
            c.name == p.name &&
            c.mentions.any((m) => m.date == day && m.snippet == t),
      )) {
        continue;
      }
      out.add(
        PersonCard(
          id: newId(),
          name: p.name,
          isRole: p.isRole,
          createdAt: date,
          mentions: [mention],
        ),
      );
      continue;
    }
    final c = out[i];
    if (c.mentions.any((m) => m.date == day && m.snippet == t)) continue;
    final mentions = [...c.mentions, mention];
    out[i] = PersonCard(
      id: c.id,
      name: c.name,
      isRole: c.isRole,
      createdAt: c.createdAt,
      mentions: mentions.length > kMaxPersonMentions
          ? mentions.sublist(mentions.length - kMaxPersonMentions)
          : mentions,
    );
  }
  return out;
}
