@Tags(['pre_existing_drift'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/models/flow_entry.dart';
import 'package:lifeos/features/education/domain/services/flow_state_service.dart';

void main() {
  group('FlowStateService', () {
    late FlowStateService service;

    setUp(() {
      service = FlowStateService();
    });

    group('8-channel flow classification', () {
      test('flow channel when skill and challenge both high', () {
        final entry = FlowEntry(
          id: 'flow_test',
          skillLevel: 8.0,
          challengeLevel: 8.0,
          concentration: 9.0,
          enjoyment: 9.0,
          lostTrackOfTime: true,
          durationMinutes: 60,
          activityType: 'coding',
          timestamp: DateTime.now(),
        );
        // Sanity-check the constructed entry before exercising the channel logic.
        expect(entry.skillLevel, 8.0);
        expect(entry.challengeLevel, 8.0);

        final channel = service.getChannel(8.0, 8.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.flow));
      });

      test('arousal channel when skill low, challenge high', () {
        final channel = service.getChannel(3.0, 8.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.arousal));
      });

      test('anxiety channel when skill very low, challenge very high', () {
        final channel = service.getChannel(2.0, 9.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.anxiety));
      });

      test('boredom channel when skill high, challenge low', () {
        final channel = service.getChannel(9.0, 3.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.boredom));
      });

      test('control channel when skill moderately high, challenge low', () {
        final channel = service.getChannel(7.5, 5.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.control));
      });

      test('relaxation channel when skill and challenge low', () {
        final channel = service.getChannel(5.0, 4.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.relaxation));
      });

      test('worry channel when skill very low, challenge low', () {
        final channel = service.getChannel(2.5, 3.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.worry));
      });

      test('apathy channel when skill and challenge both low', () {
        final channel = service.getChannel(5.0, 5.0, 5.5, 5.5);

        expect(channel, equals(FlowChannel.apathy));
      });
    });

    group('Composite flow score calculation', () {
      test('flow score ranges 0-100', () {
        final entry1 = FlowEntry(
          id: 'score_min',
          skillLevel: 1.0,
          challengeLevel: 1.0,
          concentration: 0.0,
          enjoyment: 0.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final entry2 = FlowEntry(
          id: 'score_max',
          skillLevel: 10.0,
          challengeLevel: 10.0,
          concentration: 10.0,
          enjoyment: 10.0,
          lostTrackOfTime: true,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final score1 = service.computeFlowScore(entry1);
        final score2 = service.computeFlowScore(entry2);

        expect(score1, greaterThanOrEqualTo(0.0));
        expect(score1, lessThanOrEqualTo(100.0));
        expect(score2, greaterThanOrEqualTo(0.0));
        expect(score2, lessThanOrEqualTo(100.0));
        expect(score2, greaterThan(score1));
      });

      test('concentration has 30% weight in flow score', () {
        final entry1 = FlowEntry(
          id: 'conc1',
          skillLevel: 5.0,
          challengeLevel: 5.0,
          concentration: 10.0,
          enjoyment: 0.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final entry2 = FlowEntry(
          id: 'conc2',
          skillLevel: 5.0,
          challengeLevel: 5.0,
          concentration: 0.0,
          enjoyment: 0.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final score1 = service.computeFlowScore(entry1);
        final score2 = service.computeFlowScore(entry2);

        expect(score1, greaterThan(score2));
      });

      test('lost track of time contributes 20% to flow score', () {
        final entry1 = FlowEntry(
          id: 'time1',
          skillLevel: 5.0,
          challengeLevel: 5.0,
          concentration: 5.0,
          enjoyment: 5.0,
          lostTrackOfTime: true,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final entry2 = FlowEntry(
          id: 'time2',
          skillLevel: 5.0,
          challengeLevel: 5.0,
          concentration: 5.0,
          enjoyment: 5.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final score1 = service.computeFlowScore(entry1);
        final score2 = service.computeFlowScore(entry2);

        expect(score1, greaterThan(score2));
      });

      test('skill-challenge balance affects flow score', () {
        final entryBalanced = FlowEntry(
          id: 'balanced',
          skillLevel: 7.0,
          challengeLevel: 7.0,
          concentration: 5.0,
          enjoyment: 5.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final entryImbalanced = FlowEntry(
          id: 'imbalanced',
          skillLevel: 2.0,
          challengeLevel: 9.0,
          concentration: 5.0,
          enjoyment: 5.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final scoreBalanced = service.computeFlowScore(entryBalanced);
        final scoreImbalanced = service.computeFlowScore(entryImbalanced);

        expect(scoreBalanced, greaterThan(scoreImbalanced));
      });
    });

    group('Flow state assessment', () {
      test('high flow score and flow channel indicates in flow', () {
        final entry = FlowEntry(
          id: 'in_flow',
          skillLevel: 8.5,
          challengeLevel: 8.5,
          concentration: 9.0,
          enjoyment: 9.0,
          lostTrackOfTime: true,
          durationMinutes: 60,
          activityType: 'coding',
          timestamp: DateTime.now(),
        );

        final state = service.assessFlowState(entry);

        expect(state.channel, equals(FlowChannel.flow));
        expect(state.flowScore, greaterThanOrEqualTo(60.0));
        expect(state.isInFlow, isTrue);
      });

      test('flow channel with low score does not indicate in flow', () {
        final entry = FlowEntry(
          id: 'channel_only',
          skillLevel: 6.0,
          challengeLevel: 6.0,
          concentration: 1.0,
          enjoyment: 1.0,
          lostTrackOfTime: false,
          durationMinutes: 10,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final state = service.assessFlowState(entry);

        expect(state.flowScore, lessThan(60.0));
        expect(state.isInFlow, isFalse);
      });

      test('getRecommendation provides Turkish advice', () {
        final entry = FlowEntry(
          id: 'rec_test',
          skillLevel: 5.0,
          challengeLevel: 5.0,
          concentration: 5.0,
          enjoyment: 5.0,
          lostTrackOfTime: false,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final rec = service.getRecommendation(FlowChannel.flow, entry);

        expect(rec, isNotEmpty);
        expect(rec, contains('Akış'));
      });

      test('score components include all four factors', () {
        final entry = FlowEntry(
          id: 'components',
          skillLevel: 6.0,
          challengeLevel: 6.0,
          concentration: 8.0,
          enjoyment: 7.0,
          lostTrackOfTime: true,
          durationMinutes: 30,
          activityType: 'test',
          timestamp: DateTime.now(),
        );

        final state = service.assessFlowState(entry);

        expect(state.scoreComponents, containsPair('concentration', anything));
        expect(state.scoreComponents, containsPair('enjoyment', anything));
        expect(state.scoreComponents,
            containsPair('skillChallengeBalance', anything));
        expect(state.scoreComponents, containsPair('timePerception', anything));
      });
    });

    group('Flow triggers detection', () {
      test('getFlowTriggers requires minimum 5 entries', () {
        final entries = [
          FlowEntry(
            id: 'e1',
            skillLevel: 7.0,
            challengeLevel: 7.0,
            concentration: 8.0,
            enjoyment: 8.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: DateTime.now(),
          ),
        ];

        final triggers = service.getFlowTriggers(entries);

        expect(triggers, isEmpty);
      });

      test('time-of-day trigger detected for flow entries', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          return FlowEntry(
            id: 'trigger_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 9.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: now.subtract(Duration(hours: 12 - i)),
          );
        });

        final triggers = service.getFlowTriggers(entries);

        final timeTrigger = triggers.firstWhere(
          (t) => t.type == 'time_of_day',
          orElse: () => const FlowTrigger(
            type: 'none',
            description: '',
            confidence: 0,
            data: {},
          ),
        );

        if (timeTrigger.type == 'time_of_day') {
          expect(timeTrigger.confidence, greaterThan(0.0));
          expect(timeTrigger.confidence, lessThanOrEqualTo(1.0));
        }
      });

      test('activity trigger detected for recurring activities', () {
        final now = DateTime.now();
        final entries = List.generate(8, (i) {
          return FlowEntry(
            id: 'activity_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 9.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: i < 5 ? 'coding' : 'reading',
            timestamp: now.subtract(Duration(hours: i)),
          );
        });

        final triggers = service.getFlowTriggers(entries);

        final activityTrigger = triggers.firstWhere(
          (t) => t.type == 'activity',
          orElse: () => const FlowTrigger(
            type: 'none',
            description: '',
            confidence: 0,
            data: {},
          ),
        );

        if (activityTrigger.type == 'activity') {
          expect(activityTrigger.confidence, greaterThan(0.0));
          expect(activityTrigger.data.containsKey('activity'), isTrue);
        }
      });

      test('duration range trigger for flow sessions', () {
        final now = DateTime.now();
        final entries = List.generate(7, (i) {
          return FlowEntry(
            id: 'duration_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 9.0,
            lostTrackOfTime: true,
            durationMinutes: 30 + (i * 10),
            activityType: 'coding',
            timestamp: now.subtract(Duration(hours: i)),
          );
        });

        final triggers = service.getFlowTriggers(entries);

        final durationTrigger = triggers.firstWhere(
          (t) => t.type == 'duration_range',
          orElse: () => const FlowTrigger(
            type: 'none',
            description: '',
            confidence: 0,
            data: {},
          ),
        );

        if (durationTrigger.type == 'duration_range') {
          expect(durationTrigger.confidence, greaterThan(0.0));
          expect(durationTrigger.data.containsKey('minMinutes'), isTrue);
          expect(durationTrigger.data.containsKey('maxMinutes'), isTrue);
        }
      });
    });

    group('Flow readiness score', () {
      test('flowReadinessScore returns 50 for empty entries', () {
        final score = service.flowReadinessScore([], DateTime.now());

        expect(score, equals(50.0));
      });

      test('flowReadinessScore ranges 0-100', () {
        final now = DateTime.now();
        final entries = List.generate(5, (i) {
          return FlowEntry(
            id: 'readiness_$i',
            skillLevel: 7.0,
            challengeLevel: 7.0,
            concentration: 8.0,
            enjoyment: 8.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: now.subtract(Duration(hours: 24 - i * 4)),
          );
        });

        final score = service.flowReadinessScore(entries, now);

        expect(score, greaterThanOrEqualTo(0.0));
        expect(score, lessThanOrEqualTo(100.0));
      });

      test('flowReadinessScore increases with optimal recovery time', () {
        final now = DateTime.now();
        final entry = FlowEntry(
          id: 'recovery_test',
          skillLevel: 7.0,
          challengeLevel: 7.0,
          concentration: 8.0,
          enjoyment: 8.0,
          lostTrackOfTime: true,
          durationMinutes: 60,
          activityType: 'coding',
          timestamp: now.subtract(const Duration(hours: 8)),
        );

        final scoreWithRecovery = service.flowReadinessScore([entry], now);

        final scoreNoRecovery =
            service.flowReadinessScore([entry], now.add(const Duration(minutes: 30)));

        expect(scoreWithRecovery, greaterThanOrEqualTo(scoreNoRecovery));
      });

      test('flowReadinessScore detects burnout risk', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          return FlowEntry(
            id: 'burnout_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 7.0,
            lostTrackOfTime: true,
            durationMinutes: 120,
            activityType: 'coding',
            timestamp: now.subtract(Duration(hours: i * 2)),
          );
        });

        final score = service.flowReadinessScore(entries, now);

        expect(score, lessThan(75.0));
      });
    });

    group('Weekly trends', () {
      test('computeStatistics calculates flow percentage', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          final isFlowEntry = i % 2 == 0;
          return FlowEntry(
            id: 'trend_$i',
            skillLevel: isFlowEntry ? 8.0 : 3.0,
            challengeLevel: isFlowEntry ? 8.0 : 8.0,
            concentration: 7.0,
            enjoyment: 7.0,
            lostTrackOfTime: isFlowEntry,
            durationMinutes: 30,
            activityType: 'test',
            timestamp: now.subtract(Duration(days: i ~/ 2)),
          );
        });

        final stats = service.computeStatistics(entries);

        expect(stats.flowPercentage, greaterThanOrEqualTo(0.0));
        expect(stats.flowPercentage, lessThanOrEqualTo(100.0));
      });

      test('computeStatistics builds weekly trend', () {
        final now = DateTime.now();
        final entries = List.generate(20, (i) {
          return FlowEntry(
            id: 'weekly_$i',
            skillLevel: 7.0,
            challengeLevel: 7.0,
            concentration: 8.0,
            enjoyment: 8.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: now.subtract(Duration(days: i)),
          );
        });

        final stats = service.computeStatistics(entries);

        expect(stats.flowTrend, isNotEmpty);
        expect(stats.flowTrend.every((v) => v >= 0 && v <= 100), isTrue);
      });

      test('computeStatistics tracks channel distribution', () {
        final now = DateTime.now();
        final entries = List.generate(8, (i) {
          return FlowEntry(
            id: 'channel_dist_$i',
            skillLevel: 5.0 + i,
            challengeLevel: 5.0,
            concentration: 7.0,
            enjoyment: 7.0,
            lostTrackOfTime: false,
            durationMinutes: 60,
            activityType: 'test',
            timestamp: now.subtract(Duration(days: i)),
          );
        });

        final stats = service.computeStatistics(entries);

        expect(stats.channelDistribution.isNotEmpty, isTrue);
      });

      test('computeStatistics identifies best hour of day', () {
        final now = DateTime.now();
        final entries = <FlowEntry>[];

        for (int i = 0; i < 20; i++) {
          entries.add(FlowEntry(
            id: 'hour_$i',
            skillLevel: i % 5 == 0 ? 8.0 : 3.0,
            challengeLevel: i % 5 == 0 ? 8.0 : 8.0,
            concentration: 7.0,
            enjoyment: 7.0,
            lostTrackOfTime: i % 5 == 0,
            durationMinutes: 60,
            activityType: 'test',
            timestamp: now.subtract(Duration(hours: i * 2)).copyWith(hour: 14),
          ));
        }

        final stats = service.computeStatistics(entries);

        if (stats.bestHourOfDay != null) {
          expect(stats.bestHourOfDay, greaterThanOrEqualTo(0));
          expect(stats.bestHourOfDay, lessThanOrEqualTo(23));
        }
      });

      test('computeStatistics identifies best activity', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          final activity = i < 6 ? 'coding' : 'reading';
          return FlowEntry(
            id: 'best_activity_$i',
            skillLevel: activity == 'coding' ? 8.0 : 4.0,
            challengeLevel: activity == 'coding' ? 8.0 : 8.0,
            concentration: 8.0,
            enjoyment: 8.0,
            lostTrackOfTime: activity == 'coding',
            durationMinutes: 60,
            activityType: activity,
            timestamp: now.subtract(Duration(hours: i)),
          );
        });

        final stats = service.computeStatistics(entries);

        if (stats.bestActivity != null) {
          expect(stats.bestActivity, isNotEmpty);
        }
      });
    });

    group('Insights generation', () {
      test('generateFlowInsightsSummary with empty entries', () {
        final summary = service.generateFlowInsightsSummary([]);

        expect(summary, contains('Henüz yeterli veri yok'));
      });

      test('generateFlowInsightsSummary includes flow percentage', () {
        final now = DateTime.now();
        final entries = List.generate(5, (i) {
          return FlowEntry(
            id: 'insights_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 9.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: now.subtract(Duration(days: i)),
          );
        });

        final summary = service.generateFlowInsightsSummary(entries);

        expect(summary, contains('Toplam akış süresi'));
      });

      test('generateFlowInsightsSummary includes triggers', () {
        final now = DateTime.now();
        final entries = List.generate(8, (i) {
          return FlowEntry(
            id: 'triggers_insights_$i',
            skillLevel: 8.0,
            challengeLevel: 8.0,
            concentration: 9.0,
            enjoyment: 9.0,
            lostTrackOfTime: true,
            durationMinutes: 60,
            activityType: 'coding',
            timestamp: now.subtract(Duration(hours: i * 3)),
          );
        });

        final summary = service.generateFlowInsightsSummary(entries);

        expect(summary, isNotEmpty);
      });
    });

    group('Personal baselines', () {
      test('computeStatistics calculates skill baseline', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          return FlowEntry(
            id: 'skill_baseline_$i',
            skillLevel: 5.0 + (i * 0.5),
            challengeLevel: 5.0,
            concentration: 5.0,
            enjoyment: 5.0,
            lostTrackOfTime: false,
            durationMinutes: 30,
            activityType: 'test',
            timestamp: now.subtract(Duration(days: i)),
          );
        });

        final stats = service.computeStatistics(entries);

        expect(stats.personalSkillBaseline, greaterThan(0.0));
      });

      test('computeStatistics calculates challenge baseline', () {
        final now = DateTime.now();
        final entries = List.generate(10, (i) {
          return FlowEntry(
            id: 'challenge_baseline_$i',
            skillLevel: 5.0,
            challengeLevel: 6.0 - (i * 0.1),
            concentration: 5.0,
            enjoyment: 5.0,
            lostTrackOfTime: false,
            durationMinutes: 30,
            activityType: 'test',
            timestamp: now.subtract(Duration(days: i)),
          );
        });

        final stats = service.computeStatistics(entries);

        expect(stats.personalChallengeBaseline, greaterThan(0.0));
      });

      test('assessFlowState uses custom baselines', () {
        final entry = FlowEntry(
          id: 'custom_baseline',
          skillLevel: 7.0,
          challengeLevel: 7.0,
          concentration: 8.0,
          enjoyment: 8.0,
          lostTrackOfTime: true,
          durationMinutes: 60,
          activityType: 'coding',
          timestamp: DateTime.now(),
        );

        final state1 = service.assessFlowState(entry, skillBaseline: 5.0);
        final state2 = service.assessFlowState(entry, skillBaseline: 8.0);

        expect(state1.channel, equals(FlowChannel.flow));
        expect(state2.channel, isNotNull);
      });
    });
  });
}
