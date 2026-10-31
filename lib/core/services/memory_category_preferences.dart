import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// F3.2 / K3 — mentör hafızasında hassas kategoriler (sağlık, finans,
/// ilişkiler) VARSAYILAN AÇIK; kullanıcı kategori başına kapatabilir.
/// Tercih yalnız anahtar tutar (hassas veri değil).
class MemoryCategoryPreferences extends AsyncNotifier<Set<String>> {
  static const categories = ['health', 'finance', 'relationships'];
  static String key(String category) => 'memory.sensitive.$category';

  /// Widget ağacı dışındaki okuyucular (hafıza türetmesi, bildirim) için.
  static Set<String> enabledIn(SharedPreferences prefs) => {
    for (final c in categories)
      if (prefs.getBool(key(c)) ?? true) c,
  };

  @override
  Future<Set<String>> build() async =>
      enabledIn(await SharedPreferences.getInstance());

  Future<void> setEnabled(String category, bool enabled) async {
    if (!categories.contains(category)) {
      throw ArgumentError.value(category, 'category');
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(key(category), enabled)) {
      throw StateError('Memory category preference was not saved');
    }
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
