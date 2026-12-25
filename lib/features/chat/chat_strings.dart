// LIFE-UI-01 / LIFE-UI-09 — LifeOS sohbet sayfası metinleri.
//
// Metinler ARB'de (anahtar öneki `chat`); bu sınıf yalnız çağıran API'sini
// korur ve değişken parçaları (tür adı, liste, birim) birleştirir. Yerel
// ayrıştırıcı yalnız TR/EN anladığı için örnek komutlar diğer dillerde
// İngilizce kalır.
import 'package:flutter/widgets.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart'
    show ActivityCategory, ActivityStatus;
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/chat/chat_session_writes.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/features/chat/local_lifestyle_intent.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_units.dart';

class ChatStrings {
  const ChatStrings(this.l);

  final AppLocalizations l;

  static ChatStrings of(BuildContext context) =>
      ChatStrings(AppLocalizations.of(context)!);

  String get title => 'LifeOS';
  String get close => l.chatClose;

  /// Silik rehber cümle (örnek ya da öneri DEĞİL).
  String get guide => l.chatGuide;

  String get hint => l.chatHint;

  /// Kayıt satırındaki miktar + birim, gösterim anındaki dille (`7 h`,
  /// `7 sa`, `2,500 ml`, `2.500 ml`); saklanan birim kodu çevrilir.
  String amount(double v, String? unit) => lifeAmountWithUnit(l, v, unit);
  String get hintAiOff => l.chatHintAiOff;

  // Yapay zekâ kapalı (D2)
  String get aiOffTitle => l.chatAiOffTitle;
  String get aiOffBody => l.chatAiOffBody;
  String pending(int n) => l.chatPending(n);
  String pendingReady(int n) => l.chatPendingReady(n);
  String get processNow => l.chatProcessNow;

  // Ekle (+) menüsü
  String get add => l.chatAdd;
  String get photo => l.chatPhoto;
  String get receipt => l.chatReceipt;
  String get gallery => l.chatGallery;
  String get photoReceived => l.chatPhotoReceived;
  String get photoLost => l.chatPhotoLost;

  // L2-057: the temporary chat.
  String get temporaryStart => l.chatTemporaryStart;
  String get temporaryEnd => l.chatTemporaryEnd;
  String get temporaryBanner => l.chatTemporaryBanner;
  String get temporaryToPhone => l.chatTemporaryToPhone;
  String get temporaryToAi => l.chatTemporaryToAi;
  String get notKept => l.chatTemporaryNotKept;

  // Ses
  String get voiceStart => l.chatVoiceStart;
  String get voiceStop => l.chatVoiceStop;
  String get send => l.chatSend;

  // Onay kartı
  String candidates(int n) => l.chatCandidates(n);
  String get approve => l.chatApprove;
  String get fix => l.chatFix;
  String applied(int n) => l.chatApplied(n);
  String get nothingApplied => l.chatNothingApplied;
  String get fixHint => l.chatFixHint;
  String get fixKeptPending => l.chatFixKeptPending;
  String get deleteNote => l.chatDeleteNote;
  String get sendNoteAgain => l.chatSendNoteAgain;
  String pendingMaybeSaved(String text) => l.chatPendingMaybeSaved(text);
  String get undo => l.stripUndo;
  String undone(int n) => l.chatUndone(n);
  String get noRecords => l.chatNoRecords;
  String get thinking => l.chatThinking;
  String get unknownRow => l.chatUnknownRow;
  String get saveFailed => l.chatSaveFailed;
  String get twinSkipped => l.chatTwinSkipped;
  String get failedBeforeWrite => l.chatFailedBeforeWrite;

  // L2-053: yönlendiricinin kayıt olmayan sonuçları (AI kapalı).
  String get routeQuestionOffline => l.routeQuestionOffline;
  String get routePlanNotSaved => l.routePlanNotSaved;
  String get routeNegationNotSaved => l.routeNegationNotSaved;
  String get routeChangeAsk => l.routeChangeAsk;

  // Yerel ayrıştırıcı (LIFE-UI-08a): AI kapalıyken cihazda tanıma.
  String _kind(CandidateKind k) => switch (k) {
    CandidateKind.water => l.chatKindWater,
    CandidateKind.sleep => l.chatKindSleep,
    CandidateKind.expense => l.chatKindExpense,
    CandidateKind.income => l.chatKindIncome,
    CandidateKind.mood => l.chatKindMood,
    _ => l.chatKindRecord,
  };
  String _example(CandidateKind k) => switch (k) {
    CandidateKind.water => l.chatExampleWater,
    CandidateKind.sleep => l.chatExampleSleep,
    CandidateKind.expense => l.chatExampleExpense,
    CandidateKind.income => l.chatExampleIncome,
    CandidateKind.mood => l.chatExampleMood,
    _ => '',
  };

  /// Miktar belirsizken sorulan kısa soru; varsayılan miktar uydurulmaz.
  String askAmount(List<CandidateKind> kinds) {
    final names = kinds.map(_kind).join(', ');
    final ex = kinds.map(_example).where((e) => e.isNotEmpty).join(' / ');
    return l.chatAskAmount(names, ex);
  }

