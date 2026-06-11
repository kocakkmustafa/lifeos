import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/errors/ai_service_exception.dart';
import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/offline_parse_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class GeminiService {
  /// Network timeout for all Gemini API calls.
  static const _httpTimeout = Duration(seconds: 30);

  static const _systemPrompt = '''
You are a Data Extraction Engine for LifeOS.
User will send a daily summary. You must extract data into a strictly valid JSON format.
Do not include markdown formatting (like ```json). Just raw JSON.

Schema:
{
  "sentiment": "string (positive/neutral/negative)",
  "summary": "string (max 1 sentence summary)",
  "advice": "string (personalized advice based on user identity/goals)",
  "lifestyle_actions": [
    {
      "category": "watch" | "read" | "play",
      "title": "string (exact title)",
      "status": "completed" | "in_progress",
      "rating": number (0-5, optional, null if not mentioned)
    }
  ],
  "habits_detected": ["string (e.g. drank water, ran 5km)"]
}

Rules:
- Only include lifestyle_actions when the user clearly mentions a movie, series, book, or game.
- Infer status from context: "watched", "finished", "read" → "completed"; "started", "watching", "reading", "playing" → "in_progress".
- Infer rating from strong sentiment words: "amazing", "masterpiece" → 5; "great" → 4; "good" → 3; "ok" → 2; "bad" → 1. If no clear sentiment about the item, set rating to null.
- habits_detected should capture exercise, hydration, sleep, meals, and other health/life habits.
- Always return valid JSON. Never wrap in markdown code blocks.
''';

  static const _metricSystemPrompt = '''
You are a Quantified Self AI.
Analyze the user's input and extract ANY trackable quantitative data.
If the user mentions food, drinks, activities, cigarettes, pages read, meditation minutes, etc., extract it.

Output STRICT JSON only. No markdown.

Schema:
{
  "items": [
    {
      "type": "TRACKABLE", 
      "label": "string (Short display label, e.g. 'Coffee', 'Burger', 'Reading', 'Running')",
      "value": number (The amount, e.g. 1, 200, 30. Use 1 if not specified but implied)",
      "unit": "string (The unit, e.g. 'cup', 'g', 'pages', 'mins', 'km', 'calories')",
      "calories": int (estimated calories. Positive for food, negative for exercise. 0 if not applicable),
      "details": "string (brief details, e.g. 'Black, no sugar', 'Sci-fi book')"
    }
  ]
}

Rules:
- Aggressively extract numbers. "Two coffees" -> value: 2, unit: "cups".
- If no unit is clear, use "count".
- For food, always try to estimate calories in the "calories" field, even if the main metric is "Startbuck coffee" (value: 1).
- Example: "I ran 5km" -> label: "Running", value: 5, unit: "km", calories: -300.
- Example: "Ate a burger" -> label: "Burger", value: 1, unit: "count", calories: 600.
''';

  static Future<List<Map<String, dynamic>>> analyzeInputForMetrics(
      String userText) async {
    // Offline fallback if API key is not configured
    if (!AiConfig.isConfigured) {
      debugPrint('[Gemini] API key not configured, using offline parser');
      return const OfflineParseService().parse(userText);
    }

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': '$_metricSystemPrompt\n\nUSER INPUT: $userText'}
          ]
        }
      ],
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
          .timeout(_httpTimeout);
    } on TimeoutException {
      throw const AiServiceException(
          'AI servis zaman aşımına uğradı. Lütfen tekrar dene.');
    }

    if (response.statusCode != 200) {
      throw const AiServiceException(
          'AI servise ulaşılamıyor. Lütfen daha sonra tekrar dene.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List<dynamic>?;

    if (candidates == null || candidates.isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    final text = candidates[0]['content']['parts'][0]['text'] as String;
    final cleanJson = _stripCodeFences(text);
    final parsed = jsonDecode(cleanJson) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(parsed['items'] ?? []);
  }

  static Future<String> generateDailyInsight(
      List<Map<String, dynamic>> dailyLogs, Map<String, dynamic> trends) async {
    // Cloud AI kapalıyken (AiConfig.cloudAiEnabled=false) HİÇBİR istek
    // çıkmaz — prompt kişisel log/trend verisi içerir (Apple 5.1.2(i)).
    if (!AiConfig.isConfigured) return "Keep going! You're doing great.";
    // Prepare context
    final logSummary = dailyLogs
        .map((l) => "${l['label']}: ${l['value']} ${l['unit']}")
        .join(", ");
    final trendSummary = trends.entries.take(5).map((e) {
      final key = e.key;
      final data = e.value;
      return "$key is ${data['pct'].toStringAsFixed(1)}% vs last week";
    }).join(", ");

    const prompt = '''
You are a proactive life coach.
Analyze the user's daily logs and weekly trends.
Give ONE sharp, actionable, and encouraging insight (max 2 sentences).
Focus on positive reinforcement or gentle correction if a bad habit is increasing.
Example: "Great job on the reading habit, it's up 50% this week! Remember to stay hydrated as water intake is slightly down."
''';
    final personaPrefix = MentorPersonaService.currentSync().systemPromptPrefix;

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  '$personaPrefix\n\n$prompt\n\nDaily Logs: $logSummary\nTrends: $trendSummary'
            }
          ]
        }
      ],
    });

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': AiConfig.apiKey,
            },
            body: body,
          )
          .timeout(_httpTimeout);

      if (response.statusCode != 200) return "Keep going! You're doing great.";

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = json['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return "Stay consistent!";

      return candidates[0]['content']['parts'][0]['text'] as String;
    } on TimeoutException {
      return "Focus on your goals today!";
    } catch (e) {
      return "Focus on your goals today!";
    }
  }

  static Future<Map<String, dynamic>?> analyzeHealthInput(String text) async {
    // Cloud AI kapalı → istek atmadan sessizce vazgeç (caller'lar null'ı
    // "AI yok" olarak ele alır).
    if (!AiConfig.isConfigured) return null;
    const prompt = '''
Analyze the input for Health/Performance data and return a JSON object.
- If it's a Strength Workout: {"type": "strength", "programName": "...", "exercises": {"Bench Press": [{"weight": 80, "reps": 8, "rpe": 9, "restTimeSeconds": 60}]}}
- If it's Cardio: {"type": "cardio", "distance": 5, "duration": 25, "pace": "5:00", "hrZone": "zone2"}
- If it's Nutrition: {"type": "nutrition", "protein": 40, "carbs": 50, "fat": 10, "calories": 450} (Estimate macros if not provided)
- If it's Hydration: {"type": "hydration", "amountMl": 250}
- If it's Caffeine: {"type": "caffeine", "amountMg": 100}
- If it's Supplement: {"type": "supplement", "name": "Creatine", "action": "restock"} (if user says 'Bought' or 'New') or {"type": "supplement", "name": "Creatine", "action": "log"} (if user says 'Took' or 'Had')
- If it's Recovery: {"type": "recovery", "sleepHours": 8, "sleepQuality": 85, "soreness": ["Left Knee"]}

Return ONLY the JSON. Do not include markdown formatting or extra text.
''';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': '$prompt\n\nInput: "$text"'}
          ]
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      }
    });

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': AiConfig.apiKey,
            },
            body: body,
          )
          .timeout(_httpTimeout);

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final textResult =
          json['candidates'][0]['content']['parts'][0]['text'] as String;
      return jsonDecode(textResult) as Map<String, dynamic>;
    } on TimeoutException {
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<String> analyzeAndProcess(String userText) async {
    // KRİTİK: bu guard network çağrısından ÖNCE durur — prompt kimlik
    // bağlamı (yaş, rahatsızlıklar, ilaçlar) + hafıza özetleri içerir ve
    // key geçersiz olsa bile gövde Google'a iletilmiş olurdu (5.1.2(i)).
    if (!AiConfig.isConfigured) {
      throw const AiServiceException(
          'Bulut AI bu sürümde kapalı — analiz cihaz-içi AI ile yapılır.');
    }
    // Load User Identity, Smart Memory and long-term memory cards.
    final identityContext = await _loadIdentityContext();
    final memoryContext = await _loadSmartMemoryContext();
    final factsContext = await MemoryFactsService().promptContextBlock();
    final personaPrefix = MentorPersonaService.currentSync().systemPromptPrefix;

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  '$personaPrefix\n\n$_systemPrompt$identityContext$memoryContext$factsContext\n\nUSER PROMPT: $userText'
            }
          ]
        }
      ],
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
          .timeout(_httpTimeout);
    } on TimeoutException {
      throw const AiServiceException(
          'AI servis zaman aşımına uğradı. Lütfen tekrar dene.');
    }

    if (response.statusCode != 200) {
      throw const AiServiceException(
          'AI servise ulaşılamıyor. Lütfen daha sonra tekrar dene.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    final parts = (candidates[0]['content']['parts'] as List<dynamic>?) ?? [];
    if (parts.isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    final text = parts[0]['text'] as String? ?? '';
    if (text.trim().isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    return _stripCodeFences(text.trim());
  }

  static String _stripCodeFences(String input) {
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

  static Future<String> analyzeImage(File imageFile, String userPrompt) async {
    // Görsel + kimlik bağlamı cihazdan çıkmadan kes (bkz. analyzeAndProcess).
    if (!AiConfig.isConfigured) {
      throw const AiServiceException(
          'Bulut AI bu sürümde kapalı — analiz cihaz-içi AI ile yapılır.');
    }
    final identityContext = await _loadIdentityContext();
    final memoryContext = await _loadSmartMemoryContext();

    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  '$_systemPrompt$identityContext$memoryContext\n\nUSER PROMPT: $userPrompt\n\nINSTRUCTION: Analyze the attached image details specifically (e.g. food type, environment, screen content) and incorporate them into your advice.'
            },
            {
              'inline_data': {'mime_type': 'image/jpeg', 'data': base64Image}
            }
          ]
        }
      ],
    });

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent');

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
          .timeout(_httpTimeout);
    } on TimeoutException {
      throw const AiServiceException(
          'AI servis zaman aşımına uğradı. Lütfen tekrar dene.');
    }

    if (response.statusCode != 200) {
      throw const AiServiceException(
          'AI görsel servise ulaşılamıyor. Lütfen daha sonra tekrar dene.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    final parts = (candidates[0]['content']['parts'] as List<dynamic>?) ?? [];
    if (parts.isEmpty) {
      throw const AiServiceException('AI yanıt üretemedi.');
    }

    final text = parts[0]['text'] as String? ?? '';
    return _stripCodeFences(text.trim());
  }

  static Future<String> _loadIdentityContext() async {
    final identityMap = HiveService.readUserIdentity();
    if (identityMap != null) {
      final identity = UserIdentity.fromMap(identityMap);
      return "\n\nUSER CONTEXT:\n"
          "Age: ${identity.biometrics.age}\n"
          "Gender: ${identity.biometrics.gender}\n"
          "Goals: ${identity.fitness.goalType.name}\n"
          "Conditions: ${identity.health.conditions.join(', ')}\n"
          "Habits/Medications: ${identity.health.medications.join(', ')}\n";
    }
    return "";
  }

  static Future<String> _loadSmartMemoryContext() async {
    try {
      // Fetch summaries from the hidden cache
      final summaries = HiveService.readAiContextSummaries();
      if (summaries.isEmpty) return "";

      // Sort by end date descending (newest first)
      summaries.sort(
          (a, b) => (b['endDate'] as String).compareTo(a['endDate'] as String));

      // Take the last 3 summaries to keep context window manageable
      final recent = summaries.take(3);

      final sb = StringBuffer();
      sb.writeln("\n\nLONG-TERM MEMORY (PAST WEEKS):");
      for (final s in recent) {
        sb.writeln("Week of ${s['startDate']} to ${s['endDate']}:");
        sb.writeln(s['summary']);
        sb.writeln("---");
      }
      return sb.toString();
    } catch (e) {
      // Fail silently, don't block analysis
      return "";
    }
  }
}
