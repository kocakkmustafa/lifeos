/// FK3 (taslak) — anlatıdaki kişileri ÖNERİ olarak bulur; hiçbir şey yazmaz.
///
/// Yalnız açık bir ilişki ipucu varsa öneri üretir ("Ayşe'yle", "Ayşe ile",
/// "annem"; "with Anna", "met Anna", "my mom"). Cümle başındaki büyük harf
/// tek başına kişi sayılmaz. Mentör hafızasında "ilişkiler" (K3) kapalıysa
/// boş döner. Kişi kartına bağlama ayrı, kullanıcının onayladığı adımdır.
class PersonSuggestion {
  const PersonSuggestion({required this.name, required this.isRole});

  /// Görünen ad ("Ayşe") ya da rol ("annem", "my mom").
  final String name;

  /// Ad değil yakınlık rolü (anne, eş, arkadaş…).
  final bool isRole;

  @override
  bool operator ==(Object other) =>
      other is PersonSuggestion && other.name == name && other.isRole == isRole;

  @override
  int get hashCode => Object.hash(name, isRole);

  @override
  String toString() => 'PersonSuggestion($name, role: $isRole)';
}

const int kMaxPeopleSuggestions = 3;

const String _upper = 'A-ZÇĞİÖŞÜÂÎÛ';
const String _lower = 'a-zçğıöşüâîû';
final RegExp _trWith = RegExp(
  "\\b([$_upper][$_lower]{1,20})(?:\\s+ile\\b|['’](?:y?l[ae])\\b)",
  unicode: true,
);
final RegExp _enWith = RegExp(
  "\\b(?:[Ww]ith|[Mm]et|[Cc]alled|[Tt]exted|[Vv]isited|[Ss]aw)\\s+([A-Z][a-z]{1,20})\\b",
);
final RegExp _enAndI = RegExp(r'\b([A-Z][a-z]{1,20})\s+and\s+I\b');

const List<String> _trRoles = [
  'annem',
  'babam',
  'eşim',
  'kardeşim',
  'ablam',
  'abim',
  'oğlum',
  'kızım',
  'arkadaşım',
  'sevgilim',
  'dedem',
  'babaannem',
  'anneannem',
  'teyzem',
  'halam',
  'dayım',
  'amcam',
];
const List<String> _enRoles = [
  'my mom',
  'my mother',
  'my dad',
  'my father',
  'my wife',
  'my husband',
  'my partner',
  'my sister',
  'my brother',
  'my son',
  'my daughter',
  'my friend',
  'my grandma',
  'my grandpa',
];

/// Ad gibi görünen ama kişi olmayan sözcükler (gün, ay, uygulama).
const Set<String> _notNames = {
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
  'LifeOS',
  'Today',
  'Bugün',
  'Dün',
  'Yarın',
};

List<PersonSuggestion> suggestPeople(
  String text, {
  required Set<String> enabledSensitive,
}) {
  if (!enabledSensitive.contains('relationships')) return const [];
  final out = <PersonSuggestion>[];
  void add(PersonSuggestion p) {
    if (out.length < kMaxPeopleSuggestions && !out.contains(p)) out.add(p);
  }

  for (final re in [_trWith, _enWith, _enAndI]) {
    for (final m in re.allMatches(text)) {
      final name = m.group(1)!;
      if (!_notNames.contains(name)) {
        add(PersonSuggestion(name: name, isRole: false));
      }
    }
  }
  final lower = text.toLowerCase();
  for (final role in [..._trRoles, ..._enRoles]) {
    if (RegExp(
      '(^|[^\\p{L}])${RegExp.escape(role)}',
      unicode: true,
    ).hasMatch(lower)) {
      add(PersonSuggestion(name: role, isRole: true));
    }
  }
  return out;
}