  // LIFE-UI-08b: tahlil değeri ve ilaç alındı (sağlık verisi; tıbbi yorum yok).
  String rawLine(String raw) => l.chatRawLine(raw);
  String get hedgeNote => l.chatHedgeNote;
  String labRow(LabCandidate c, String value) {
    final unitNote = c.unitFromText ? '' : l.chatLabUnitNote(c.unit);
    return l.chatLabRow(c.markerName, value, c.unit, unitNote);
  }

  String askLab(List<LabAsk> asks) {
    final parts = [
      for (final a in asks)
        switch (a.reason) {
          LabAskReason.noValue => l.chatLabAskNoValue(a.markerName),
          LabAskReason.ambiguousNumber => l.chatLabAskAmbiguous(a.markerName),
          LabAskReason.unitMismatch => l.chatLabAskUnit(
            a.markerName,
            a.canonicalUnit,
          ),
        },
    ];
    return l.chatAskLab(parts.join('; '));
  }

  // LIFE-UI-08c: ilaç/takviye planı ve alışkanlık (tıbbi yorum yok).
  String _timing(List<String> t) => t
      .map(
        (e) => switch (e) {
          'morning' => l.chatTimingMorning,
          'noon' => l.chatTimingNoon,
          _ => l.chatTimingEvening,
        },
      )
      .join(', ');
  String medRow(MedPlanCandidate m) {
    final kind = m.type == 'supplement'
        ? l.chatMedKindSupplement
        : l.chatMedKindMedication;
    final freq = m.frequency == 'weekly' ? l.chatFreqWeekly : l.chatFreqDaily;
    final timing = m.timing.isEmpty ? '' : ' · ${_timing(m.timing)}';
    return l.chatMedRow(kind, m.name, m.dose, freq, timing);
  }

  String medExists(String name) => l.chatMedExists(name);
  String habitAddRow(HabitAddCandidate h) {
    final f = h.weeklyTarget == null
        ? l.chatHabitFreqDaily
        : l.chatHabitFreqWeekly(h.weeklyTarget!);
    return l.chatHabitAddRow(h.name, f);
  }

  String habitExists(String name) => l.chatHabitExists(name);
  String habitDoneRow(HabitDoneCandidate d) => l.chatHabitDoneRow(d.habitName);
  String habitAlreadyDone(String name) => l.chatHabitAlreadyDone(name);
  String goalRow(GoalCandidate g) {
    final u = g.unit.isEmpty ? '' : ' ${g.unit}';
    return l.chatGoalRow(g.title, '${_n(g.target)}$u');
  }

  String goalExists(String t) => l.chatGoalExists(t);
  String get goalNoPlan => l.chatGoalNoPlan;
  String get goalPlanFull => l.chatGoalPlanFull;
  String planRow(QuarterPlanCandidate p) => l.chatPlanRow(p.title, _qRange(p));
  String _qRange(QuarterPlanCandidate p) => switch (p.quarter) {
    1 => l.chatQuarterRange1(p.year),
    2 => l.chatQuarterRange2(p.year),
    3 => l.chatQuarterRange3(p.year),
    _ => l.chatQuarterRange4(p.year),
  };

  String planExists(String t) => l.chatPlanExists(t);
  String gratitudeRow(GratitudeCandidate g, int line) =>
      l.chatGratitudeRow(line, g.text);
  String get gratitudeFull => l.chatGratitudeFull;
  String get gratitudeExists => l.chatGratitudeExists;
  String mixedLife(List<String> parts) =>
      l.chatMixedLife(parts.map((e) => '«$e»').join(' · '));
  String askLife(List<LifeAsk> asks) {
    final parts = [
      for (final a in asks)
        switch (a.reason) {
          LifeAskReason.medNoDose => l.chatAskMedNoDose(
            a.name.isEmpty ? l.chatMedKindMedication : a.name,
          ),
          LifeAskReason.medNoName => l.chatAskMedNoName,
          LifeAskReason.medNoFrequency => l.chatAskMedNoFrequency(a.name),
          LifeAskReason.habitNoName => l.chatAskHabitNoName,
          LifeAskReason.habitNoWeeklyCount => l.chatAskHabitNoWeeklyCount(
            a.name,
          ),
          LifeAskReason.habitNotFound => l.chatAskHabitNotFound,
          LifeAskReason.goalNoName => l.chatAskGoalNoName,
          LifeAskReason.goalNoTarget => l.chatAskGoalNoTarget(a.name),
          LifeAskReason.planNoQuarter => l.chatAskPlanNoQuarter,
          LifeAskReason.gratitudeNoText => l.chatAskGratitudeNoText,
        },
    ];
    return l.chatAskLife(parts.join('; '));
  }

  // LIFE-UI-10: yaşam tarzı kaydı (izlenen/okunan/oynanan/hobi).
  String lifestyleRow(LifestyleCandidate c) => l.chatLifestyleRow(
    switch (c.category) {
      ActivityCategory.watch => l.chatLifestyleCatWatch,
      ActivityCategory.read => l.chatLifestyleCatRead,
      ActivityCategory.play => l.chatLifestyleCatPlay,
      ActivityCategory.hobby => l.chatLifestyleCatHobby,
    },
    c.title,
    c.status == ActivityStatus.completed
        ? l.chatLifestyleStatusDone
        : l.chatLifestyleStatusProgress,
  );
  String lifestyleExists(String t) => l.chatLifestyleExists(t);
  String get askLifestyleTitle => l.chatAskLifestyleTitle;

