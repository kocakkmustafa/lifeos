import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/questionnaire.dart';
import '../../providers/health_providers_v2.dart';
import '../widgets/shared/glass_health_card.dart';

/// PSS-10 Questionnaire screen.
///
/// Implements the full 10-item Perceived Stress Scale with proper
/// reverse scoring for items 4, 5, 7, 8.
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
class PSS10Screen extends ConsumerStatefulWidget {
  const PSS10Screen({super.key});

  @override
  ConsumerState<PSS10Screen> createState() => _PSS10ScreenState();
}

class _PSS10ScreenState extends ConsumerState<PSS10Screen> {
  final List<int?> _responses = List.filled(10, null);
  bool _submitted = false;
  int? _total;

  bool get _allAnswered => _responses.every((r) => r != null);

  void _submit() {
    if (!_allAnswered) return;
    final total = PSS10Result.computeTotal(_responses.cast<int>());
    final result = PSS10Result(
      id: const Uuid().v4(),
      date: DateTime.now(),
      responses: _responses.cast<int>(),
      totalScore: total,
    );

    ref.read(latestPSS10Provider.notifier).state = result;
    setState(() {
      _submitted = true;
      _total = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      appBar: AppBar(
        title: const Text('PSS-10 Assessment',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _submitted ? _buildResult() : _buildQuestionnaire(),
    );
  }

  Widget _buildResult() {
    final interpretation = PSS10Result.interpret(_total!);
    final color = _total! <= 13
        ? Colors.greenAccent
        : _total! <= 26
            ? Colors.amberAccent
            : Colors.redAccent;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassHealthCard(
            child: Column(
              children: [
                const Icon(Icons.check_circle,
                    color: Colors.greenAccent, size: 48),
                const SizedBox(height: 12),
                Text('Your PSS-10 Score',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 14)),
                const SizedBox(height: 8),
                Text(
                  '$_total / 40',
                  style: TextStyle(
                      color: color,
                      fontSize: 48,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(interpretation,
                    style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'This score reflects your perceived stress over the past month. '
                    'It is not a clinical diagnosis. If you are experiencing significant stress, '
                    'consider speaking with a healthcare professional.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.purpleAccent.withValues(alpha: 0.2),
                      foregroundColor: Colors.purpleAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). '
            'A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3),
                fontSize: 9,
                fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionnaire() {
    return Column(
      children: [
        // Progress indicator
        LinearProgressIndicator(
          value: _responses.where((r) => r != null).length / 10,
          backgroundColor: Colors.white10,
          valueColor:
              const AlwaysStoppedAnimation<Color>(Colors.purpleAccent),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perceived Stress Scale (PSS-10)',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'For each question, select how often you have felt or thought a certain way during the last month.',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12),
                ),
                const SizedBox(height: 16),
                ...List.generate(10, (index) {
                  final isReverse =
                      PSS10Questions.reverseIndices.contains(index);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _responses[index] != null
                            ? Colors.purpleAccent.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}.',
                              style: TextStyle(
                                  color: Colors.purpleAccent
                                      .withValues(alpha: 0.7),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                PSS10Questions.items[index],
                                style: TextStyle(
                                    color:
                                        Colors.white.withValues(alpha: 0.8),
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        if (isReverse)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 20),
                            child: Text(
                              '(reverse scored)',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  fontSize: 9,
                                  fontStyle: FontStyle.italic),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          children:
                              List.generate(5, (optIdx) {
                            final selected = _responses[index] == optIdx;
                            return GestureDetector(
                              onTap: () => setState(
                                  () => _responses[index] = optIdx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.purpleAccent
                                          .withValues(alpha: 0.25)
                                      : Colors.white
                                          .withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.purpleAccent
                                            .withValues(alpha: 0.4)
                                        : Colors.white
                                            .withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Text(
                                  PSS10Questions.options[optIdx],
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.purpleAccent
                                        : Colors.white
                                            .withValues(alpha: 0.6),
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _allAnswered ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.purpleAccent.withValues(alpha: 0.3),
                      foregroundColor: Colors.purpleAccent,
                      disabledBackgroundColor: Colors.white10,
                      disabledForegroundColor: Colors.white24,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(_allAnswered
                        ? 'Submit'
                        : '${_responses.where((r) => r != null).length}/10 Answered'),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
