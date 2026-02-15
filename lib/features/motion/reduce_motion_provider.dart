import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/hive_service.dart';

final reduceMotionProvider =
    NotifierProvider<ReduceMotionNotifier, bool>(ReduceMotionNotifier.new);

class ReduceMotionNotifier extends Notifier<bool> {
  @override
  bool build() {
    return HiveService.readReduceMotion();
  }

  Future<void> setEnabled(bool value) async {
    if (state == value) return;
    await HiveService.writeReduceMotion(value);
    state = value;
  }
}
