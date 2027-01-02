/// L2-055 — a clear request in the chat to turn asking before a save off or
/// on again. Closed: the whole sentence is one of the phrases below, in any
/// language of the app; a question, a sentence with anything more in it or
/// with a comma ("don't, ask before saving") is no request, and nothing is
/// guessed. The phrases were not read by native speakers.
library;

abstract final class ConfirmSwitchCommand {
  /// False = stop asking, true = ask again, null = no such request.
  static bool? parse(String text) {
    if (text.length > 80) return null;
    final n = _fold(text);
    if (n == null) return null;
    return offPhrases.contains(n)
        ? false
        : onPhrases.contains(n)
        ? true
        : null;
  }

  static final Set<String> offPhrases = {for (final p in _off) _fold(p)!};
  static final Set<String> onPhrases = {for (final p in _on) _fold(p)!};

  static final _end = RegExp(r'[.!。！।…\s]+$');
  static final _inWord = RegExp(r"['’‘`]");
  static final _hyphen = RegExp(r'(?<=\p{L})-(?=\p{L})', unicode: true);
  static final _other = RegExp(r'[^\p{L}\p{M} ]', unicode: true);
  static final _please = RegExp(
    r'^(?:please|lutfen|bitte|por favor|per favore|per piacere|prosze|tolong|'
    r'कृपया|من فضلك|请|請) ?,? ?'
    r'| ?,? ?(?:please|lutfen|bitte|por favor|per favore|per piacere|'
    r's il vous plait|sil vous plait|sil te plait|prosze|من فضلك)$',
  );

  /// Lower case, accents of Latin letters and politeness away; null when a
  /// sign is left that could turn the meaning.
  static String? _fold(String text) {
    final b = StringBuffer();
    for (final ch in text.trim().replaceFirst(_end, '').split('')) {
      b.write(_letters[ch] ?? ch.toLowerCase());
    }
    final s = b
        .toString()
        .replaceAll(_inWord, '')
        .replaceAll(_hyphen, ' ')
        .replaceFirst(_please, '')
        .replaceAll(RegExp(' +'), ' ')
        .trim();
    return s.isEmpty || _other.hasMatch(s) ? null : s;
  }

  static final Map<String, String> _letters = {
    'İ': 'i',
    for (final (to, from) in const [
      ('a', 'áàâäãåąÁÀÂÄÃÅĄ'),
      ('c', 'çćÇĆ'),
      ('e', 'éèêëęÉÈÊËĘ'),
      ('g', 'ğĞ'),
      ('i', 'ıíìîïÍÌÎÏ'),
      ('l', 'łŁ'),
      ('n', 'ñńÑŃ'),
      ('o', 'óòôöõÓÒÔÖÕ'),
      ('s', 'şśŞŚ'),
      ('u', 'úùûüÚÙÛÜ'),
      ('z', 'źżŹŻ'),
    ])
      for (final ch in from.split('')) ch: to,
  };

  static const _off = [
    // en
    'stop asking before saving',
    'stop asking me before saving',
    'stop asking before you save',
    "don't ask before saving",
    "don't ask me before saving",
    "don't ask before you save",
    "don't ask me before you save",
    'do not ask before saving',
    'do not ask me before saving',
    'save without asking',
    'save without asking me',
    'turn off asking before saving',
    // tr
    'kaydetmeden önce sorma',
    'kaydetmeden önce bana sorma',
    'kaydetmeden önce onay sorma',
    'kaydetmeden önce onay isteme',
    'kaydederken sorma',
    'kaydederken onay sorma',
    'kaydederken onay isteme',
    'sormadan kaydet',
    'bana sormadan kaydet',
    'onay sormadan kaydet',
    'onay istemeden kaydet',
    'onay sormayı kapat',
    'onay sormayı bırak',
    'onay istemeyi bırak',
    // de
    'nicht mehr vor dem speichern fragen',
    'frag nicht mehr vor dem speichern',
    'frag mich nicht mehr vor dem speichern',
    'frage nicht mehr vor dem speichern',
    'speichere ohne nachfrage',
    'speichere ohne zu fragen',
    'ohne nachfrage speichern',
    // es
    'no preguntes antes de guardar',
    'no me preguntes antes de guardar',
    'deja de preguntar antes de guardar',
    'guarda sin preguntar',
    'guarda sin preguntarme',
    'guardar sin preguntar',
    // fr
    'ne demande plus avant d’enregistrer',
    'ne me demande plus avant d’enregistrer',
    'ne demande pas avant d’enregistrer',
    'arrête de demander avant d’enregistrer',
    'enregistre sans demander',
    'enregistre sans me demander',
    'enregistrer sans demander',
    // it
    'non chiedere prima di salvare',
    'non chiedermi prima di salvare',
    'smetti di chiedere prima di salvare',
    'salva senza chiedere',
    'salva senza chiedermelo',
    // pt
    'não pergunte antes de salvar',
    'não me pergunte antes de salvar',
    'pare de perguntar antes de salvar',
    'salve sem perguntar',
    'salvar sem perguntar',
    'não perguntes antes de guardar',
    'guarda sem perguntar',
    // pl
    'nie pytaj przed zapisaniem',
    'nie pytaj mnie przed zapisaniem',
    'przestań pytać przed zapisaniem',
    'zapisuj bez pytania',
    // id
    'jangan tanya sebelum menyimpan',
    'jangan bertanya sebelum menyimpan',
    'berhenti bertanya sebelum menyimpan',
    'simpan tanpa bertanya',
    // hi
    'सहेजने से पहले मत पूछो',
    'सहेजने से पहले मत पूछें',
    'सहेजने से पहले न पूछें',
    'बिना पूछे सहेजो',
    'बिना पूछे सहेजें',
    // ar
    'لا تسأل قبل الحفظ',
    'لا تسألني قبل الحفظ',
    'توقف عن السؤال قبل الحفظ',
    'احفظ دون سؤال',
    'احفظ بدون سؤال',
    // ja
    '保存前に確認しないで',
    '保存する前に確認しないで',
    '保存前に聞かないで',
    '保存する前に聞かないで',
    '確認せずに保存して',
    // ko
    '저장하기 전에 묻지 마',
    '저장하기 전에 묻지 마세요',
    '저장 전에 묻지 마',
    '묻지 말고 저장해',
    '묻지 말고 저장해 줘',
    '묻지 않고 저장해 줘',
    // zh
    '保存前不要询问',
    '保存前不要问我',
    '保存之前不要问我',
    '保存前别问我',
    '不用询问直接保存',
    '不用问直接保存',
  ];

