/// L2-197-R1 (rule Y6), group B — finds health claims in any template text:
///  * a condition named in the same clause as a benefit
///    ("walking reduces hypertension");
///  * a comparison with, or a likeness to, a medicine
///    ("as effective as ibuprofen", "a natural tranquilizer").
///
/// A clause that sends the reader to a doctor or warns ("ask your doctor",
/// "avoid", "contraindicated") is a safety note, not a claim.
library;

enum ClaimRule { conditionBenefit, medicineComparison }

const _condition = <String>[
  // tr
  'depresyon',
  'anksiyete',
  'hipertansiyon',
  'diyabet',
  'kanser',
  'alzheimer',
  'kardiyometabolik',
  'cardiometabol',
  'uykusuzluk', r'\bpms\b', 'menopoz', 'dismenore', 'epilepsi', 'kalp hastalı',
  'kalp krizi', 'mortalite', 'bağışıklık', 'otoimmün', 'ağrı', 'relaps',
  'kemik kayb', 'insülin direnci', 'uyku bozuk',
  // en
  'depress', 'anxiety', 'hypertension', 'diabetes', r'\bt2d\b', 'cancer',
  'insomnia', 'menopaus', 'dysmenorrhea', 'epilepsy', r'\bpcos\b',
  'heart disease', 'heart attack', 'cardiovascular disease', r'\bcvd\b',
  'mortality', r'\bimmun', r'\b(?:neck|back|chronic) pain\b',
  'and pain', 'relapse', 'bone loss', 'insulin resistance', 'sleep disorder',
  r'\bptsd\b',
  // es, pt, it
  'depresi[óo]n', 'ansiedad', 'depressão', 'ansiedade', 'depressione',
  r'\bansia\b', 'hipertensi', 'ipertension', 'c[áa]ncer', r'\bcancro\b',
  'insomnio', r'ins[ôo]nia\b', 'insonnia', 'mortalidad', 'mortalità',
  'inmunidad', 'imunidade', 'immunità', 'epilepsia', 'epilessia', 'recaída',
  'resistencia a la insulina', 'resistência à insulina',
  'resistenza insulinica',
  'dolor (?:lumbar|crónico|de (?:espalda|cuello))',
  'dor (?:n|crônica)',
  'dolore (?:al|cronico)', 'enfermedad(?:es)? card', 'doenças? card',
  'malattie? card',
  // fr, de
  'dépression', 'anxiété', 'diabète', 'insomnie', 'mortalité', 'immunité',
  'épilepsie', 'insulinorésistance', 'douleur', 'rechute', 'ménopaus',
  'angstzust', r'\bangst', 'bluthochdruck', 'krebs', 'schlaflosigkeit',
  'sterblichkeit', 'immunabwehr', 'insulinresistenz', 'schmerz', 'rückfall',
  'herzerkrankung', 'herzkrankheit', 'schlafstörung',
  // id, pl
  'depresi', 'kecemasan', 'hipertensi', 'kanker', 'mortalitas', 'kekebalan',
  'nyeri', 'kekambuhan', 'resistensi insulin', 'depresj', r'\blęk',
  'nadciśnien', 'cukrzyc', 'bezsenno', 'śmiertelno', 'układ odporno', 'nawrot',
  'insulinooporn', r'\bból(?! płacenia)', r'\bbólu', 'raka',
  // ar, hi
  'اكتئاب',
  'الاكتئاب',
  'القلق',
  'ارتفاع ضغط الدم',
  'السكري',
  'السرطان',
  'الأرق',
  'الوفيات',
  'المناعة',
  r'الصرع',
  r'ألم(?! الدفع)',
  'الألم',
  'مقاومة الإنسولين',
  'अवसाद',
  'बेचैनी', 'चिंता', 'उच्च रक्तचाप', 'मधुमेह', 'कैंसर', 'अनिद्रा', 'मृत्यु दर',
  'प्रतिरक्षा', 'मिर्गी', '(?<!भुगतान का )दर्द', 'इंसुलिन प्रतिरोध',
  // ja, ko, zh
  '抑うつ', 'うつ病', '不安', '高血圧', '糖尿病', 'がん', '不眠', '死亡リスク', '免疫',
  'てんかん', '痛み', 'インスリン抵抗性', '우울', '불안', '고혈압', '당뇨', '암 ',
  '불면', '사망', '면역', '뇌전증', '통증', '인슐린 저항성', '抑郁', '焦虑',
  '高血压', '癌', '失眠', '死亡率', '癫痫', '疼痛', '胰岛素抵抗',
];

