/// LifeOS v2 "beyin" — Seri/tutarlılık motoru (deterministik, saf Dart).
///
/// SAF domain katmanı: yalnız `dart:core` kullanılır (architecture_check
/// uyumlu). Hiçbir data/Drift/impl/flutter importu YOK.
///
/// Amaç: bir kümeyle verilen işaretli günlerden (örn. bir rutinin yapıldığı
/// günler) "şu anki seri", "en uzun seri" ve "nazik seri dondurma aktif mi"
/// bilgisini deterministik olarak hesaplamak. `graceDays` ile kullanıcıya
/// belirli sayıda gün boşluk affı (nazik seri) tanınabilir: bu boşluklar
/// seriyi koparmak yerine köprülenir.
library;

/// Bir seri hesabının değişmez sonucu.
///
/// - [current]: bugünden geriye doğru kesintisiz (grace ile köprülenmiş)
///   işaretli gün sayısı. Bugün işaretli değilse ama dün işaretliyse seri
///   yine de devam ediyor sayılır.
/// - [longest]: tüm tarih kümesindeki en uzun kesintisiz (grace ile
///   köprülenmiş) işaretli gün dizisinin uzunluğu.
/// - [freezeActive]: şu anki [current] dizisi şu an bir grace-boşluğunu
///   köprülüyorsa (yani seriyi ayakta tutmak için en az bir affedilmiş gün
///   kullanılıyorsa) `true`.
class StreakResult {
  /// Bugünden geriye kesintisiz gün sayısı (grace ile köprülenmiş).
  final int current;

  /// Tüm kümedeki en uzun kesintisiz dizi (grace ile köprülenmiş).
  final int longest;

  /// Mevcut seri şu an bir grace-boşluğunu köprülüyor mu?
  final bool freezeActive;

  const StreakResult({
    required this.current,
    required this.longest,
    required this.freezeActive,
  });
}

/// İşaretli [dates] kümesinden seri sonucunu hesaplar.
///
/// Tüm tarihler güne (yıl-ay-gün) normalize edilir; saat/dakika ve zaman
/// dilimi yok sayılır. [today] de aynı şekilde normalize edilir.
///
/// [graceDays]: iki ardışık işaretli gün arasında en fazla kaç günlük boşluğa
/// izin verileceği. `0` ise hiç boşluk affedilmez (klasik seri); `1` ise tek
/// günlük bir boşluk seriyi koparmaz, köprülenir; vb. Negatif değerler `0`
/// gibi ele alınır.
///
/// Kurallar:
/// - [current]: [today]'den (veya [today] işaretsiz ama dün işaretliyse
///   dünden) geriye doğru, her adımda en fazla `graceDays` boşlukla
///   köprülenerek sayılan kesintisiz işaretli gün sayısı.
/// - [longest]: kümedeki tüm işaretli günler arasındaki, aynı köprüleme
///   kuralıyla bulunan en uzun kesintisiz dizinin uzunluğu.
/// - `freezeActive`: mevcut seri dizisi şu an en az bir affedilmiş (işaretsiz)
///   günü köprülüyorsa `true`.
StreakResult computeStreak(
  Set<DateTime> dates, {
  required DateTime today,
  int graceDays = 0,
}) {
  final int grace = graceDays < 0 ? 0 : graceDays;

  // 1) Günlere normalize edilmiş, tekilleştirilmiş, sıralı epoch-gün listesi.
  final Set<int> dayKeys = <int>{};
  for (final DateTime d in dates) {
    dayKeys.add(_dayNumber(d));
  }

  // Boş küme → her şey sıfır.
  if (dayKeys.isEmpty) {
    return const StreakResult(current: 0, longest: 0, freezeActive: false);
  }

  final List<int> sortedDays = dayKeys.toList()..sort();

  // 2) En uzun seri: ardışık günler arasındaki boşluk grace ile köprülenir.
  //    İki işaretli gün d1 < d2 için aradaki "boşluk" = (d2 - d1 - 1) işaretsiz
  //    gündür; bu boşluk <= grace ise aynı diziye dahil.
  final int longest = _longestRun(sortedDays, grace);

  // 3) Mevcut seri: bugünden (veya geçerli çıpadan) geriye köprüleme.
  final int todayKey = _dayNumber(today);
  final _CurrentRun currentRun = _currentRun(dayKeys, todayKey, grace);

  return StreakResult(
    current: currentRun.length,
    longest: longest,
    freezeActive: currentRun.bridgesGap,
  );
}

