import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class SmartMemoryService {
  static const int _summaryThreshold = 7;

  /// Checks if we need to generate a new weekly summary.
  /// Should be called periodically (e.g. on app start or after a new entry).
  static Future<void> checkForWeeklySummary() async {
    // v2 L12.2 — aynı kill-switch deliği, üstelik DAHA kötü tetiklenme:
    // bu metot `app_shell` içinden HER AÇILIŞTA koşulsuz çağrılıyordu ve
    // 7 birikmiş günlük not olunca ham not metnini Google'a gönderiyordu.
    // Kullanıcı hiçbir şeye dokunmadan kişisel metni cihazdan çıkıyordu.
    if (!AiConfig.isConfigured) return;
    debugPrint('Checking for Smart Memory summary...');

    // 1. Günlük notlar — LEGACY kutu + GÜNCEL günlük kayıtları birlikte.
    //
    // v2 L-061: burası yalnız `readDailyNotes()` okuyordu, yani `lifeos_daily
    // _notes` LEGACY kutusunu. `JournalProvider.migrateLegacyNotes()` o kutuyu
    // güncel `journal_entries`'e taşıyor ve `writeDailyNote`'un lib içinde 0
    // UI çağıranı var → YENİ kullanıcıda o kutu HİÇ dolmuyor. Sonuç: bulut AI
    // açılsa bile içgörü üretilemiyordu (yapısal boşluk, ikinci kat).
    final allNotes = _collectNotes();
    if (allNotes.isEmpty) return;

    // Sort by date (Assuming dateKey is comparable, e.g. YYYY-MM-DD or simple string sort works for ISO-like)
    // Actually dateKey is usually YYYYMMDD or similar. Let's strict sort.
    allNotes.sort((a, b) => (b['dateKey'] as String)
        .compareTo(a['dateKey'] as String)); // Newest first

    // 2. Get existing summaries
    final summaries = HiveService.readAiContextSummaries();

    // Find the date of the last summary
    String? lastSummaryDate;
    if (summaries.isNotEmpty) {
      // Sort summaries by 'endDate' desc
      summaries.sort(
          (a, b) => (b['endDate'] as String).compareTo(a['endDate'] as String));
      lastSummaryDate = summaries.first['endDate'] as String?;
    }

    // 3. Filter notes that are NEWER than lastSummaryDate
    final newNotes = <Map<String, dynamic>>[];
    for (final note in allNotes) {
      final dateKey = note['dateKey'] as String;
      if (lastSummaryDate == null || dateKey.compareTo(lastSummaryDate) > 0) {
        newNotes.add(note);
      }
    }

    // 4. If we have enough new notes, generate summary
    if (newNotes.length >= _summaryThreshold) {
      debugPrint(
          'Found ${newNotes.length} unsummarized notes. Generating summary...');

      // Take the oldest 7 of these "new" notes to form a contiguous block
      // (Actually, we should probably summarize chunks of 7. Let's take the *oldest* 7 from the new batch to keep chronological order)
      newNotes.sort((a, b) => (a['dateKey'] as String)
          .compareTo(b['dateKey'] as String)); // Oldest first

      final chunkToSummarize = newNotes.take(_summaryThreshold).toList();
      final startDate = chunkToSummarize.first['dateKey'] as String;
      final endDate = chunkToSummarize.last['dateKey'] as String;

      final sb = StringBuffer();
      for (final note in chunkToSummarize) {
        sb.writeln("Date: ${note['dateKey']}");
        sb.writeln("Content: ${note['note']}");
        sb.writeln("---");
      }

      final summaryJsonStr = await _generateSummary(sb.toString());
      if (summaryJsonStr != null) {
        try {
          // Clean potential code fences
          final cleanedJson = summaryJsonStr
              .replaceAll('```json', '')
              .replaceAll('```', '')
              .trim();
          final Map<String, dynamic> insight = jsonDecode(cleanedJson);

          insight['startDate'] = startDate;
          insight['endDate'] = endDate;
          insight['weekNumber'] = (chunkToSummarize.length / 7).ceil();

          // Save valid JSON to new box
          await HiveService.writeWeeklyInsight(insight);
          debugPrint('✅ Weekly Insight saved: ${insight['top_activity']}');

          // Save summary text to old box for Context Injection
          final summaryId = 'summary_${startDate}_$endDate';
          await HiveService.writeAiContextSummary(summaryId, {
            'id': summaryId,
            'startDate': startDate,
            'endDate': endDate,
            'summary': insight['weekly_summary'] ?? '',
            'generatedAt': DateTime.now().toIso8601String(),
          });
        } catch (e) {
          debugPrint('❌ Failed to parse/save Weekly Insight JSON: $e');
          // Fallback: save raw text if JSON fails
          final summaryId = 'summary_${startDate}_$endDate';
          await HiveService.writeAiContextSummary(summaryId, {
            'id': summaryId,
            'startDate': startDate,
            'endDate': endDate,
            'summary': summaryJsonStr,
            'generatedAt': DateTime.now().toIso8601String(),
          });
        }
      }
    } else {
      debugPrint(
          'Not enough new notes for summary. (${newNotes.length}/$_summaryThreshold)');
    }
  }


  /// Legacy kutu + güncel günlük kayıtları, `{dateKey, note}` biçiminde
  /// birleşik ve tarihe göre TEKİL. Güncel kayıt legacy'yi ezer.
  static List<Map<String, dynamic>> _collectNotes() {
    final byDate = <String, String>{};

    for (final n in HiveService.readDailyNotes()) {
      final key = n['dateKey'] as String?;
      final note = n['note'] as String?;
      if (key == null || key.isEmpty) continue;
      if (note == null || note.trim().isEmpty) continue;
      byDate[key] = note;
    }

    // Güncel günlük kayıtları (`journal_entries`).
    final raw = HiveService.readBox('journal_entries');
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final content = (map['content'] as String? ?? '').trim();
        if (content.isEmpty) continue;
        final dateStr = map['date'] as String?;
        final parsed = dateStr == null ? null : DateTime.tryParse(dateStr);
        if (parsed == null) continue;
        final key = '${parsed.year.toString().padLeft(4, '0')}-'
            '${parsed.month.toString().padLeft(2, '0')}-'
            '${parsed.day.toString().padLeft(2, '0')}';
        // Aynı güne birden çok giriş varsa birleştir — kaybetme.
        byDate[key] =
            byDate.containsKey(key) ? '${byDate[key]}\n$content' : content;
      }
    }

    return [
      for (final e in byDate.entries) {'dateKey': e.key, 'note': e.value},
    ];
  }

  static Future<String?> _generateSummary(String rawNotes) async {
    const systemPrompt = '''
You are the "Smart Memory" of an AI LifeOS.
Your goal is to compress raw daily journal entries into a structured weekly insight.
Analyze the provided journal entries and output a strictly valid JSON object.
The JSON must have this exact schema:
{
  "mood_score": (int 1-10, average mood),
  "energy_level": (int 1-10, average energy),
  "top_activity": (string, main activity or focus),
  "health_note": (string, brief comment on weight/sleep/energy),
  "weekly_summary": (string, dense 1-paragraph summary of weight trends, mood shifts, and key achievements)
}

Do NOT output Markdown formatting (like ```json ... ```). Output ONLY the raw JSON string.
''';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': '$systemPrompt\n\nRAW DATA:\n$rawNotes'}
          ]
        }
      ],
    });

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent');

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
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        debugPrint(
            'Smart Memory API Error: ${response.statusCode} ${response.body}');
        return null;
      }

      final json = jsonDecode(response.body);
      final text =
          json['candidates'][0]['content']['parts'][0]['text'] as String;
      return text;
    } on TimeoutException {
      debugPrint('Smart Memory Exception: request timed out');
      return null;
    } catch (e) {
      debugPrint('Smart Memory Exception: $e');
      return null;
    }
  }
}
