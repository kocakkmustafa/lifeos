// L2-055 — the sentence that turns asking before a save off or on: closed,
// both ways in every language of the app, never on half a sentence.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/confirm_switch_command.dart';

void main() {
  const said = [
    // language, off, on
    ('en', "Don't ask before saving.", 'Ask before saving'),
    ('tr', 'Kaydetmeden önce sorma', 'Kaydetmeden önce sor'),
    ('de', 'Speichere ohne Nachfrage', 'Frag vor dem Speichern'),
    ('es', 'No me preguntes antes de guardar', 'Pregúntame antes de guardar'),
    (
      'fr',
      "Ne demande plus avant d'enregistrer",
      'Demande-moi avant d’enregistrer',
    ),
    ('it', 'Salva senza chiedere', 'Chiedi prima di salvare'),
    ('pt', 'Não pergunte antes de salvar', 'Pergunte antes de salvar'),
    ('pl', 'Zapisuj bez pytania', 'Pytaj przed zapisaniem'),
    ('id', 'Simpan tanpa bertanya', 'Tanya sebelum menyimpan'),
    ('hi', 'सहेजने से पहले मत पूछें', 'सहेजने से पहले पूछें'),
    ('ar', 'لا تسأل قبل الحفظ', 'اسأل قبل الحفظ'),
    ('ja', '保存前に確認しないで。', '保存前に確認して。'),
    ('ko', '저장하기 전에 묻지 마세요', '저장하기 전에 물어봐'),
    ('zh', '保存前不要询问', '保存前询问'),
  ];
  for (final (lang, off, on) in said) {
    test('[$lang] off and on', () {
      expect(ConfirmSwitchCommand.parse(off), isFalse);
      expect(ConfirmSwitchCommand.parse(on), isTrue);
      expect(ConfirmSwitchCommand.parse('$off?'), isNull);
    });
  }

  test('case, missing accents and a polite word change nothing', () {
    for (final t in [
      'KAYDETMEDEN ÖNCE SORMA',
      'kaydetmeden once sorma lütfen',
      'Lütfen onay sormadan kaydet!',
      'please, stop asking before saving',
      "don’t ask me before you save, please",
    ]) {
      expect(ConfirmSwitchCommand.parse(t), isFalse, reason: t);
    }
    expect(ConfirmSwitchCommand.parse('ONAY SORMADAN KAYDETME'), isTrue);
  });

  test('anything that is not exactly the request is none', () {
    for (final t in [
      '',
      '   ',
      "don't, ask before saving",
      "don't - ask before saving",
      "don't\nask before saving",
      'do you ask before saving?',
      'why do you save without asking',
      'save without asking 250 lira for coffee',
      'my bank saves without asking',
      '"save without asking"',
      'I told them: save without asking',
      'onay sormayı kapatma',
      'kahveye 250 TL harcadım, sormadan kaydet',
      'sormadan kaydeder misin',
      'annem sormadan kaydet dedi',
      'sorma',
      "don't ask",
      'yes',
    ]) {
      expect(ConfirmSwitchCommand.parse(t), isNull, reason: t);
    }
  });

  test('no phrase means both', () {
    expect(
      ConfirmSwitchCommand.offPhrases.intersection(
        ConfirmSwitchCommand.onPhrases,
      ),
      isEmpty,
    );
  });
}