/// Bir [DateTime]'ı epoch'tan beri geçen gün sayısına (UTC-bağımsız, yerel
/// takvim günü) çevirir. Saat/dakika ve zaman dilimi yok sayılır; yalnız
/// yıl-ay-gün dikkate alınır.
int _dayNumber(DateTime d) {
  // Yerel takvim gününü sabit bir referansa göre gün sayısına çevir.
  // DateTime.utc ile saat dilimi kaymasını elemine ederek yalnız tarih
  // bileşenini kullanıyoruz (deterministik, DST etkisiz).
  final DateTime dayUtc = DateTime.utc(d.year, d.month, d.day);
  return dayUtc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}

/// Sıralı (artan) işaretli gün listesindeki en uzun kesintisiz diziyi bulur.
/// Ardışık iki işaretli gün arasındaki işaretsiz gün boşluğu [grace]'i
/// aşmadıkça dizi devam eder.
int _longestRun(List<int> sortedDays, int grace) {
  int best = 1;
  int run = 1;
  for (int i = 1; i < sortedDays.length; i++) {
    final int gap = sortedDays[i] - sortedDays[i - 1] - 1; // aradaki boş günler
    if (gap <= grace) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > best) {
      best = run;
    }
  }
  return best;
}

/// Mevcut serinin iç sonucu: uzunluk + en az bir grace-boşluğu köprüleyip
/// köprülemediği.
class _CurrentRun {
  final int length;
  final bool bridgesGap;
  const _CurrentRun(this.length, this.bridgesGap);
}

/// Bugünden ([todayKey]) geriye doğru mevcut seriyi hesaplar.
///
/// Önce geçerli çıpa belirlenir: bugün işaretliyse bugün; değilse, bugünle
/// arasındaki boşluk [grace]'i aşmayan en yakın geçmiş işaretli gün. Çıpa yoksa
/// seri sıfırdır.
///
/// Çıpadan itibaren geriye, her adımda en fazla [grace] işaretsiz günü
/// köprüleyerek işaretli günler sayılır.
_CurrentRun _currentRun(Set<int> dayKeys, int todayKey, int grace) {
  // Çıpa: bugünden geriye, ilk işaretli güne kadar olan boşluk grace'i
  // aşmamalı. (Bugün işaretliyse boşluk 0, çıpa = bugün.)
  //
  // Özel kural: bugün henüz "tamamlanmamış" bir gün olduğundan, dün işaretliyse
  // seri her zaman (grace 0 olsa bile) devam sayılır. Bu yüzden çıpa için
  // geriye bakış alt sınırı en az 1 gündür.
  final int anchorReach = grace < 1 ? 1 : grace;
  int? anchor;
  for (int gapBack = 0; gapBack <= anchorReach; gapBack++) {
    final int candidate = todayKey - gapBack;
    if (dayKeys.contains(candidate)) {
      anchor = candidate;
      break;
    }
  }
  if (anchor == null) {
    return const _CurrentRun(0, false);
  }

  // Çıpa bugünün gerisindeyse, bugün–çıpa arası boşluk zaten köprüleniyor
  // demektir → freeze (dondurma) aktif.
  bool bridges = anchor < todayKey;

  int count = 1; // çıpa günü sayılır
  int cursor = anchor;
  while (true) {
    // Bir önceki işaretli günü, en fazla grace boşlukla geriye doğru ara.
    int? prev;
    for (int gap = 1; gap <= grace + 1; gap++) {
      final int candidate = cursor - gap;
      if (dayKeys.contains(candidate)) {
        prev = candidate;
        // gap-1 işaretsiz gün köprülendiyse freeze aktif olur.
        if (gap - 1 > 0) {
          bridges = true;
        }
        break;
      }
    }
    if (prev == null) {
      break;
    }
    count += 1;
    cursor = prev;
  }

  return _CurrentRun(count, bridges);
}
