import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gemma/flutter_gemma.dart' show PreferredBackend;
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';

/// `gemmaProfileFromName` (dart-define ayrıştırıcı) + `GemmaModelSpec.forProfile`
/// (model kataloğu) saf-değer testleri. flutter_gemma enum'ları `.name` ile
/// kontrol edilir → testin flutter_gemma'yı doğrudan import etmesi gerekmez.
void main() {
  group('gemmaProfileFromName', () {
    test(
      'tanınan değerler doğru profile çevrilir (case-insensitive + trim)',
      () {
        expect(gemmaProfileFromName('basic'), GemmaModelProfile.basic);
        expect(gemmaProfileFromName('standard'), GemmaModelProfile.standard);
        expect(gemmaProfileFromName('full'), GemmaModelProfile.full);
        expect(gemmaProfileFromName('  FULL '), GemmaModelProfile.full);
        expect(gemmaProfileFromName('Basic'), GemmaModelProfile.basic);
      },
    );

    test('boş/null/tanınmayan → fallback (varsayılan standard)', () {
      expect(gemmaProfileFromName(''), GemmaModelProfile.standard);
      expect(gemmaProfileFromName(null), GemmaModelProfile.standard);
      expect(gemmaProfileFromName('xyz'), GemmaModelProfile.standard);
    });

    test('fallback override edilebilir', () {
      expect(
        gemmaProfileFromName('', fallback: GemmaModelProfile.basic),
        GemmaModelProfile.basic,
      );
      expect(
        gemmaProfileFromName(null, fallback: GemmaModelProfile.full),
        GemmaModelProfile.full,
      );
    });
  });

  group('GemmaModelSpec.forProfile — placeholder yok, doğru eşleşmeler', () {
    final basic = GemmaModelSpec.forProfile(GemmaModelProfile.basic);
    final std = GemmaModelSpec.forProfile(GemmaModelProfile.standard);
    final full = GemmaModelSpec.forProfile(GemmaModelProfile.full);

    test('tüm profillerin indirme URL\'i DOLU (placeholder kalmadı)', () {
      expect(basic.downloadUrl, isNotEmpty);
      expect(std.downloadUrl, isNotEmpty);
      expect(full.downloadUrl, isNotEmpty);
    });

    test('tüm profiller LiteRT-LM kullanır (tek modüler inference motoru)', () {
      for (final spec in [basic, std, full]) {
        expect(spec.downloadUrl, endsWith('.litertlm'));
        expect(spec.fileType.name, 'litertlm');
      }
      for (final spec in [std, full]) {
        expect(spec.modelType.name, 'gemma4');
        expect(spec.supportImage, isTrue);
        expect(spec.capabilities.contains(AiCapability.vision), isTrue);
      }
    });

    test('basic = Gemma 3 1B `.litertlm` gemmaIt; native function-call YOK', () {
      expect(basic.downloadUrl, contains('Gemma3-1B-IT_multi-prefill'));
      expect(basic.fileType.name, 'litertlm');
      expect(basic.modelType.name, 'gemmaIt');
      // gemmaIt 1B: native tool-token yok → JSON-fallback yolu (functionCall vermedik).
      expect(basic.capabilities.contains(AiCapability.functionCall), isFalse);
      expect(basic.supportImage, isFalse);
      expect(basic.supportAudio, isFalse);
      // 1B int4 .task derlenmiş KV-cache tavanı.
      expect(basic.maxTokens, 1024);
    });

    test('CPU/GPU politikası NPU seçmez', () {
      expect(preferredBackendForProfile(GemmaModelProfile.basic).name, 'cpu');
      expect(
        preferredBackendForProfile(GemmaModelProfile.standard).name,
        'gpu',
      );
      expect(preferredBackendForProfile(GemmaModelProfile.full).name, 'gpu');

      final standard = GemmaModelSpec.forProfile(GemmaModelProfile.standard);
      expect(lifeOsBackendFor(standard, PreferredBackend.cpu).name, 'cpu');
      expect(lifeOsBackendFor(standard, PreferredBackend.gpu).name, 'gpu');
      expect(lifeOsBackendFor(standard, PreferredBackend.npu).name, 'gpu');
    });

    test('ses tiering: yalnız full native ses (transcribe)', () {
      expect(full.supportAudio, isTrue);
      expect(full.capabilities.contains(AiCapability.transcribe), isTrue);
      expect(std.supportAudio, isFalse);
      expect(std.capabilities.contains(AiCapability.transcribe), isFalse);
      expect(basic.capabilities.contains(AiCapability.transcribe), isFalse);
    });

    test('tier eşlemesi modelId ile tutarlı', () {
      expect(basic.tier, AiTier.basic);
      expect(std.tier, AiTier.standard);
      expect(full.tier, AiTier.full);
      expect(std.modelId, 'gemma-4-e2b');
      expect(full.modelId, 'gemma-4-e4b');
    });
  });
}
