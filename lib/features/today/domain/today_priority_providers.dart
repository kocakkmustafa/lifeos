import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/today/today_priority_service.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/domain/today/priority/today_priority_card.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_focus_providers.dart';

/// LIFE-P0-04: Bugün öncelik kartları (en çok 5). Onaylı aday yoksa boş liste;
/// arayüz boşken bölümü hiç çizmez. Depo/sağlık hatası ekranı düşürmez.
///
/// Sahip yaşam döngüsü: hesap/misafir değişimi ya da silme/geri yükleme
/// [financeOwnerEpochProvider]'ı değiştirir; sağlayıcı yeniden kurulur ve eski
/// sahibin kartı yeni sahibin altında görünmez. Gün dönümünde de yeniden
/// kurulur ("bugün/yarın/gecikti" eski güne göre kalmaz).
final todayPriorityCardsProvider =
    FutureProvider.autoDispose<List<TodayPriorityCard>>((ref) async {
      ref.watch(financeOwnerEpochProvider);
      // Odak alanı değişince kartlar yeniden hesaplanır (LIFE-P0-04b).
      final focusFuture = ref.watch(todayFocusAreasProvider.future);
      final now = DateTime.now();
      final nextMidnight = DateTime(now.year, now.month, now.day + 1);
      final timer = Timer(
        nextMidnight.difference(now) + const Duration(seconds: 1),
        ref.invalidateSelf,
      );
      ref.onDispose(timer.cancel);
      try {
        Set<TodayFocusArea> areas;
        try {
          areas = await focusFuture;
        } on Object {
          areas = const {};
        }
        final service = TodayPriorityService(
          ref.watch(captureCandidateStoreProvider),
        );
        return await service.cardsFor(
          ownerRef: currentCaptureOwnerRef(),
          now: now,
          focusKinds: focusKindsFromAreas(areas),
        );
      } on Object catch (e) {
        if (kDebugMode) debugPrint('todayPriorityCards: $e');
        return const [];
      }
    });
