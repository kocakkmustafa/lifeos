import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppRefresh extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final appRefreshProvider = NotifierProvider<AppRefresh, int>(AppRefresh.new);
