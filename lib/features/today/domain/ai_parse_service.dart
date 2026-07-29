import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// Builds a minimal prompt and parses the AI response into [AiParseResult].
///
/// Hard rules:
/// - Output MUST be strict JSON conforming to our schema.
/// - Prompt kept under ~400 tokens for economy.
/// - If uncertain, AI returns confidence < 0.6 and includes `unknown` action.
///
/// v2 F1 (denetim 2026-07-29): bulut kapalıyken (store build'lerinin normal
/// hâli) CİHAZ-İÇİ Gemma yedeği eklendi — Plus-paywall'lı bu özellik mağaza
/// sürümünde HİÇBİR ZAMAN çalışmıyordu; ödeyen kullanıcı hep "bulut kapalı"
/// görüyordu. Yedek, memory_fact_classifier ile aynı ilkeyi izler:
/// yalnız ŞEMA-BAĞLI çıkarım ([LocalAiService.extractStructured]) —
/// v2 araştırması Gemma'yı serbest üretimde %79+ halüsinasyonlu, şema-bağlı
/// çıkarımda güvenli bulmuştu. Model kurulu değilse dürüst cloudDisabled.
class AiParseService {
  const AiParseService({LocalAiService? localAi}) : _localAi = localAi;

  final LocalAiService? _localAi;

  static const _systemPrompt = '''
You are a LifeOS Data Extraction AI. 
Parse the user's journal entry and return ONLY valid JSON.
No markdown. No explanation.

Schema:
{
  "confidence": 0.0-1.0,
  "actions": [
    {
      "type": "health_log"|"education_log"|"finance_tx"|"life_alignment"|"unknown",
      "date": "YYYY-MM-DD",
      ...type-specific fields
    }
  ]
}

health_log fields: calories(int), protein_g(int), carbs_g(int), fats_g(int), water_ml(int), sleep_hours(num), cardio_minutes(int), workout_completed(bool), stretch_completed(bool)
education_log fields: course_name(str), minutes_studied(int), completed(bool)
finance_tx fields: tx_type("income"|"expense"|"saving"|"invest"|"withdraw"), amount(num), category(str), note(str)
life_alignment fields: alignment_score(0-100), note(str)
unknown fields: reason(str)

Rules:
- Extract ALL trackable data from the input.
- One action per distinct data category detected.
- If unsure about any field, omit it.
- If the entire input is ambiguous, return confidence < 0.6 with an unknown action.
- Always return valid JSON array of actions.
''';

