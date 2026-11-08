import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

/// LIFE-P0-05: soru metnine göre cevap. Soru yalnız bellekte (sheet durumu)
/// yaşar; sağlayıcı autoDispose olduğundan sheet kapanınca atılır.
///
/// Sahip yaşam döngüsü: [financeOwnerEpochProvider] değişince yeniden kurulur;
/// arayüz yükleme sürerken ([AsyncValue.isLoading]) önceki sahibin cevabını
/// ÇİZMEZ.
final memoryAnswerProvider = FutureProvider.autoDispose
    .family<MemoryQueryResult, String>((ref, question) async {
      ref.watch(financeOwnerEpochProvider);
      final service = MemoryQueryService(
        ref.watch(captureCandidateStoreProvider),
      );
      return service.ask(
        question: question,
        ownerRef: currentCaptureOwnerRef(),
        now: DateTime.now(),
      );
    });
