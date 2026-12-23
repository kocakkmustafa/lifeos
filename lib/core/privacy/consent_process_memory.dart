/// Rıza eşitlemesinin yalnız bellekte duran notları. Hesap kimliği taşır; bu
/// yüzden hesap silinince o hesabınki, tam cihaz silmesinde hepsi bırakılır.
abstract final class ConsentProcessMemory {
  /// Sunucuya istek gitti ama izi saklanamadı: bu süreçte o hesabın sunucu
  /// durumu BELİRSİZDİR. Değer: istek hâlâ yolda olabilir mi (yanıtsız).
  static final _unsavedMarks = <String, bool>{};

  /// Hesap → sunucuya en son ulaşan karar listesi. Diske yazılmaz: her açılış
  /// bir kez daha gönderir, sunucu aynı kararı ikinci kez yazmaz.
  static final _sentDecisions = <String, String>{};

  static int _generation = 0;

  /// Yoldaki bir iş başlarken alır; silmeden sonra hiçbir şey geri yazamaz.
  static int get generation => _generation;

  static bool isUnsaved(String account) => _unsavedMarks.containsKey(account);
  static bool isLate(String account) => _unsavedMarks[account] ?? false;

  static void markUnsaved(
    String account, {
    required bool late,
    required int generation,
  }) {
    if (generation == _generation) _unsavedMarks[account] = late;
  }

  static void markSaved(String account) => _unsavedMarks.remove(account);

  static String? sent(String account) => _sentDecisions[account];

  static void markSent(
    String account,
    String decisions, {
    required int generation,
  }) {
    if (generation == _generation) _sentDecisions[account] = decisions;
  }

  static void forget(String account) {
    _unsavedMarks.remove(account);
    _sentDecisions.remove(account);
  }

  static void clear() {
    _generation++;
    _unsavedMarks.clear();
    _sentDecisions.clear();
  }

  static Set<String> get accounts => {
    ..._unsavedMarks.keys,
    ..._sentDecisions.keys,
  };
}
