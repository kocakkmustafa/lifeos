// LIFE-UI-04 — Yaşam ana, hedef kurma, alışkanlık ve çeyrek planı ekran
// metinleri. ARB'ye YAZILMAZ; TR varsayılan, EN yedek. LifeStrings uzantısıdır.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsYasamAna on LifeStrings {
  String _a(String t, String e) => tr ? t : e;

  // Yaşam ana
  String get yasamSections => _a('Bölümler', 'Sections');
  String get yasamAlignmentBarLabel =>
      _a('Bugünkü hizalama', "Today's alignment");

  // Hedef kurma (sohbette)
  String get goalIntroTitle =>
      _a('Hedefi sohbette kurarsın', 'You set goals in chat');
  String get goalIntroBody => _a(
    'Hedefini sohbete yaz. Ölçütü, tarihi ve ara adımları birlikte '
        'netleştirir, kaydetmeden önce sana gösteririm.',
    'Write your goal in chat. We shape the measure, date and steps '
        'together and I show it to you before saving.',
  );
  String get goalSafetyNote => _a(
    'Hedef kurmak tıbbi ya da psikolojik bir değerlendirme değildir. '
        'Kendine zarar vermeyi düşünüyorsan sohbette yardım hattı '
        "yönlendirmesi çıkar; acildeysen 112'yi ara.",
    'Setting a goal is not a medical or psychological assessment. If you '
        'are thinking of harming yourself, chat points you to a helpline; in '
        'an emergency call your local emergency number.',
  );
  String get goalsSaved => _a('Kayıtlı hedefler', 'Saved goals');
  String get goalsNoneSaved =>
      _a('Henüz kayıtlı hedef yok.', 'No saved goals yet.');

  // Alışkanlıklar
  String get habitsTitle => _a('Alışkanlıkların', 'Your habits');
  String get habitsEmpty => _a(
    'Henüz alışkanlık yok. Sohbette kurabilirsin.',
    'No habits yet. You can set one up in chat.',
  );
  String streakDays(int n) => _a('$n gün', '$n d');
  String get habitDoneToday => _a('Bugün yapıldı', 'Done today');
  String get habitNotYet => _a('Bugün henüz yok', 'Not yet today');

  // Çeyrek planı
  String weekOf(int w) => _a('Hafta $w / 12', 'Week $w / 12');
  String get qpGoals => _a('Hedefler', 'Goals');
  String get qpEmptyBody => _a(
    'Bu çeyrek için plan yok. Sohbette kurabilirsin.',
    'There is no plan for this quarter. You can set one up in chat.',
  );
  String get qpTimeline => _a('Kilometre taşları', 'Milestones');
  String get qpNoMilestones =>
      _a('Henüz kilometre taşı yok.', 'No milestones yet.');
}