  // LIFE-UI-08d — PSS-10 sohbet akışı (madde sözü ARB'de; burada yalnız akış)
  String pssIntro(String scale) => l.chatPssIntro(scale);
  String pssQuestion(int n, String text) => l.chatPssQuestion(n, text);
  String get pssInvalid => l.chatPssInvalid;
  String get pssCancelled => l.chatPssCancelled;
  String pssCardTitle(int total) => l.chatPssCardTitle(total);
  String pssRow(int n, int answer, String label) =>
      l.chatPssRow(n, answer, label);
  String pssTotalRow(int total) => l.chatPssTotalRow(total);

  // LIFE-UI-08e: düzelt / sil (yalnız bu oturumda sohbetle yazılanlar).
  String kindName(EditKind k) => switch (k) {
    EditKind.med => l.chatEditKindMed,
    EditKind.habit => l.chatEditKindHabit,
    EditKind.goal => l.chatEditKindGoal,
    EditKind.gratitude => l.chatEditKindGratitude,
    EditKind.water => l.chatEditKindWater,
    EditKind.sleep => l.chatEditKindSleep,
    EditKind.expense => l.chatEditKindExpense,
    EditKind.income => l.chatEditKindIncome,
    EditKind.mood => l.chatEditKindMood,
    EditKind.lab => l.chatEditKindLab,
    EditKind.plan => l.chatEditKindPlan,
    EditKind.lifestyle => l.chatEditKindLifestyle,
    _ => l.chatKindRecord,
  };
  String get editBulk => l.chatEditBulk;
  String get editLastUntracked => l.chatEditLastUntracked;
  String get editMulti => l.chatEditMulti;
  String get editNeedKind => l.chatEditNeedKind;
  String editUnsupported(EditKind k, EditOp op) => op == EditOp.delete
      ? l.chatEditUnsupportedDelete(kindName(k))
      : k == EditKind.lifestyle
      ? l.chatEditFixLifestyleUnsupported
      : l.chatEditUnsupportedFix(kindName(k));
  String editNone(EditKind k) =>
      l.chatEditNone(k == EditKind.any ? l.chatEditAnyKind : kindName(k));
  String editWrite(ChatWrite w) {
    if (kRecordKinds.contains(w.kind)) return '${kindName(w.kind)}: ${w.label}';
    final d = w.kind == EditKind.med && w.dose.isNotEmpty ? ' · ${w.dose}' : '';
    final t = w.kind == EditKind.goal && w.target != null
        ? ' · ${_n(w.target!)}${w.unit.isEmpty ? '' : ' ${w.unit}'}'
        : '';
    return '${kindName(w.kind)}: ${w.label}$d$t';
  }

  /// A number the person told (a goal target): every digit, in the signs of
  /// the app language, never rounded.
  String _n(double v) => lifeExact(v, locale: l.localeName);

  /// Money rows of the chat: the money form (two decimals at most) in the
  /// number format of the app language.
  String number(double v) => lifeDecimal(v, locale: l.localeName);
  String editChoose(List<ChatWrite> list, EditOp op) {
    final items = [
      for (var i = 0; i < list.length; i++) '${i + 1}) ${editWrite(list[i])}',
    ].join('\n');
    return op == EditOp.delete
        ? l.chatEditChooseDelete(items)
        : l.chatEditChooseFix(items);
  }

  String get editChoiceDropped => l.chatEditChoiceDropped;
  String get editCancelled => l.chatEditCancelled;
  String get editChanged => l.chatEditChanged;
  String get editHabitHasLogs => l.chatEditHabitHasLogs;
  String get editGoalProgress => l.chatEditGoalProgress;
  String get editNeedDose => l.chatEditNeedDose;
  String get editNeedNumber => l.chatEditNeedNumber;
  String get editDeleteTitle => l.chatEditDeleteTitle;
  String get editFixTitle => l.chatEditFixTitle;
  String get confirmDelete => l.chatConfirmDelete;
  String get confirmFix => l.chatConfirmFix;
  String get cancelEdit => l.chatCancelEdit;
  String get deletedOk => l.chatDeletedOk;
  String get fixedOk => l.chatFixedOk;
  String get editNotDone => l.chatEditNotDone;
  String delRow(ChatWrite w) => l.chatDelRow(editWrite(w));
  String get healthDeleteNote => l.chatHealthDeleteNote;
  String get delTraces => l.chatDelTracesRow;
  String get editBlocked => l.chatEditBlocked;
  String get eraseUnfinished => l.chatEraseUnfinished;
  String get eraseNotStarted => l.chatEraseNotStarted;
  String get eraseGone => l.chatEraseGone;
  String fixRow(ChatWrite w, String to) => l.chatFixRow(editWrite(w), to);
}
