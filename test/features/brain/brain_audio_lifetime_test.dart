import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/record_audio_capture_service.dart';

class _Recorder implements AudioRecorder {
  final permissionStarted = Completer<void>();
  Completer<bool>? permission;
  Completer<String?>? stopped;
  int starts = 0;
  int cancels = 0;
  int disposals = 0;
  bool recording = false;
  bool failCancel = false;

  @override
  Future<bool> hasPermission({bool request = true}) async {
    if (!permissionStarted.isCompleted) permissionStarted.complete();
    return permission?.future ?? true;
  }

  @override
  Future<bool> isRecording() async => recording;
  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    starts++;
    recording = true;
  }

  @override
  Future<String?> stop() async {
    recording = false;
    return stopped?.future ?? '/synthetic-private-recording.m4a';
  }

  @override
  Future<void> cancel() async {
    cancels++;
    recording = false;
    if (failCancel) throw StateError('synthetic cancel failure');
  }

  @override
  Future<void> dispose() async {
    disposals++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected recorder call ${invocation.memberName}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathChannel,
          (_) async => '/synthetic-private-tmp',
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, null);
  });

  test(
    'reset disposes real wiring and rejects late microphone permission',
    () async {
      final recorders = <_Recorder>[];
      final container = ProviderContainer(
        overrides: [
          persistentAudioCaptureOverride(
            create: () {
              final recorder = _Recorder();
              recorders.add(recorder);
              return RecordAudioCaptureService(recorder: recorder);
            },
          ),
        ],
      );
      addTearDown(container.dispose);
      final old = container.read(audioCaptureServiceProvider);
      final first = recorders.single;
      first.permission = Completer<bool>();
      final pending = old.start();
      await first.permissionStarted.future;
      await container.read(brainSessionProvider.notifier).erase();
      await Future<void>.delayed(Duration.zero);
      expect(first.cancels, 1);
      expect(first.disposals, 1);
      first.permission!.complete(true);
      await pending;
      expect(first.starts, 0);
      expect(await old.isAvailable(), isFalse);
      expect(await old.isRecording(), isFalse);
      expect(await old.stop(), isNull);
      final fresh = container.read(audioCaptureServiceProvider);
      expect(identical(old, fresh), isFalse);
      await fresh.start();
      expect(recorders.last.starts, 1);
      expect(await fresh.isRecording(), isTrue);
      expect(await fresh.stop(), '/synthetic-private-recording.m4a');
    },
  );

  test('late stop cannot publish an erased recording path', () async {
    final recorder = _Recorder()..stopped = Completer<String?>();
    final service = RecordAudioCaptureService(recorder: recorder);
    final pending = service.stop();
    await service.dispose();
    recorder.stopped!.complete('/synthetic-private-old.m4a');
    expect(await pending, isNull);
  });

  test(
    'native cancel failure still disposes and revokes the Dart handle',
    () async {
      final recorder = _Recorder()..failCancel = true;
      final service = RecordAudioCaptureService(recorder: recorder);
      await service.dispose();
      await service.dispose();
      expect(recorder.cancels, 1);
      expect(recorder.disposals, 1);
      await service.start();
      expect(recorder.starts, 0);
    },
  );
}
