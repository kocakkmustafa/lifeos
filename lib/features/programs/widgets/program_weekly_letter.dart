import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// "This week's letter" card — Fabulous Letters-inspired weekly note
/// from the coach. Shown on the program detail screen whenever the
/// user lands on a 7-day milestone (day 7, 14, 21, 28, ...).
///
/// Body text comes from Gemini when [AiConfig.apiKey] is set; falls
/// back to a behaviourally-grounded template based on the user's
/// consistency for the past week. Either way, the surface is the same
/// — caller doesn't know which path provided the text.
class ProgramWeeklyLetter extends StatefulWidget {
  final Program program;
  final ProgramEnrollment enrollment;
  final int currentDay;

  const ProgramWeeklyLetter({
    super.key,
    required this.program,
    required this.enrollment,
    required this.currentDay,
  });

  /// True when the current day is a 7-day milestone within the program
  /// (day 7, 14, 21, ...). The first day (0) and post-end days don't
  /// trigger a letter.
  static bool shouldShow({
    required int currentDay,
    required int durationDays,
  }) {
    if (currentDay < 7) return false;
    if (currentDay > durationDays) return false;
    return currentDay % 7 == 0;
  }

  @override
  State<ProgramWeeklyLetter> createState() => _ProgramWeeklyLetterState();
}

class _ProgramWeeklyLetterState extends State<ProgramWeeklyLetter> {
  late Future<String> _bodyFuture;

  @override
  void initState() {
    super.initState();
    _bodyFuture = _generateBody();
  }

  Future<String> _generateBody() async {
    final weekNumber = widget.currentDay ~/ 7;
    final daysThisWeek = widget.enrollment.completedDays
        .where((d) => d > (weekNumber - 1) * 7 && d <= weekNumber * 7)
        .length;

    // Try Gemini first when configured; gracefully fall back on any
    // failure (network, quota, malformed response).
    if (AiConfig.apiKey.isNotEmpty) {
      try {
        final remote = await _fetchFromGemini(
                weekNumber: weekNumber, daysThisWeek: daysThisWeek)
            .timeout(const Duration(seconds: 10));
        if (remote != null && remote.isNotEmpty) return remote;
      } catch (_) {/* fall through to template */}
    }
    return _templateLetter(weekNumber: weekNumber, daysThisWeek: daysThisWeek);
  }

  /// Behaviourally-grounded template body — varies tone based on this
  /// week's consistency. Mirrors the supportive (not shaming) framing
  /// from the Kind Streak default.
  String _templateLetter({
    required int weekNumber,
    required int daysThisWeek,
  }) {
    final program = widget.program.name;
    if (daysThisWeek >= 6) {
      return 'Hafta $weekNumber bitti ve neredeyse her gün işaretledin '
          '($daysThisWeek/7). "$program" programının ritmi içine giriyorsun — '
          'bu hafta yapmadığın şey ne kadar zor olduğunu unutma. Geçen hafta '
          'belki uzaktı; şimdi alışkanlık oluyor. Bu hız muhteşem.';
    }
    if (daysThisWeek >= 4) {
      return 'Hafta $weekNumber\'da $daysThisWeek/7 gün adımı attın. '
          'Beden ve zihin adapte oluyor — yarısının üstündesin ve bu '
          'sürdürülebilir bir oran. Aksamayan günlerdeki ortak nokta neydi? '
          'Önümüzdeki hafta o ortamı korumaya çalış.';
    }
    if (daysThisWeek >= 2) {
      return 'Hafta $weekNumber için $daysThisWeek/7. Az değil — sıfırdan iyi. '
          'Eksik günler için kendine yüklenme; sebep tembellik değil, '
          'tetikleyici eksik veya zorluk fazlaydı. Bir adımı küçült: '
          'mesela 10 dk yerine 3 dk dene. Bir sonraki hafta başla.';
    }
    return 'Hafta $weekNumber kapandı. Henüz tutmadı, ve sorun değil. '
        'Çoğu insan başlangıçta düşer, kalkar, tekrar dener. Program seni '
        'beklemiyor — istediğin zaman 1. günden başlayabilirsin. Bu hafta '
        'eksik kalan sebep neydi? Onu çöz, programa dön.';
  }

  Future<String?> _fetchFromGemini({
    required int weekNumber,
    required int daysThisWeek,
  }) async {
    final apiKey = AiConfig.apiKey;
    if (apiKey.isEmpty) return null;

    final prompt =
        'You are a warm, supportive (not shaming) habit coach writing a weekly '
        'progress note in Turkish.\n\n'
        'Program: "${widget.program.name}" (${widget.program.durationDays} '
        'days)\nWeek number: $weekNumber\nDays completed this week: '
        '$daysThisWeek out of 7\n\n'
        'Write a 3-4 sentence Turkish letter to the user. Acknowledge what '
        'they did this week, give one piece of behavioural-science backed '
        'encouragement, and suggest one concrete thing for next week. No '
        'markdown, no headings, just the prose. Tone: kind, specific, '
        'not generic.';

    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/${AiConfig.modelName}:generateContent?key=$apiKey');
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 400,
      }
    });

    final resp = await http.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode != 200) return null;
    final data = jsonDecode(resp.body);
    final text =
        data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    return text?.trim();
  }

  @override
  Widget build(BuildContext context) {
    final weekNumber = widget.currentDay ~/ 7;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: LifeTokens.accent.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.mail_outline,
                color: LifeTokens.accent.withValues(alpha: 0.9), size: 18),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context)!.miscProgramWeeklyLetterBadge(weekNumber),
                style: LifeType.caption(context).copyWith(
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          FutureBuilder<String>(
            future: _bodyFuture,
            builder: (ctx, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation(LifeTokens.accent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(AppLocalizations.of(ctx)!.miscProgramLetterPreparing,
                        style: LifeType.caption(ctx)),
                  ]),
                );
              }
              return Text(snap.data ?? '',
                  style: LifeType.body(ctx).copyWith(height: 1.5));
            },
          ),
        ],
      ),
    );
  }
}