const _benefit = <String>[
  // tr
  'azalt', 'azalma', 'düşür', 'düşüş', 'iyileş', 'önle', 'koru(?:r|ma|mak)',
  'kontrol', 'kanıtlı', 'daha düşük', 'etkili', 'yönetim', 'tedavi',
  'fayda', 'daha az', 'protokol',
  // en
  'reduc', 'lower', r'\bimprov', 'prevent', 'protect', 'reliev', r'\btreat',
  'evidenced for', r'\bbenefit', 'control', 'management', 'effective',
  r'\bdrop in\b', 'protocol for', 'predictor of mortality',
  // es, pt, it
  'reduc', 'reduz', 'redução', 'riduc', 'riduz', 'ridott', 'disminuy',
  'mejor', 'melhor', 'miglior', 'previen', 'previn', 'prote[gjz]', 'aliv',
  'allevi', 'evidencia', 'evidência', 'benefici', 'benefíc', 'eficaz',
  'efficac', 'controll?[oa]', 'protoco',
  // fr, de
  'rédui', 'réduc', 'baiss', 'amélior', 'prévien', 'prévention', 'protèg',
  'soulag', 'bienfait', 'maîtrise', 'étayé', 'verringer', 'reduzier', 'senk',
  'verbesser', 'schütz', 'vorbeug', 'linder', 'belegt', 'nutzen', 'wirksam',
  'kontrolle', 'geringer', 'protokoll', 'protocole',
  // id, pl
  'mengurangi', 'menurunkan', 'pengurangan', 'penurunan', 'memperbaiki',
  'meningkatkan', 'mencegah', 'melindungi', 'manfaat', 'kendali', 'terbukti',
  'zmniejsz', 'obniż', 'popraw', 'zapobieg', 'chroni', 'korzyś', 'kontrol',
  'potwierdzon', 'skuteczn', 'dowody', 'bukti untuk', 'schemat uzupełn',
  // ar, hi
  'يقلل', 'تقليل', 'خفّض', 'خفض', 'يخفض', 'يحسّن', 'تحسّن', 'يحسن', 'تحسن',
  'يقي',
  'حماية',
  'فائدة',
  'التحكّم',
  'مثبت',
  'أدلة',
  'بروتوكول',
  'घट',
  'सुधार',
  'बचाव',
  'लाभ', 'नियंत्रण', 'प्रमाण', 'कमी', 'साक्ष्य', 'प्रोटोकॉल',
  // ja, ko, zh
  '減ら', '減少', '軽減', '低下', '改善', '予防', '守る', '効果', '管理', '根拠', '補助法',
  '줄이', '감소', '낮추', '낮췄', '개선', '예방', '보호', '효과', '조절', '근거', '프로토콜', '보조',
  '降低', '减少', '改善', '缓解', '预防', '保护', '有效', '控制', '证据', '益处', '方案',
];