  /// Build prompt and call Gemini, return parsed result.
  Future<AiParseResult> parse(AiInput input) async {
    // v2 L12.2 — BULUT AI KİLL-SWITCH DELİĞİ (adversarial denetim bulgusu).
    //
    // `AiConfig.cloudAiEnabled` store build'lerinde false, `apiKey` boş; ama
    // bu metot bayrağı HİÇ okumuyordu ve kullanıcının serbest günlük metnini
    // doğrudan generativelanguage.googleapis.com'a POST ediyordu. Anahtar boş
    // olduğu için Google 400 dönüyor — yani cevap gelmiyor — AMA İSTEK GÖVDESİ
    // (kişisel metin) ZATEN GÖNDERİLMİŞ OLUYOR. Uygulamanın kendi vaadi:
    // "sorularınız ve günlükleriniz cihazdan ÇIKMAZ" (legalPrivacyS1P8,
    // yourDataAiBody, privacyHook3). Kapı burada kurulur; bayrak kapalıyken
    // ağa HİÇBİR ŞEY çıkmaz.
    if (!AiConfig.isConfigured) {
      // Cihaz-içi yol: metin CİHAZDAN ÇIKMAZ (gizlilik vaadiyle uyumlu).
      final local = _localAi;
      if (local != null && await local.isAvailable()) {
        return _parseOnDevice(local, input);
      }
      throw const AiParseException.cloudDisabled();
    }
    final todayStr = DateTime.now().toIso8601String().split('T')[0];

    final userPrompt =
        'Today: $todayStr\nSource: ${input.sourceType}\n\n${input.rawText}';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': '$_systemPrompt\n\nUSER INPUT:\n$userPrompt'}
          ]
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      },
    });

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent');

    final http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': AiConfig.apiKey,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw AiParseException(
          'AI servis zaman aşımına uğradı. Lütfen tekrar dene.');
    }

    if (response.statusCode != 200) {
      throw AiParseException('API error ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return _emptyResult;
    }

    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      // No candidates (e.g. safety block or empty response) — degrade to a
      // low-confidence empty result instead of crashing the entry flow.
      return _emptyResult;
    }

    final text = _extractText(candidates.first);
    if (text == null || text.trim().isEmpty) {
      return _emptyResult;
    }

    final cleanText = _stripCodeFences(text.trim());

    try {
      final parsed = jsonDecode(cleanText);
      if (parsed is! Map<String, dynamic>) {
        return _emptyResult;
      }
      return AiParseResult.fromJson(parsed);
    } catch (e) {
      throw AiParseException('JSON parse failed: $e');
    }
  }

  /// Low-confidence, no-action result. Because [AiParseResult.needsConfirmation]
  /// is true when confidence < 0.6, a malformed/empty Gemini response routes to
  /// the manual confirmation path rather than throwing.
  static const _emptyResult = AiParseResult(confidence: 0.0, actions: []);

  /// Cihaz-içi çıkarım şeması — bulut yolunun _systemPrompt şemasının düz
  /// (flat) karşılığı. `AiAction.fromJson` alanları data haritasından
  /// okuduğu için eylem alanları tek seviyede toplanır.
  static const _onDeviceSchema = <String, Object?>{
    'type': 'object',
    'properties': {
      'confidence': {'type': 'number'},
      'actions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'type': {
              'type': 'string',
              'enum': [
                'health_log',
                'education_log',
                'finance_tx',
                'life_alignment',
                'unknown',
              ],
            },
            'date': {'type': 'string'},
            'calories': {'type': 'integer'},
            'protein_g': {'type': 'integer'},
            'carbs_g': {'type': 'integer'},
            'fats_g': {'type': 'integer'},
            'water_ml': {'type': 'integer'},
            'sleep_hours': {'type': 'number'},
            'cardio_minutes': {'type': 'integer'},
            'workout_completed': {'type': 'boolean'},
            'stretch_completed': {'type': 'boolean'},
            'course_name': {'type': 'string'},
            'minutes_studied': {'type': 'integer'},
            'completed': {'type': 'boolean'},
            'tx_type': {
              'type': 'string',
              'enum': ['income', 'expense', 'saving', 'invest', 'withdraw'],
            },
            'amount': {'type': 'number'},
            'category': {'type': 'string'},
            'note': {'type': 'string'},
            'alignment_score': {'type': 'integer'},
            'reason': {'type': 'string'},
          },
          'required': ['type'],
        },
      },
    },
    'required': ['confidence', 'actions'],
  };

  /// Cihaz-içi Gemma ile şema-bağlı çıkarım. Başarısız/şema-dışı çıktı →
  /// düşük güvenli boş sonuç: akış manuel onaya düşer, UYDURMA VERİ ÜRETİLMEZ.
  Future<AiParseResult> _parseOnDevice(
      LocalAiService ai, AiInput input) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    try {
      final out = await ai.extractStructured(
        'Extract trackable data from this journal entry as actions. '
        'Today is $todayStr; use it when the entry says today. '
        'Use type "unknown" with a reason when unsure. '
        'Omit any field you are not sure about — never invent values. '
        'Entry: "${input.rawText}"',
        _onDeviceSchema,
      );
      return AiParseResult.fromJson(Map<String, dynamic>.from(out));
    } catch (_) {
      return _emptyResult;
    }
  }

  /// Safely walks `candidate['content']['parts'][0]['text']`, returning null if
  /// any hop is missing or the wrong type.
  String? _extractText(dynamic candidate) {
    if (candidate is! Map) return null;
    final content = candidate['content'];
    if (content is! Map) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;
    final first = parts.first;
    if (first is! Map) return null;
    final text = first['text'];
    return text is String ? text : null;
  }

  String _stripCodeFences(String input) {
    var result = input;
    if (result.startsWith('```json')) {
      result = result.substring(7);
    } else if (result.startsWith('```')) {
      result = result.substring(3);
    }
    if (result.endsWith('```')) {
      result = result.substring(0, result.length - 3);
    }
    return result.trim();
  }
}

class AiParseException implements Exception {
  final String message;
  AiParseException(this.message);

  /// Bulut AI derleme zamanında kapalı (store build'lerinin normal hâli).
  /// Ekran bunu "hata" gibi değil, "bu özellik bu sürümde cihaz-içi AI ile
  /// çalışır" biçiminde sunmalı — mesaj l10n'dan gelir, burada anahtar taşınır.
  const AiParseException.cloudDisabled() : message = 'cloudDisabled';

  bool get isCloudDisabled => message == 'cloudDisabled';

  @override
  String toString() => 'AiParseException: $message';
}