  static const _on = [
    // en
    'ask before saving',
    'ask me before saving',
    'ask before you save',
    'ask me before you save',
    'always ask before saving',
    'always ask me before saving',
    "don't save without asking",
    "don't save without asking me",
    'do not save without asking',
    'stop saving without asking',
    'turn on asking before saving',
    // tr
    'kaydetmeden önce sor',
    'kaydetmeden önce bana sor',
    'kaydetmeden önce onay sor',
    'kaydetmeden önce onay iste',
    'kaydederken sor',
    'kaydederken onay sor',
    'kaydederken onay iste',
    'sormadan kaydetme',
    'bana sormadan kaydetme',
    'onay sormadan kaydetme',
    'onay istemeden kaydetme',
    'onay sormayı aç',
    // de
    'frag vor dem speichern',
    'frag mich vor dem speichern',
    'frage vor dem speichern',
    'immer vor dem speichern fragen',
    'vor dem speichern fragen',
    'speichere nicht ohne nachfrage',
    'nicht ohne nachfrage speichern',
    // es
    'pregunta antes de guardar',
    'pregúntame antes de guardar',
    'pregunta siempre antes de guardar',
    'no guardes sin preguntar',
    'no guardes sin preguntarme',
    // fr
    'demande avant d’enregistrer',
    'demande-moi avant d’enregistrer',
    'demande toujours avant d’enregistrer',
    'n’enregistre pas sans demander',
    'n’enregistre pas sans me demander',
    // it
    'chiedi prima di salvare',
    'chiedimi prima di salvare',
    'chiedi sempre prima di salvare',
    'non salvare senza chiedere',
    // pt
    'pergunte antes de salvar',
    'me pergunte antes de salvar',
    'sempre pergunte antes de salvar',
    'não salve sem perguntar',
    'pergunta antes de guardar',
    // pl
    'pytaj przed zapisaniem',
    'pytaj mnie przed zapisaniem',
    'zawsze pytaj przed zapisaniem',
    'nie zapisuj bez pytania',
    // id
    'tanya sebelum menyimpan',
    'tanya saya sebelum menyimpan',
    'selalu tanya sebelum menyimpan',
    'jangan simpan tanpa bertanya',
    // hi
    'सहेजने से पहले पूछो',
    'सहेजने से पहले पूछें',
    'सहेजने से पहले मुझसे पूछें',
    'बिना पूछे मत सहेजो',
    'बिना पूछे न सहेजें',
    // ar
    'اسأل قبل الحفظ',
    'اسألني قبل الحفظ',
    'اسألني دائما قبل الحفظ',
    'لا تحفظ دون سؤال',
    'لا تحفظ بدون سؤال',
    // ja
    '保存前に確認して',
    '保存する前に確認して',
    '保存前に聞いて',
    '保存する前に聞いて',
    '確認せずに保存しないで',
    // ko
    '저장하기 전에 물어봐',
    '저장하기 전에 물어봐 줘',
    '저장 전에 물어봐',
    '묻지 않고 저장하지 마',
    // zh
    '保存前询问',
    '保存前先问我',
    '保存之前先问我',
    '保存前请问我',
    '不要不问就保存',
  ];
}
