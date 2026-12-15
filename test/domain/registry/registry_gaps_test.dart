import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

import 'registry_test_support.dart';

/// LIFE-101b sözleşme boşlukları: zarf fromJson, geçiş kuralları, metin/liste
/// içerik kuralları ve tek null kuralı (ortak vektörler ayrıca sabitler).

const _validator = RegistryValidator(nowMs: _now);
int _now() => kTestNowMs;

RegistryEnvelope _env(Random r, String kind) {
  for (;;) {
    final e = randomValidEnvelope(r);
    if (e.kind == kind) {
      return e.copyWith(clearDeletedAt: true);
    }
  }
}

void main() {
  group('zarf fromJson', () {
    test('toJson → fromJson gidiş-dönüşü 200 örnekte aynı', () {
      final r = Random(kSeed + 101);
      for (var i = 0; i < 200; i++) {
        final e = randomValidEnvelope(r);
        final back = RegistryEnvelope.fromJson(e.toJson());
        expect(back.toJson(), e.toJson());
        expect(_validator.validate(back), isEmpty);
      }
    });

    test('zarf düzeyinde bilinmeyen alan reddedilir', () {
      final json = randomValidEnvelope(Random(1)).toJson()..['extra'] = 1;
      expect(
        () => RegistryEnvelope.fromJson(json),
        throwsA(
          isA<EnvelopeFormatException>().having(
            (x) => x.code,
            'code',
            'unknownEnvelopeField',
          ),
        ),
      );
      expect(_validator.validateJson(json), [
        RegistryViolation.unknownEnvelopeField,
      ]);
    });

    test('her zorunlu zarf alanı eksik ya da null ise reddedilir', () {
      final base = randomValidEnvelope(Random(2)).toJson();
      const required = [
        'id',
        'ownerRef',
        'kind',
        'kindVersion',
        'occurredAt',
        'recordedAt',
        'localDay',
        'utcOffsetMinutes',
        'source',
        'revision',
        'payload',
      ];
      for (final k in required) {
        final missing = Map<String, Object?>.of(base)..remove(k);
        final nulled = Map<String, Object?>.of(base)..[k] = null;
        for (final j in [missing, nulled]) {
          expect(_validator.validateJson(j), [
            RegistryViolation.malformedEnvelope,
          ], reason: k);
        }
      }
    });

    test(
      'null kuralı: deletedAt/group/visible null ya da yok = varsayılan',
      () {
        final base = randomValidEnvelope(Random(3)).toJson();
        for (final k in ['deletedAt', 'group', 'visible']) {
          for (final j in [
            Map<String, Object?>.of(base)..remove(k),
            Map<String, Object?>.of(base)..[k] = null,
          ]) {
            final e = RegistryEnvelope.fromJson(j);
            expect(e.deletedAt == null || k != 'deletedAt', isTrue);
            expect(e.group == null || k != 'group', isTrue);
            expect(e.visible || k != 'visible', isTrue);
          }
        }
      },
    );

    test('yanlış türlü alan ve bilinmeyen source reddedilir', () {
      final base = randomValidEnvelope(Random(4)).toJson();
      expect(_validator.validateJson({...base, 'revision': 1.5}), [
        RegistryViolation.malformedEnvelope,
      ]);
      expect(_validator.validateJson({...base, 'source': 'robot'}), [
        RegistryViolation.malformedEnvelope,
      ]);
      expect(_validator.validateJson({...base, 'payload': 'x'}), [
        RegistryViolation.malformedEnvelope,
      ]);
    });
  });

  group('validateTransition', () {
    final r = Random(kSeed + 102);
    final prev = _env(r, kKindCaptureInput);
    final next = prev.copyWith(revision: prev.revision + 1);

    test('geçerli geçiş boş döner (recordedAt eşit ya da ileri)', () {
      expect(_validator.validateTransition(prev, next), isEmpty);
      expect(
        _validator.validateTransition(
          prev,
          next.copyWith(recordedAt: prev.recordedAt + 5),
        ),
        isEmpty,
      );
    });

    test('kindVersion değişimi reddedilir', () {
      expect(
        _validator.validateTransition(prev, next.copyWith(kindVersion: 2)),
        [RegistryViolation.kindVersionChanged],
      );
    });

    test('recordedAt gerilemesi reddedilir', () {
      expect(
        _validator.validateTransition(
          prev,
          next.copyWith(recordedAt: prev.recordedAt - 1),
        ),
        [RegistryViolation.recordedAtRegressed],
      );
    });

    test('ownerRef ve kind değişimi reddedilir', () {
      expect(
        _validator.validateTransition(prev, next.copyWith(ownerRef: 'baska')),
        [RegistryViolation.identityChanged],
      );
      expect(
        _validator.validateTransition(prev, next.copyWith(kind: kKindEvent)),
        [RegistryViolation.identityChanged],
      );
    });

    test('revizyon yalnız +1', () {
      for (final bad in [-3, 0, 2, 3]) {
        expect(
          _validator.validateTransition(
            prev,
            next.copyWith(revision: prev.revision + bad),
          ),
          [RegistryViolation.revisionNotIncrement],
          reason: '+$bad',
        );
      }
    });
  });

  group('metin, liste ve null kuralları', () {
    final r = Random(kSeed + 103);
    final memory = _env(r, kKindMemory);
    final inference = _env(r, kKindInference);

    test('boşluktan ibaret metin reddedilir', () {
      for (final s in [' ', '\t', ' \n ', ' ']) {
        expect(_validator.validate(memory.copyWith(payload: {'text': s})), [
          RegistryViolation.invalidPayload,
        ], reason: 'text="$s"');
      }
    });

    test('boş liste elemanı ve UUID olmayan kimlik reddedilir', () {
      for (final bad in ['', '  ', 'abc', '1234']) {
        expect(
          _validator.validate(
            memory.copyWith(
              payload: {
                'text': 'a',
                'relatedIds': [bad],
              },
            ),
          ),
          [RegistryViolation.invalidPayload],
          reason: 'relatedIds=[$bad]',
        );
        expect(
          _validator.validate(
            inference.copyWith(
              payload: {
                'statement': 's',
                'confidence': 0.5,
                'basisIds': [randomUuid(r), bad],
              },
            ),
          ),
          [RegistryViolation.invalidPayload],
          reason: 'basisIds=[.., $bad]',
        );
      }
      expect(
        _validator.validate(
          memory.copyWith(payload: {'text': 'a', 'relatedIds': <String>[]}),
        ),
        isEmpty,
      );
    });

    test('yükte açık null = alan yok (isteğe bağlı ok, zorunlu eksik)', () {
      expect(
        _validator.validate(
          memory.copyWith(payload: {'text': 'a', 'relatedIds': null}),
        ),
        isEmpty,
      );
      expect(_validator.validate(memory.copyWith(payload: {'text': null})), [
        RegistryViolation.missingPayloadField,
      ]);
    });

    test('recordedAt gelecekte olamaz; şimdi sınırı geçerli', () {
      expect(
        _validator.validate(memory.copyWith(recordedAt: kTestNowMs)),
        isEmpty,
      );
      expect(_validator.validate(memory.copyWith(recordedAt: kTestNowMs + 1)), [
        RegistryViolation.recordedInFuture,
      ]);
    });
  });
}
