// FK3 (taslak): yalnız açık ilişki ipucuyla öneri; K3 kapalıysa hiç.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/people_suggest.dart';

const _on = {'relationships'};

List<String> _names(String t) =>
    suggestPeople(t, enabledSensitive: _on).map((p) => p.name).toList();

void main() {
  test('Türkçe: "-le/-la" ve "ile" ipucu; rol sözcükleri', () {
    expect(_names("Akşam Ayşe'yle yürüdük"), ['Ayşe']);
    expect(_names('Mehmet ile kahve içtik'), ['Mehmet']);
    expect(_names("Can'la konuştum, annem aradı"), ['Can', 'annem']);
  });

  test('İngilizce: with/met/called, "X and I", my mom', () {
    expect(_names('Had lunch with Anna'), ['Anna']);
    expect(_names('Met Tom at the gym. Sara and I walked.'), ['Tom', 'Sara']);
    expect(_names('Called my mom'), ['my mom']);
  });

  test('ipucusuz büyük harf, gün ve ay adları kişi değil', () {
    expect(_names('Bugün 7 saat uyudum. Ayşe harika.'), isEmpty);
    expect(_names("Pazartesi'yle başlayan hafta"), isEmpty);
    expect(_names('Sleep was fine on Monday'), isEmpty);
  });

  test('en çok 3 öneri, tekrar yok', () {
    expect(_names("Ali'yle, Ali ile, Ece'yle, Can'la ve Efe ile buluştuk"), [
      'Ali',
      'Ece',
      'Can',
    ]);
  });

  test('K3 "ilişkiler" kapalıysa hiç öneri yok', () {
    expect(
      suggestPeople(
        "Ayşe'yle yürüdük, annem aradı",
        enabledSensitive: const {},
      ),
      isEmpty,
    );
  });
}
