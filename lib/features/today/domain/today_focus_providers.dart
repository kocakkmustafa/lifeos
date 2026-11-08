import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';

export 'package:lifeos/app/di/repository_providers.dart'
    show todayFocusStoreProvider;

/// LIFE-P0-04b: kullanıcının "Bugün odak alanları" seçimi. Boş küme = genel
/// sıralama. Sahip dönemi değişince (hesap/misafir/silme) yeniden okunur.
/// Okuma hatası boş küme sayılır; Bugün hiçbir zaman bu yüzden düşmez.
class TodayFocusAreasNotifier extends AsyncNotifier<Set<TodayFocusArea>> {
  /// Bu sahip döneminde başarıyla yazılan değer. İlk okuma yazımdan önce
  /// başlayıp geç bitse bile yazılan değer ezilmez.
  Set<TodayFocusArea>? _saved;

  @override
  Future<Set<TodayFocusArea>> build() async {
    ref.watch(financeOwnerEpochProvider);
    _saved = null;
    Set<TodayFocusArea> read;
    try {
      read = await ref.read(todayFocusStoreProvider).read();
    } on Object {
      read = const {};
    }
    return _saved ?? read;
  }

  /// Kaydeder; başarısızsa fırlatır (arayüz hata bildirir, durum değişmez).
  /// Başarılıysa durum güncellenir ve öncelik kartları yeniden hesaplanır.
  /// Yazım sürerken sahip dönemi değiştiyse yeni sahibin durumuna dokunulmaz.
  Future<void> save(Set<TodayFocusArea> areas) async {
    final epoch = ref.read(financeOwnerEpochProvider);
    await ref.read(todayFocusStoreProvider).write(areas);
    if (!ref.mounted || ref.read(financeOwnerEpochProvider) != epoch) return;
    final value = Set<TodayFocusArea>.unmodifiable(areas);
    _saved = value;
    state = AsyncData(value);
  }
}

final todayFocusAreasProvider =
    AsyncNotifierProvider<TodayFocusAreasNotifier, Set<TodayFocusArea>>(
      TodayFocusAreasNotifier.new,
    );