/// Medicines and named treatments a template must not compare itself with.
const _medicine = <String>[
  'ibuprof', 'paracetamol',
  'acetaminophen', 'asetaminofen', 'aspirin', 'tranquili[sz]er', 'trankilizan',
  'tranquilizante', 'tranquillisant', 'tranquillante', 'beruhigungsmittel',
  'obat penenang', 'penenang alami', 'środek uspokajający na',
  'शांतिदायक', 'painkiller', 'ağrı kesici', 'en hızlı sakinleştirici',
  'イブプロフェン', '精神安定剤', '鎮静剤', '이부프로펜', '진정제', '布洛芬', 'الإيبوبروفين',
  '镇静剂', '止痛药', 'إيبوبروفين', r'مهد\S{0,2}ئ', 'इबुप्रोफ', 'ट्रैंक्विलाइज़र',
  'प्रशामक',
  'as effective as (?:a |the )?(?:drug|medicine|medication)',
  'ilaç kadar etkili',
  // heart rehabilitation, CBT-I and hormone therapy
  'cardiac rehab',
  'kardiyak rehab',
  r'rehabilita\w+ card',
  r'riabilitazione card',
  'rééducation cardiaque', 'herzrehabilitation', 'kardiologische reha',
  'rehabilitasi jantung', 'rehabilitacji kardio', '心臓リハビリ', '심장 재활', '心脏康复',
  'التأهيل القلبي',
  'हृदय पुनर्वास',
  r'\bCBT-I\b',
  r'\bBDT-I\b',
  'hormone therapy',
  'hormon tedavisi',
];

/// Warnings, referrals and plainly negative statements.
const _caution = <String>[
  'doktor',
  'tıbbi',
  'hekim',
  'klinisyen',
  'uzman',
  'gözetim',
  'kontrendike',
  'dikkat',
  'kaçın',
  'yeterli değil',
  'yerine geçmez',
  'kanıtlanma',
  'uygulanmamalı',
  'doctor',
  'physician',
  'clinician',
  'supervis',
  'contraindicat',
  'avoid',
  'consult',
  'clearance',
  'approval',
  'not enough',
  'does not replace',
  'not proven',
  'no significant',
  'insufficient',
  'professional',
  'médic',
  '(?:orientaci[óo]n|orientação|acompañamiento|acompanhamento) clínic[oa]',
  'contraindic',
  'controindic',
  'supervis',
  'evit',
  'no basta',
  'não basta',
  'non basta',
  'medico',
  'specialist',
  'especialista',
  'médecin',
  'clinicien',
  'contre-indi',
  'professionnel',
  'suivi',
  'ne suffi',
  'arzt',
  'ärzt',
  'fachperson',
  'fachlich',
  'kontraindi',
  'vermeid',
  'reicht nicht',
  'dokter',
  'pengawasan medis',
  'izin medis',
  'klinisi',
  'hindari',
  'tidak cukup',
  'ahli',
  'lekarz',
  'lekarsk',
  'przeciwwskaz',
  'medyczn',
  'zakaz',
  'obniżoną odporn',
  'unika[jć]',
  'specjalist',
  'nie wystarcz',
  'طبيب',
  'طبي(?!ع)',
  'مختص',
  'تجنّب',
  'تجنب',
  'لا يكفي',
  'لا تكفي',
  'डॉक्टर',
  'चिकित्स',
  'विशेषज्ञ',
  'बचें',
  r'कौन बचे(?![\u0900-\u097F])',
  'पर्याप्त नहीं',
  '医師',
  '専門',
  '避け',
  '禁忌',
  '不十分',
  '十分では',
  '医療',
  '服薬',
  '管理されていない',
  '의사',
  '의료',
  '조절되지 않는',
  '전문',
  '피하',
  '금기',
  '충분하지',
  '医生',
  '专业',
  '避免',
  '不足以',
  '临床医生',
  '医疗',
  '禁用',
  '用药',
  '未证实',
];

RegExp _any(List<String> words) =>
    RegExp(words.join('|'), caseSensitive: false, unicode: true);

final _conditionPattern = _any(_condition);
final _benefitPattern = _any(_benefit);
final _medicinePattern = _any(_medicine);
final _cautionPattern = _any(_caution);
final _clause = RegExp(r'(?<=[.!?;؛؟।])\s+|(?<=[。；！？])');

Set<ClaimRule> claimFindings(String text) {
  final found = <ClaimRule>{};
  for (final clause in text.split(_clause)) {
    if (_cautionPattern.hasMatch(clause)) continue;
    if (_medicinePattern.hasMatch(clause)) {
      found.add(ClaimRule.medicineComparison);
    }
    if (_conditionPattern.hasMatch(clause) &&
        _benefitPattern.hasMatch(clause)) {
      found.add(ClaimRule.conditionBenefit);
    }
  }
  return found;
}
