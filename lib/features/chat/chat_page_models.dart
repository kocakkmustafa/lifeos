part of 'chat_page.dart';

/// YENİ-18: sohbet sayfasının oturum içi veri modelleri ([ChatPage] dosyasından
/// taşındı; davranış aynı).
enum _Who { user, assistant }

enum _CardState { idle, busy, done, dismissed }

/// Birden çok aday olduğunda kullanıcıdan seçim beklenen düzelt/sil isteği.
class _PendingEdit {
  _PendingEdit(this.intent, this.candidates);
  final LocalEditIntent intent;
  final List<ChatWrite> candidates;
}

class _Msg {
  _Msg.text(
    this.who,
    this.text, {
    this.deleteId,
    this.retryId,
    this.links = const [],
    this.linkWords = '',
    this.saved = const [],
    this.toErase = false,
  }) : image = null,
       card = null,
       pendingCount = 0;
  _Msg.image(this.image)
    : who = _Who.user,
      text = null,
      deleteId = null,
      retryId = null,
      card = null,
      links = const [],
      linkWords = '',
      saved = const [],
      toErase = false,
      pendingCount = 0;
  _Msg.card(this.card)
    : who = _Who.assistant,
      deleteId = null,
      retryId = null,
      text = null,
      image = null,
      links = const [],
      linkWords = '',
      saved = const [],
      toErase = false,
      pendingCount = 0;
  _Msg.aiOff()
    : who = _Who.assistant,
      deleteId = null,
      retryId = null,
      text = null,
      image = null,
      card = null,
      links = const [],
      linkWords = '',
      saved = const [],
      toErase = false,
      pendingCount = -1;
  _Msg.pendingPrompt(this.pendingCount)
    : who = _Who.assistant,
      deleteId = null,
      retryId = null,
      text = null,
      image = null,
      links = const [],
      linkWords = '',
      saved = const [],
      toErase = false,
      card = null;

  final _Who who;
  final String? text;
  final String? image;
  final _Card? card;
  final int pendingCount;

  /// L2-080: the kinds whose own list this answer leads to, and the words the
  /// person said about the record.
  List<EditKind> links;
  final String linkWords;
  bool opening = false;

  /// The saved records of the story the words can mean (story switch).
  final List<HistoryRecord> saved;

  /// L2-225: the answer leads to the erase Settings has for this person.
  final bool toErase;

  /// A tap on one of [saved] leads into its form, not only to its card.
  bool savedCorrect = false;

  /// Doluysa mesajda "Notu sil" düğmesi çıkar; kullanıcı seçmedikçe bekleyen
  /// not silinmez.
  final String? deleteId;

  /// L2-054: a note that may already be saved; "Send again" processes it
  /// once more as a new card (the person's word, nothing written before
  /// approve).
  final String? retryId;
}

/// LIFE-UI-08b: sağlık kartı satırı; yazma YALNIZ onayda çağrılır.
class _HealthItem {
  _HealthItem({
    required this.rows,
    required this.write,
    this.track,
    this.trackOn,
    this.edit = false,
    this.edits,
    this.showDay = false,
    this.lab,
    this.title,
    this.confirmLabel,
    this.okText,
    this.heading,
  });
  final List<String> rows;

  /// Doluysa kart başlığı (varsayılan "N kayıt çıkardım" yerine).
  final String? heading;

  /// Başarılı yazımdan sonra oturum günlüğüne eklenir (düzelt/sil adayı).
  final ChatWrite? track;

  /// Günü kartta seçilebilen kayıt için [track]'in yerine geçer.
  final ChatWrite Function(DateTime day)? trackOn;

  /// LIFE-UI-08e: silme/düzeltme kartı (başlık, düğme ve sonuç metni özel).
  final bool edit;

  /// Silme/düzeltme kartının hedefi.
  final ChatWrite? edits;

  /// Kart, kaydın yazılacağı günü gösterir.
  final bool showDay;

  /// Tahlil kartında biyobelirtecin adı.
  final String? lab;
  final String? title;
  final String? confirmLabel;
  final String? okText;

  /// true: yazıldı. Onaydan önce ASLA çağrılmaz.
  final Future<bool> Function() write;
}

/// Sohbetteki kayıt adayı kartı: ya AI eylemleri ya da cihazda okunan aday.
class _Card {
  _Card({
    required this.original,
    this.ai,
    this.input,
    this.grant,
    this.candidates,
    this.pendingId,
    this.health,
    this.note,
    Set<int> aiAsk = const {},
    this.aiSource,
    this.recordDay,
    this.part,
    bool askDay = false,
    required this.day,
  }) : _aiAskFirst = aiAsk,
       askDay = askDay || aiAsk.isNotEmpty;
  final String original;

