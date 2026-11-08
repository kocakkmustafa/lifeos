import 'package:lifeos/domain/today/priority/today_focus.dart';

/// Test double for [TodayFocusStore] (bellek içi; Hive açmadan).
class InMemoryTodayFocusStore implements TodayFocusStore {
  InMemoryTodayFocusStore([Set<TodayFocusArea> initial = const {}])
    : current = {...initial};

  Set<TodayFocusArea> current;
  int writes = 0;

  @override
  Future<Set<TodayFocusArea>> read() async => {...current};

  @override
  Future<void> write(Set<TodayFocusArea> areas) async {
    writes++;
    current = {...areas};
  }
}
