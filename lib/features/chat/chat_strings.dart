// LIFE-UI-01 — LifeOS sohbet sayfası metinleri.
//
// ARB'ye YAZILMAZ (17 dosya maliyeti LIFE-UX-05/UI-09 çatısındadır; Nehir
// metinleriyle aynı desen). TR varsayılan, EN yedek. Tuval kaynağı: Kayit
// (sohbet) ve Durum2 (yapay zekâ kapalı) panoları.
import 'package:flutter/widgets.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/chat/chat_session_writes.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';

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
        'kaydeder. Kayıtların hakkında soru sormak için de buraya '
        'yazabilirsin.',
    'Write, say or photograph what you did today; LifeOS records it. You can '
        'also ask about your records here.',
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

  // Yerel ayrıştırıcı (LIFE-UI-08a): AI kapalıyken cihazda tanıma.
  String _kind(CandidateKind k) => switch (k) {
    CandidateKind.water => _s('su', 'water'),
    CandidateKind.sleep => _s('uyku', 'sleep'),
    CandidateKind.expense => _s('harcama', 'expense'),
    CandidateKind.income => _s('gelir', 'income'),
    CandidateKind.mood => _s('ruh hâli', 'mood'),
    _ => _s('kayıt', 'record'),
  };
  String _example(CandidateKind k) => switch (k) {
    CandidateKind.water => _s('500 ml su içtim', 'drank 500 ml water'),
    CandidateKind.sleep => _s('7 saat uyudum', 'slept 7 hours'),
    CandidateKind.expense => _s('120 TL market', '120 TL groceries'),
    CandidateKind.income => _s('3000 TL maaş', '3000 TL salary'),
    CandidateKind.mood => _s('ruh halim 4', 'mood 4'),
    _ => '',
  };

  /// Miktar belirsizken sorulan kısa soru; varsayılan miktar uydurulmaz.
  String askAmount(List<CandidateKind> kinds) {
    final names = kinds.map(_kind).join(', ');
    final ex = kinds.map(_example).where((e) => e.isNotEmpty).join(' / ');
    return _s(
      'Bunu kaydetmek için tam miktar lazım ($names). Hiçbir kayıt '
          'yazmadım; miktarla yeniden yazar mısın? Örnek: $ex',
      'I need the exact amount to record this ($names). No record was '
          'saved; could you write it again with the amount? Example: $ex',
    );
  }

  // LIFE-UI-08b: tahlil değeri ve ilaç alındı (sağlık verisi; tıbbi yorum yok).
  String rawLine(String raw) => _s('Yazdığın: “$raw”', 'You wrote: “$raw”');
  String get hedgeNote => _s(
    'İfade belirsiz görünüyor (olumsuz, geçmiş ya da gelecek olabilir). '
        'Ham metne bakıp yalnız doğruysa onayla.',
    'The wording looks uncertain (negated, past or future?). Check the raw '
        'text and approve only if it is right.',
  );
  String labRow(LabCandidate c, String value) {
    final unitNote = c.unitFromText
        ? ''
        : _s(
            ' (birim yazılmadı; ${c.unit} olarak kaydedilir)',
            ' (no unit written; saved as ${c.unit})',
          );
    return _s(
      'Tahlil: ${c.markerName} = $value ${c.unit}$unitNote · tarih: bugün',
      'Lab value: ${c.markerName} = $value ${c.unit}$unitNote · date: today',
    );
  }

  String askLab(List<LabAsk> asks) {
    final parts = [
      for (final a in asks)
        switch (a.reason) {
          LabAskReason.noValue => _s(
            '${a.markerName}: değer yazılmamış',
            '${a.markerName}: no value written',
          ),
          LabAskReason.ambiguousNumber => _s(
            '${a.markerName}: sayı net değil (ondalık ayracı?)',
            '${a.markerName}: the number is unclear (decimal separator?)',
          ),
          LabAskReason.unitMismatch => _s(
            '${a.markerName}: birim ${a.canonicalUnit} değil; birim '
                'çevirmiyorum',
            '${a.markerName}: the unit is not ${a.canonicalUnit}; I do not '
                'convert units',
          ),
        },
    ];
    return _s(
      'Tahlil kaydı için değer ve birim net olmalı. Hiçbir kayıt yazmadım. '
          '${parts.join('; ')}. Örnek: hemoglobin 13,5 g/dL',
      'A lab record needs a clear value and unit. Nothing was saved. '
          '${parts.join('; ')}. Example: hemoglobin 13.5 g/dL',
    );
  }

  // LIFE-UI-08c: ilaç/takviye planı ve alışkanlık (tıbbi yorum yok).
  String _timing(List<String> t) => t
      .map(
        (e) => switch (e) {
          'morning' => _s('sabah', 'morning'),
          'noon' => _s('öğle', 'noon'),
          _ => _s('akşam', 'evening'),
        },
      )
      .join(', ');
  String medRow(MedPlanCandidate m) {
    final kind = m.type == 'supplement'
        ? _s('Takviye', 'Supplement')
        : _s('İlaç', 'Medication');
    final freq = m.frequency == 'weekly'
        ? _s('haftalık', 'weekly')
        : _s('günlük', 'daily');
    final timing = m.timing.isEmpty ? '' : ' · ${_timing(m.timing)}';
    return _s(
      '$kind planı: ${m.name} · ${m.dose} · $freq$timing · başlangıç: bugün',
      '$kind plan: ${m.name} · ${m.dose} · $freq$timing · start: today',
    );
  }

  String medExists(String name) => _s(
    '$name planında zaten var; yeniden eklenmedi.',
    '$name is already in your plan; not added again.',
  );
  String habitAddRow(HabitAddCandidate h) {
    final f = h.weeklyTarget == null
        ? _s('her gün', 'daily')
        : _s('haftada ${h.weeklyTarget} gün', '${h.weeklyTarget} days a week');
    return _s('Yeni alışkanlık: ${h.name} · $f', 'New habit: ${h.name} · $f');
  }

  String habitExists(String name) => _s(
    '$name alışkanlığı zaten var; yeniden eklenmedi.',
    'The habit $name already exists; not added again.',
  );
  String habitDoneRow(HabitDoneCandidate d) => _s(
    'Alışkanlık yapıldı: ${d.habitName} · tarih: bugün',
    'Habit done: ${d.habitName} · date: today',
  );
  String habitAlreadyDone(String name) => _s(
    '$name bugün zaten işaretli; bir şey yazmadım.',
    '$name is already checked today; I wrote nothing.',
  );
  String goalRow(GoalCandidate g) {
    final u = g.unit.isEmpty ? '' : ' ${g.unit}';
    final t = g.target == g.target.roundToDouble()
        ? g.target.toInt().toString()
        : g.target.toString();
    return _s(
      'Yeni hedef: ${g.title} · hedef değer: $t$u · alan: yaşam',
      'New goal: ${g.title} · target: $t$u · area: life',
    );
  }

  String goalExists(String t) => _s(
    '$t hedefi planda zaten var; yeniden eklenmedi.',
    'The goal $t is already in the plan; not added again.',
  );
  String get goalNoPlan => _s(
    'Aktif bir çeyrek planı yok; hedef için önce plan oluştur '
        '(ör. 2026 Q4 planı oluştur). Bir şey yazmadım.',
    'There is no active quarterly plan; create one first '
        '(e.g. create 2026 Q4 plan). I wrote nothing.',
  );
  String get goalPlanFull => _s(
    'Aktif planda 4 hedef dolu; yenisini eklemedim.',
    'The active plan already has 4 goals; I did not add another.',
  );
  String planRow(QuarterPlanCandidate p) => _s(
    'Çeyrek planı: ${p.title} · ${_qRange(p)}',
    'Quarterly plan: ${p.title} · ${_qRange(p)}',
  );
  String _qRange(QuarterPlanCandidate p) {
    const m = [
      ['Oca', 'Mar', 'Jan', 'Mar'],
      ['Nis', 'Haz', 'Apr', 'Jun'],
      ['Tem', 'Eyl', 'Jul', 'Sep'],
      ['Eki', 'Ara', 'Oct', 'Dec'],
    ];
    final r = m[p.quarter - 1];
    return _s('${r[0]}–${r[1]} ${p.year}', '${r[2]}–${r[3]} ${p.year}');
  }

  String planExists(String t) => _s(
    '$t için plan (ya da çakışan bir plan) zaten var; yeniden eklenmedi.',
    'A plan for $t (or an overlapping one) already exists; not added again.',
  );
  String gratitudeRow(GratitudeCandidate g, int line) => _s(
    'Şükran günlüğü (bugün, $line. satır): ${g.text}',
    'Gratitude journal (today, line $line): ${g.text}',
  );
  String get gratitudeFull => _s(
    'Bugünün şükran günlüğünde 3 satır dolu; üzerine yazmadım.',
    'Today’s gratitude journal already has 3 lines; I did not overwrite.',
  );
  String get gratitudeExists => _s(
    'Bu satır bugünün şükran günlüğünde zaten var; yeniden eklenmedi.',
    'That line is already in today’s gratitude journal; not added again.',
  );
  String mixedLife(List<String> parts) => _s(
    'Tek mesajda birden çok kayıt var; hiçbirini yazmadım. Şunları ayrı '
        'ayrı yazar mısın: ${parts.map((e) => '«$e»').join(' · ')}',
    'There is more than one entry in one message; I wrote none. Please send '
        'these separately: ${parts.map((e) => '«$e»').join(' · ')}',
  );
  String askLife(List<LifeAsk> asks) {
    final parts = [
      for (final a in asks)
        switch (a.reason) {
          LifeAskReason.medNoDose => _s(
            '${a.name.isEmpty ? 'İlaç' : a.name}: doz yazılmamış',
            '${a.name.isEmpty ? 'Medication' : a.name}: no dose written',
          ),
          LifeAskReason.medNoName => _s('ilaç adı yazılmamış', 'no name'),
          LifeAskReason.medNoFrequency => _s(
            '${a.name}: sıklık yazılmamış (her gün / haftada)',
            '${a.name}: no frequency written (daily / weekly)',
          ),
          LifeAskReason.habitNoName => _s(
            'alışkanlık adı yazılmamış',
            'no habit name written',
          ),
          LifeAskReason.habitNoWeeklyCount => _s(
            '${a.name}: haftada kaç gün (1-7)?',
            '${a.name}: how many days a week (1-7)?',
          ),
          LifeAskReason.habitNotFound => _s(
            'bu adda bir alışkanlık bulamadım',
            'I could not find a habit with that name',
          ),
          LifeAskReason.goalNoName => _s(
            'hedef adı yazılmamış',
            'no goal name written',
          ),
          LifeAskReason.goalNoTarget => _s(
            '${a.name}: hedef değeri tek bir sayı olarak yazılmamış '
                '(ör. 12 kitap)',
            '${a.name}: the target is not written as a single number '
                '(e.g. 12 books)',
          ),
          LifeAskReason.planNoQuarter => _s(
            'hangi çeyrek? (ör. 2026 Q4 planı oluştur)',
            'which quarter? (e.g. create 2026 Q4 plan)',
          ),
          LifeAskReason.gratitudeNoText => _s(
            'şükran metni yazılmamış (ör. şükran: ailem sağlıklı)',
            'no gratitude text written (e.g. gratitude: my family is well)',
          ),
        },
    ];
    return _s(
      'Kayıt için eksik bilgi var. Hiçbir kayıt yazmadım. ${parts.join('; ')}. '
          'Örnek: günde 1 kez 500 mg metformin ekle · alışkanlık ekle: yürüyüş',
      'Some details are missing. Nothing was saved. ${parts.join('; ')}. '
          'Example: add metformin 500 mg every day · add habit: walking',
    );
  }

  // LIFE-UI-08d — PSS-10 sohbet akışı (madde sözü ARB'de; burada yalnız akış)
  String pssIntro(String scale) => _s(
    'PSS-10: son bir ayı düşün. 10 soru soracağım; her birine 0–4 arası bir '
        'sayıyla ya da kelimeyle yanıt ver ($scale). Bırakmak için "iptal" yaz. '
        'Bu bir tanı ya da tıbbi yorum değildir.',
    'PSS-10: think about the last month. I will ask 10 questions; answer each '
        'with a number 0–4 or with the words ($scale). Write "cancel" to stop. '
        'This is not a diagnosis or medical interpretation.',
  );
  String pssQuestion(int n, String text) =>
      _s('Soru $n/10: $text', 'Question $n/10: $text');
  String get pssInvalid => _s(
    'Bunu yanıt olarak anlayamadım; bir şey kaydetmedim. 0–4 arası bir sayı ya '
        'da seçenek yaz. Aynı soruyu yeniden soruyorum.',
    'I could not read that as an answer; nothing was saved. Write a number '
        '0–4 or one of the options. Asking the same question again.',
  );
  String get pssCancelled => _s(
    'PSS-10 iptal edildi. Hiçbir şey kaydedilmedi.',
    'PSS-10 cancelled. Nothing was saved.',
  );
  String pssCardTitle(int total) => _s(
    'PSS-10 tamamlandı. Toplam: $total/40. Onaylarsan kaydediyorum:',
    'PSS-10 complete. Total: $total/40. I will save it once you approve:',
  );
  String pssRow(int n, int answer, String label) =>
      _s('Madde $n: $answer ($label)', 'Item $n: $answer ($label)');
  String pssTotalRow(int total) => _s(
    'Toplam: $total/40 (4., 5., 7. ve 8. madde ters puanlanır)',
    'Total: $total/40 (items 4, 5, 7 and 8 are reverse-scored)',
  );

  // LIFE-UI-08e: düzelt / sil (yalnız bu oturumda sohbetle yazılanlar).
  String kindName(EditKind k) => switch (k) {
    EditKind.med => _s('ilaç/takviye planı', 'medication/supplement plan'),
    EditKind.habit => _s('alışkanlık', 'habit'),
    EditKind.goal => _s('hedef', 'goal'),
    EditKind.gratitude => _s('şükran satırı', 'gratitude line'),
    EditKind.water => _s('su kaydı', 'water record'),
    EditKind.sleep => _s('uyku kaydı', 'sleep record'),
    EditKind.expense => _s('harcama kaydı', 'expense record'),
    EditKind.income => _s('gelir kaydı', 'income record'),
    EditKind.mood => _s('ruh hâli kaydı', 'mood record'),
    EditKind.lab => _s('tahlil kaydı', 'lab record'),
    EditKind.plan => _s('çeyrek planı', 'quarterly plan'),
    _ => _s('kayıt', 'record'),
  };
  String get editBulk => _s(
    'Toplu silme yapmam. Tek tek söyle (ör. «son ilacı sil») ya da tüm '
        'veriyi Ayarlar\'dan sil. Hiçbir şeyi silmedim.',
    'I do not bulk-delete. Name one record (e.g. “delete the last '
        'medication”) or erase all data in Settings. I deleted nothing.',
  );
  String get editLastUntracked => _s(
    'En son yazdığım kayıt sohbetten silinemeyen bir türde (su, uyku, '
        'harcama, ruh hâli, tahlil…); başka bir kaydı silmedim. İlgili '
        'ekrandan sil. Hiçbir şeyi değiştirmedim.',
    'The last record I wrote is of a kind I cannot delete from chat (water, '
        'sleep, expense, mood, labs…); I deleted nothing else. Please delete '
        'it on its screen. I changed nothing.',
  );
  String get editMulti => _s(
    'Birden çok tür yazdın; hangisini? Tek türü adıyla söyle. Hiçbir şeyi '
        'değiştirmedim.',
    'You named more than one kind; which one? Say a single kind. I changed '
        'nothing.',
  );
  String get editNeedKind => _s(
    'Neyi düzelteyim? Türünü yaz (ör. «hedefi 12 yap», «ilacı 10 mg yap»). '
        'Hiçbir şeyi değiştirmedim.',
    'What should I fix? Name the kind (e.g. “make the goal 12”, “make the '
        'dose 10 mg”). I changed nothing.',
  );
  String editUnsupported(EditKind k, EditOp op) => _s(
    'Sohbetten ${kindName(k)} ${op == EditOp.delete ? 'silemiyorum' : 'düzeltemiyorum'}: '
        'bu kayıt birden çok yere yazıldığı için güvenle geri alınamıyor. '
        'İlgili ekrandan kendin ${op == EditOp.delete ? 'sil' : 'düzelt'}. '
        'Hiçbir şeyi değiştirmedim.',
    'I cannot ${op == EditOp.delete ? 'delete' : 'fix'} a ${kindName(k)} from '
        'chat: it is written to several places and cannot be reversed '
        'safely. Please ${op == EditOp.delete ? 'delete' : 'fix'} it on its '
        'screen. I changed nothing.',
  );
  String editNone(EditKind k) => _s(
    'Bu oturumda sohbetle yazdığım ${k == EditKind.any ? 'silinebilir bir kayıt' : kindName(k)} '
        'bulamadım. Hiçbir şeyi değiştirmedim.',
    'I found no ${k == EditKind.any ? 'editable record' : kindName(k)} that I '
        'wrote from chat in this session. I changed nothing.',
  );
  String editWrite(ChatWrite w) {
    final d = w.kind == EditKind.med && w.dose.isNotEmpty ? ' · ${w.dose}' : '';
    final t = w.kind == EditKind.goal && w.target != null
        ? ' · ${_n(w.target!)}${w.unit.isEmpty ? '' : ' ${w.unit}'}'
        : '';
    return '${kindName(w.kind)}: ${w.label}$d$t';
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  String editChoose(List<ChatWrite> list, EditOp op) => _s(
    'Birden çok kayıt var; hangisini ${op == EditOp.delete ? 'silmemi' : 'düzeltmemi'} '
        'istersin? Numara ya da ad yaz (vazgeçmek için «iptal»):\n'
        '${[for (var i = 0; i < list.length; i++) '${i + 1}) ${editWrite(list[i])}'].join('\n')}',
    'There is more than one record; which should I '
        '${op == EditOp.delete ? 'delete' : 'fix'}? Reply with a number or '
        'name (or “cancel”):\n'
        '${[for (var i = 0; i < list.length; i++) '${i + 1}) ${editWrite(list[i])}'].join('\n')}',
  );
  String get editChoiceDropped => _s(
    'Seçim anlaşılmadı; hiçbir şeyi değiştirmedim. İstersen yeniden söyle.',
    'I did not understand the choice; I changed nothing. Say it again if '
        'you like.',
  );
  String get editCancelled => _s(
    'Tamam, vazgeçildi; hiçbir şeyi değiştirmedim.',
    'Okay, cancelled; I changed nothing.',
  );
  String get editChanged => _s(
    'Bu kayıt artık yok ya da sonradan değişmiş; dokunmadım.',
    'That record is gone or changed since; I did not touch it.',
  );
  String get editHabitHasLogs => _s(
    'Bu alışkanlığın işaretlenmiş günleri var; silmek onları da yok eder ve '
        'geri alınamaz. Alışkanlıklar ekranından sil. Dokunmadım.',
    'This habit has checked days; deleting would erase them irreversibly. '
        'Delete it from the Habits screen. I did not touch it.',
  );
  String get editGoalProgress => _s(
    'Bu hedefte ilerleme var; silmek onu da yok eder. Hedefler ekranından '
        'sil. Dokunmadım.',
    'This goal has progress; deleting would erase it. Delete it from the '
        'Goals screen. I did not touch it.',
  );
  String get editNeedDose => _s(
    'Yeni doz ve birimi yaz (ör. «ilacı 10 mg yap»). Hiçbir şeyi '
        'değiştirmedim.',
    'Write the new dose with a unit (e.g. “make the dose 10 mg”). I changed '
        'nothing.',
  );
  String get editNeedNumber => _s(
    'Yeni değeri tek bir sayı olarak yaz (ör. «hedefi 12 yap»). Hiçbir şeyi '
        'değiştirmedim.',
    'Write the new value as a single number (e.g. “make the goal 12”). I '
        'changed nothing.',
  );
  String get editDeleteTitle => _s(
    'Şu kaydı silmemi onaylıyor musun? Geri alınamaz:',
    'Do you confirm deleting this record? It cannot be undone:',
  );
  String get editFixTitle => _s(
    'Şu değişikliği yapmamı onaylıyor musun?',
    'Do you confirm this change?',
  );
  String get confirmDelete => _s('Sil', 'Delete');
  String get confirmFix => _s('Değiştir', 'Change');
  String get cancelEdit => _s('Vazgeç', 'Cancel');
  String get deletedOk => _s('Silindi.', 'Deleted.');
  String get fixedOk => _s('Değiştirildi.', 'Changed.');
  String get editNotDone => _s(
    'Değişiklik yapılmadı: kayıt artık yok ya da sonradan değişmiş.',
    'Nothing changed: the record is gone or changed since.',
  );
  String delRow(ChatWrite w) =>
      _s('Silinecek: ${editWrite(w)}', 'To delete: ${editWrite(w)}');
  String get healthDeleteNote => _s(
    'Sağlık verisi: ilaç planından kalıcı silinir. Bu bir tıbbi öneri '
        'değildir; ilacı bırakmak için hekimine danış.',
    'Health data: removed permanently from your medication plan. This is not '
        'medical advice; talk to your doctor before stopping a medication.',
  );
  String fixRow(ChatWrite w, String to) => _s(
    'Değişecek: ${editWrite(w)} → $to',
    'Will change: ${editWrite(w)} → $to',
  );
}
