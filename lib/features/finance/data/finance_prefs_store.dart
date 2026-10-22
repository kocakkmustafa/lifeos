import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// v2 L4 — küçük finans tercihleri (cihaz-içi, best-effort; asla throw
/// etmez — `hidden_insights_store` deseni). İçerik: bütçe metodolojisi
/// seçimi + "bu haftanın yansıması yazıldı" bayrağı.
///
/// A/1: keys are owner-qualified. Legacy plain keys ('budget_methodology',
/// 'reflect_done:<week>') stay as the unclaimed archive and are never read
/// as any account's or the guest area's preference.
const String financePrefsBoxName = 'finance_prefs';

/// Owner-qualified key, or null without a ready owner (defaults/no-op).
String? _ownedKey(String key) {
  final owner = FinanceOwner.tryCapture();
  return owner == null
      ? null
      : FinanceOwnerEnvelope.qualifiedKey(owner.ref, key);
}

const String budgetMethodFlat = 'flat';
const String budgetMethodFiftyThirtyTwenty = 'fifty_thirty_twenty';
const String budgetMethodZeroBased = 'zero_based';

Future<Box<dynamic>> _box() async => Hive.isBoxOpen(financePrefsBoxName)
    ? Hive.box(financePrefsBoxName)
    : await EncryptedBoxOpener.open(financePrefsBoxName);

Future<String> readBudgetMethodology() async {
  try {
    final key = _ownedKey('budget_methodology');
    if (key == null) return budgetMethodFlat;
    final box = await _box();
    final v = box.get(key);
    return v is String ? v : budgetMethodFlat;
  } catch (_) {
    return budgetMethodFlat;
  }
}

Future<void> persistBudgetMethodology(String method) async {
  try {
    final key = _ownedKey('budget_methodology');
    if (key == null) return;
    final box = await _box();
    await box.put(key, method);
  } catch (_) {}
}

/// Bu haftanın kakeibo-yansıması yazıldı mı? [weekKey] = weekKeyOf(now).
Future<bool> isReflectionDone(String weekKey) async {
  try {
    final key = _ownedKey('reflect_done:$weekKey');
    if (key == null) return false;
    final box = await _box();
    return box.get(key) == true;
  } catch (_) {
    return false;
  }
}

Future<void> persistReflectionDone(String weekKey) async {
  try {
    final key = _ownedKey('reflect_done:$weekKey');
    if (key == null) return;
    final box = await _box();
    await box.put(key, true);
  } catch (_) {}
}
