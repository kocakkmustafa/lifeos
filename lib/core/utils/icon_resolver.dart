import 'package:flutter/material.dart';

IconData iconFromCodePoint(int codePoint) {
  return _iconByCodePoint[codePoint] ?? Icons.category;
}

final Map<int, IconData> _iconByCodePoint = <int, IconData>{
  Icons.category.codePoint: Icons.category,
  Icons.fitness_center.codePoint: Icons.fitness_center,
  Icons.restaurant.codePoint: Icons.restaurant,
  Icons.account_balance_wallet.codePoint: Icons.account_balance_wallet,
  Icons.favorite.codePoint: Icons.favorite,
  Icons.star.codePoint: Icons.star,
  Icons.menu_book.codePoint: Icons.menu_book,
  Icons.mood.codePoint: Icons.mood,
  Icons.water_drop.codePoint: Icons.water_drop,
  Icons.bedtime.codePoint: Icons.bedtime,
  Icons.check_circle.codePoint: Icons.check_circle,
};
