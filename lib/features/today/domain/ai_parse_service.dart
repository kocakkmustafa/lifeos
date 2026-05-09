import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// Builds a minimal prompt and parses the Gemini response into [AiParseResult].
///
/// Hard rules:
/// - Output MUST be strict JSON conforming to our schema.
/// - Prompt kept under ~400 tokens for economy.
/// - If uncertain, AI returns confidence < 0.6 and includes `unknown` action.
class AiParseService {
  const AiParseService();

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
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=${AiConfig.apiKey}');

    final http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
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

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List<dynamic>?;

    if (candidates == null || candidates.isEmpty) {
      throw AiParseException('No candidates returned');
    }

    final text = candidates[0]['content']['parts'][0]['text'] as String;
    final cleanText = _stripCodeFences(text.trim());

    try {
      final parsed = jsonDecode(cleanText) as Map<String, dynamic>;
      return AiParseResult.fromJson(parsed);
    } catch (e) {
      throw AiParseException('JSON parse failed: $e');
    }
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

  @override
  String toString() => 'AiParseException: $message';
}
