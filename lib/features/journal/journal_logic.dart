import 'dart:convert';
import 'dart:io';

import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';

/// Result object returned to the UI after processing a Z Report.
class ZReportResult {
  final String sentiment;
  final String summary;
  final String advice;
  final List<String> savedTitles;
  final List<String> habitsDetected;

  const ZReportResult({
    required this.sentiment,
    required this.summary,
    required this.advice,
    required this.savedTitles,
    required this.habitsDetected,
  });

  String get displayMessage {
    final parts = <String>[];
    if (savedTitles.isNotEmpty) {
      parts.add('Auto-logged: ${savedTitles.join(", ")}');
    }
    if (habitsDetected.isNotEmpty) {
      parts.add('Habits: ${habitsDetected.join(", ")}');
    }
    if (parts.isEmpty) {
      parts.add(summary.isNotEmpty ? summary : 'Analysis complete.');
    }
    final emoji = sentiment == 'positive'
        ? '😊'
        : sentiment == 'negative'
            ? '😔'
            : '😐';
    return '🤖 $emoji ${parts.join(" • ")}';
  }
}

class ZReportProcessor {
  /// Sends [userText] to Gemini, parses the structured JSON,
  /// auto-saves lifestyle items, and returns a summary.
  static Future<ZReportResult> processZReport(String userText,
      {File? imageFile}) async {
    // 1. Call Gemini
    final rawJson = imageFile != null
        ? await GeminiService.analyzeImage(imageFile, userText)
        : await GeminiService.analyzeAndProcess(userText);

    // 2. Parse JSON
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(rawJson) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException(
        'Failed to parse Gemini response as JSON.\n'
        'Raw response: $rawJson',
      );
    }

    final sentiment = data['sentiment']?.toString() ?? 'neutral';
    final summary = data['summary']?.toString() ?? '';
    final advice = data['advice']?.toString() ?? '';
    final habitsDetected = <String>[];
    if (data['habits_detected'] is List) {
      for (final h in data['habits_detected'] as List) {
        if (h is String) habitsDetected.add(h);
      }
    }

    // 3. Auto-save lifestyle actions
    final savedTitles = <String>[];
    if (data['lifestyle_actions'] is List) {
      for (final action in data['lifestyle_actions'] as List) {
        if (action is! Map) continue;
        final map = Map<String, dynamic>.from(action);
        final title = map['title']?.toString();
        if (title == null || title.isEmpty) continue;

        final categoryStr = map['category']?.toString() ?? 'watch';
        final category = ActivityCategory.values.firstWhere(
          (c) => c.name == categoryStr,
          orElse: () => ActivityCategory.watch,
        );

        final statusStr = map['status']?.toString() ?? 'completed';
        final status = statusStr == 'in_progress'
            ? ActivityStatus.inProgress
            : ActivityStatus.completed;

        final ratingRaw = map['rating'];
        final rating = ratingRaw is num ? ratingRaw.toDouble() : null;

        final activity = LifestyleActivity.create(
          category: category,
          title: title,
          status: status,
          rating: rating,
        );

        await LifestyleWriter.addActivity(activity);
        savedTitles.add(title);
      }
    }

    // 4. Return result
    return ZReportResult(
      sentiment: sentiment,
      summary: summary,
      advice: advice,
      savedTitles: savedTitles,
      habitsDetected: habitsDetected,
    );
  }
}
