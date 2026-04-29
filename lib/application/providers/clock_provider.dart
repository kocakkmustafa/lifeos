import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/domain/core/clock.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());
