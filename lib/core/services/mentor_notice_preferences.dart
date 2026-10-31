import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/domain/mentor_notice.dart';

/// FK1 / K5 — mentör bildirim sıklığı. Varsayılan günlük (kurucu kararı).
class MentorNoticePreferences extends AsyncNotifier<MentorNoticeFrequency> {
  static const key = 'mentor.notice.frequency';

  /// Bildirim servisi gibi widget ağacı dışındaki okuyucular için.
  static MentorNoticeFrequency read(SharedPreferences prefs) =>
      MentorNoticeFrequency.values.asNameMap()[prefs.getString(key)] ??
      MentorNoticeFrequency.daily;

  @override
  Future<MentorNoticeFrequency> build() async =>
      read(await SharedPreferences.getInstance());

  Future<void> set(MentorNoticeFrequency value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(key, value.name)) {
      throw StateError('Mentor notice preference was not saved');
    }
    state = AsyncData(value);
  }
}

final mentorNoticePreferencesProvider =
    AsyncNotifierProvider<MentorNoticePreferences, MentorNoticeFrequency>(
      MentorNoticePreferences.new,
      retry: (_, _) => null,
    );
