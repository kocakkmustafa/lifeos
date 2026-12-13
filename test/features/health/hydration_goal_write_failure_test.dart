// YENİ-10 dilim 7b: su hedefi şifreli kutuya yazılır; veri anahtarı yokken
// yazım fırlar ve ekran durumu (provider) diskten ayrışmaz.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_hydr_fail_');
    await HiveService.initForTesting(tempDir.path); // veri anahtarı yok
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  testWidgets('yazım başarısızsa provider eski değere döner ve hata görünür', (
    tester,
  ) async {
    Object? error;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => Column(
              children: [
                Text('goal:${ref.watch(hydrationGoalMlProvider).round()}'),
                TextButton(
                  onPressed: () async {
                    try {
                      await setHydrationGoalMl(ref, 3100);
                    } catch (e) {
                      error = e;
                    }
                  },
                  child: const Text('kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('goal:2500'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('kaydet'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(error, isA<StateError>());
    expect(find.text('goal:2500'), findsOneWidget);
    expect(HiveService.readHydrationGoalMl(), 2500);
    expect(
      HiveService.readAppMeta()?.containsKey('hydrationGoalMl'),
      isNot(true),
    );
  });
}
