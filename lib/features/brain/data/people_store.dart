import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';

/// FK3 kişi kartları: şifreli ana Hive kutusunda tek anahtar. Bu sınıfın
/// ağ yolu yok; yerel veri silinince kutuyla birlikte gider.
class PeopleStore {
  const PeopleStore();
  static const boxKey = 'people_cards_v1';

  List<PersonCard> list() {
    final raw = HiveService.readBox(boxKey);
    if (raw is! List) return const [];
    return [
      for (final m in raw)
        if (m is Map) PersonCard.fromJson(Map<String, Object?>.from(m)),
    ];
  }

  Future<void> _save(List<PersonCard> cards) =>
      HiveService.writeBox(boxKey, [for (final c in cards) c.toJson()]);

  Future<void> link(
    Set<PersonSuggestion> chosen, {
    required DateTime date,
    required String text,
  }) async {
    if (chosen.isEmpty) return;
    final r = Random.secure();
    await _save(
      linkPeople(
        list(),
        chosen,
        date: date,
        text: text,
        newId: () => List.generate(
          16,
          (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join(),
      ),
    );
  }

  Future<void> remove(String id) => _save([
    for (final c in list())
      if (c.id != id) c,
  ]);
}

final peopleStoreProvider = Provider<PeopleStore>((_) => const PeopleStore());

final personCardsProvider = Provider<List<PersonCard>>((ref) {
  ref.watch(peopleRevisionProvider);
  return ref.watch(peopleStoreProvider).list();
});

/// Yazma sonrası listeyi tazelemek için.
final peopleRevisionProvider = StateProvider<int>((_) => 0);
