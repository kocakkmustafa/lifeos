import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';

void main() {
  group('iconFromCodePoint', () {
    test('resolves a known code point to its matching IconData', () {
      expect(
        iconFromCodePoint(Icons.fitness_center.codePoint),
        Icons.fitness_center,
      );
      expect(
        iconFromCodePoint(Icons.restaurant.codePoint),
        Icons.restaurant,
      );
      expect(
        iconFromCodePoint(Icons.water_drop.codePoint),
        Icons.water_drop,
      );
    });

    test('falls back to Icons.category for an unknown code point', () {
      const unknownCodePoint = 0x1; // not registered in the resolver
      expect(iconFromCodePoint(unknownCodePoint), Icons.category);
    });

    test('returns Icons.category itself when given its own code point', () {
      expect(
        iconFromCodePoint(Icons.category.codePoint),
        Icons.category,
      );
    });

    test('returns IconData with the same fontFamily as Material Icons', () {
      final icon = iconFromCodePoint(Icons.favorite.codePoint);
      expect(icon.fontFamily, Icons.favorite.fontFamily);
    });
  });
}