  /// Kartın kaydına ait metin parçası; [original] mesajın tamamıdır.
  final String? part;

  /// Kartı doğuran gönderim; aynı mesajın kartları aynı sayıyı taşır.
  int turn = 0;

  /// Kartın altında gösterilen açıklama (örn. fiş tarihi, görüntü saklanmadı).
  final String? note;
  AiParseResult? ai;

  /// Günü kullanıcının metniyle tutmayan AI eylemleri ve onlara seçilen gün;
  /// seçim onaya kadar değiştirilebilir, öbür satırların günü değişmez.
  final Set<int> _aiAskFirst;

  /// L2-061: the rows asked when the card came, plus every row whose day the
  /// live check asks now (a day picked for one row can leave another row's
  /// day without a source).
  Set<int> get aiAsk {
    final v = aiVerdict;
    return {
      ..._aiAskFirst,
      if (v != null)
        for (final g in v.gaps)
          if (g.field == SourceField.day &&
              !g.blocked &&
              !v.refused.contains(g.row) &&
              ai!.actions[g.row].type != 'unknown')
            g.row,
    };
  }

  final aiPicked = <int, DateTime>{};

  /// L2-061: modelin okuduğu metin ve kişinin kartta onayladığı alanlar.
  final AiAnswerSource? aiSource;

  /// Model satırlarının kaynak denetimi (onaylar dahil, şimdiki hâliyle).
  SourceVerdict? get aiVerdict => ai == null ? null : aiSource?.check(ai!);

  /// Günden başka, kişinin onaylaması gereken alan açık mı?
  bool get sourceOpen {
    final v = aiVerdict;
    if (v == null) return false;
    return v.gaps.any(
      (g) =>
          g.field != SourceField.day &&
          !g.blocked &&
          !v.refused.contains(g.row) &&
          ai!.actions[g.row].type != 'unknown',
    );
  }

  /// Kaydedilebilecek model satırı sayısı (başka para birimi ve modele verilen
  /// emirden gelen satır sayılmaz).
  int get aiSavable {
    final v = aiVerdict;
    final a = ai;
    if (a == null) return 0;
    return [
      for (final (i, x) in a.actions.indexed)
        if (x.type != 'unknown' && (v == null || !v.isBlocked(i))) i,
    ].length;
  }

  final AiInput? input;
  final AiTextGrant? grant;

  /// Günü kullanıcı seçince tarihli hâliyle değişir ([askDay]).
  List<CaptureCandidate>? candidates;

  /// Tahlil değerinin günü; null = gün söylenmedi (bugün) ya da soruluyor.
  DateTime? recordDay;

  /// Geçmiş günün ruh hâli değişecek: ikinci onayda [replaceMood] ile yazılır.
  MoodReplaceNeeded? moodSwap;

  /// Metindeki gün çözülemedi: kart gün seçtirir, seçilmeden onaylanamaz.
  final bool askDay;
  bool get dayMissing =>
      aiAsk.any((i) => !aiPicked.containsKey(i)) ||
      (askDay &&
          (health != null
              ? recordDay == null
              : candidates?.any((x) => x.date == null) ?? false));

  /// The person looked at an amount that was read from a photo but is not
  /// certain. Until then the card cannot be approved.
  bool amountSeen = false;
  bool amountUnsure(CaptureCandidate x) =>
      !amountSeen &&
      x.amount != null &&
      x.provenance.source == CaptureSource.photoOcr &&
      !(x.provenance.confidence >= CaptureCandidate.reviewThreshold);
  bool get amountOpen => candidates?.any(amountUnsure) ?? false;
  final _HealthItem? health;
  final String? pendingId;

  /// L2-056: the raw draft this card came from (set when it is shown).
  String? draftId;
  final DateTime day;
  _CardState state = _CardState.idle;
  String? result;

  /// Yazım başladı: sonrasında hata olursa kısmi yazım olabilir; aynı kart
  /// bir daha onaylanmaz (çift kayıt olmasın).
  bool applyStarted = false;

  /// L2-054: records this card wrote (record kinds only); its undo erases
  /// exactly these.
  List<ChatWrite> writes = const [];

  /// Its undo runs; the undo button is off.
  bool undoing = false;

  /// The last undo did not finish; its words are shown as an error.
  bool undoError = false;

  /// The card's records still on record in this session.
  List<ChatWrite> undoable(List<ChatWrite> live) => [
    for (final w in writes)
      if (live.contains(w)) w,
  ];

  int get count => health != null
      ? 1
      : ai != null
      ? ai!.actions.where((a) => a.type != 'unknown').length
      : candidates!.length;
}

/// Silme "Silindi" ile bitmedi; [text] kartta gösterilir.
class _EraseNotDone implements Exception {
  const _EraseNotDone(this.text);
  final String text;
}
