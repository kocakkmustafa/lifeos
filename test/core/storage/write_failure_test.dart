import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:lifeos/core/storage/write_failure.dart';

void main() {
  test(
    'kapı ve depolama hataları kullanıcıya gösterilecek yazım hatasıdır',
    () {
      expect(isUserVisibleWriteFailure(StateError('rolledBack')), isTrue);
      expect(isUserVisibleWriteFailure(Exception('x')), isTrue);
      // hive_ce'de HiveError `Error`'dan türer; kapının doğrudan yolunda ya da
      // kapı dışında (kapalı kutu, uzun anahtar) sarılmadan gelebilir.
      expect(isUserVisibleWriteFailure(HiveError('box closed')), isTrue);
    },
  );

  test('programlama hataları yazım hatası sayılmaz, yayılır', () {
    expect(isUserVisibleWriteFailure(ArgumentError('x')), isFalse);
    expect(isUserVisibleWriteFailure(TypeError()), isFalse);
    expect(isUserVisibleWriteFailure(RangeError('x')), isFalse);
  });
}
