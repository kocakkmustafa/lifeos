import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// v2 L4 — küçük finans tercihleri (cihaz-içi, best-effort; asla throw
/// etmez — `hidden_insights_store` deseni). İçerik: bütçe metodolojisi
/// seçimi + "bu haftanın yansıması yazıldı" bayrağı.
const String financePrefsBoxName = 'finance_prefs';

const String budgetMethodFlat = 'flat';
const String budgetMethodFiftyThirtyTwenty = 'fifty_thirty_twenty';
const String budgetMethodZeroBased = 'zero_based';

Future<Box<dynamic>> _box() async => Hive.isBoxOpen(financePrefsBoxName)
    ? Hive.box(financePrefsBoxName)
    : await EncryptedBoxOpener.open(financePrefsBoxName);

Future<String> readBudgetMethodology() async {
  try {
    final box = await _box();
    final v = box.get('budget_methodology');
    return v is String ? v : budgetMethodFlat;
  } catch (_) {
    return budgetMethodFlat;
  }
}

Future<void> persistBudgetMethodology(String method) async {
  try {
    final box = await _box();
    await box.put('budget_methodology', method);
  } catch (_) {}
}

/// Bu haftanın kakeibo-yansıması yazıldı mı? [weekKey] = weekKeyOf(now).
Future<bool> isReflectionDone(String weekKey) async {
  try {
    final box = await _box();
    return box.get('reflect_done:$weekKey') == true;
  } catch (_) {
    return false;
  }
}

Future<void> persistReflectionDone(String weekKey) async {
  try {
    final box = await _box();
    await box.put('reflect_done:$weekKey', true);
  } catch (_) {}
}
