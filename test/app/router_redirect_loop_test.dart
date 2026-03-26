import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/navigation_map.dart';

void main() {
  group('Router redirect-loop check', () {
    test('no static redirect forms a loop', () {
      const maxSteps = 20;
      for (final entry in staticRedirectMap.entries) {
        final start = entry.key;
        final seen = <String>{};
        String current = start;
        for (var i = 0; i < maxSteps; i++) {
          expect(seen.contains(current), isFalse,
              reason: 'Redirect loop: $start eventually revisits $current');
          seen.add(current);
          final target = staticRedirectMap[current];
          if (target == null) break;
          current = target;
        }
        expect(seen.length, lessThanOrEqualTo(maxSteps),
            reason: 'Redirect chain from $start did not terminate');
      }
    });

    test('every static redirect target is a known terminal or redirect path', () {
      final knownPaths = staticRedirectMap.keys.toSet()..addAll(pathToScreenName.keys);
      for (final target in staticRedirectMap.values) {
        expect(knownPaths.contains(target), isTrue,
            reason: 'Redirect target "$target" is not in navigation map');
      }
    });
  });
}
