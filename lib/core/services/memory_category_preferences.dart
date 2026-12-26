import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// F3.2 / K3, L2-096: memory asks before it uses a sensitive category
/// (health, finance, relationships). A category the person has not answered
/// counts as off: nothing new is learned from it, and what was stored before
/// stays (see [unansweredIn]). The person answers per category. The
/// preference holds only keys (no sensitive data).
class MemoryCategoryPreferences extends AsyncNotifier<Set<String>> {
  static const categories = ['health', 'finance', 'relationships'];
  static String key(String category) => 'memory.sensitive.$category';

  /// L2-100: counts the stored answers (a category or the learning switch),
  /// for what derives from records outside the widget tree.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// Widget ağacı dışındaki okuyucular (hafıza türetmesi, bildirim) için.
  static Set<String> enabledIn(SharedPreferences prefs) => {
    for (final c in categories)
      if (prefs.getBool(key(c)) == true) c,
  };

  /// Categories the person was asked about but has not answered yet. Their
  /// stored derived facts are neither removed nor rewritten.
  static Set<String> unansweredIn(SharedPreferences prefs) => {
    for (final c in categories)
      if (prefs.getBool(key(c)) == null) c,
  };

  /// Stores the person's answer for one category; throws for an unknown
  /// category or when the store did not keep it.
  static Future<void> write(
    SharedPreferences prefs,
    String category,
    bool enabled,
  ) async {
    if (!categories.contains(category)) {
      throw ArgumentError.value(category, 'category');
    }
    if (!await prefs.setBool(key(category), enabled)) {
      throw StateError('Memory category preference was not saved');
    }
    changes.value++;
  }

  @override
  Future<Set<String>> build() async =>
      enabledIn(await SharedPreferences.getInstance());

  Future<void> setEnabled(String category, bool enabled) async {
    await write(await SharedPreferences.getInstance(), category, enabled);
    final current = {...?state.value};
    enabled ? current.add(category) : current.remove(category);
    state = AsyncData(current);
  }
}

/// Okuma hatası yeniden denenmez; çağıran hata durumunda hafıza türetmez.
final memoryCategoryPreferencesProvider =
    AsyncNotifierProvider<MemoryCategoryPreferences, Set<String>>(
      MemoryCategoryPreferences.new,
      retry: (_, _) => null,
    );

/// L2-096: the categories still waiting for the person's answer; follows
/// every change of [memoryCategoryPreferencesProvider].
final memoryUnansweredCategoriesProvider = FutureProvider<Set<String>>((
  ref,
) async {
  await ref.watch(memoryCategoryPreferencesProvider.future);
  return MemoryCategoryPreferences.unansweredIn(
    await SharedPreferences.getInstance(),
  );
}, retry: (_, _) => null);

/// L2-096: one switch for all learning. Off = memory derives nothing new
/// and changes nothing it derived before; what is stored stays visible on
/// the memory screen and can be corrected or erased there. Default on.
class MemoryLearningPreference extends AsyncNotifier<bool> {
  static bool isOn(SharedPreferences prefs) =>
      prefs.getBool('memory.learning') ?? true;

  /// Writes the switch; throws when the store did not keep it.
  static Future<void> write(SharedPreferences prefs, bool on) async {
    if (!await prefs.setBool('memory.learning', on)) {
      throw StateError('Memory learning preference was not saved');
    }
    MemoryCategoryPreferences.changes.value++;
  }

  @override
  Future<bool> build() async => isOn(await SharedPreferences.getInstance());

  Future<void> set(bool on) async {
    await write(await SharedPreferences.getInstance(), on);
    state = AsyncData(on);
  }
}

final memoryLearningProvider =
    AsyncNotifierProvider<MemoryLearningPreference, bool>(
      MemoryLearningPreference.new,
      retry: (_, _) => null,
    );
