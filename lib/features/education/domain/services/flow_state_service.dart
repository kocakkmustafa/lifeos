import 'dart:math';
import 'package:lifeos/features/education/domain/models/flow_entry.dart';

/// Flow State Measurement Service
///
/// Based on: Csikszentmihalyi, M. (1990). Flow: The Psychology of Optimal Experience
/// Extended with: Nakamura & Csikszentmihalyi (2002) 8-channel model
/// and Delle Fave et al. (2011) ESM (Experience Sampling Method)
///
/// Flow occurs when skill and challenge are both above personal average,
/// clear goals exist, immediate feedback is present, and deep concentration
/// is possible.
class FlowStateService {
  static const double _defaultBaseline = 5.5;
  static const int _minEntriesForBaseline = 5;
  static const int _baselineDays = 30;

  // ─── Core Assessment ───────────────────────────────────────────────

  /// Assess flow state from a single entry using personal baselines.
  FlowState assessFlowState(
    FlowEntry entry, {
    double? skillBaseline,
    double? challengeBaseline,
  }) {
    final sb = skillBaseline ?? _defaultBaseline;
    final cb = challengeBaseline ?? _defaultBaseline;

    final channel = getChannel(
      entry.skillLevel,
      entry.challengeLevel,
      sb,
      cb,
    );

    final score = computeFlowScore(entry);
    final isInFlow = channel == FlowChannel.flow && score >= 60;
    final recommendation = getRecommendation(channel, entry);

    return FlowState(
      channel: channel,
      flowScore: score,
      isInFlow: isInFlow,
      recommendation: recommendation,
      scoreComponents: {
        'concentration': entry.concentration * 10, // 0-100
        'enjoyment': entry.enjoyment * 10,
        'skillChallengeBalance': _skillChallengeBalance(entry) * 100,
        'timePerception': entry.lostTrackOfTime ? 100.0 : 0.0,
      },
    );
  }

  /// Compute composite flow score (0-100).
  ///
  /// Weighted: concentration(30%) + enjoyment(25%) +
  ///           skill-challenge balance(25%) + lost-track-of-time(20%)
  double computeFlowScore(FlowEntry entry) {
    final concentrationScore = (entry.concentration / 10.0).clamp(0.0, 1.0);
    final enjoymentScore = (entry.enjoyment / 10.0).clamp(0.0, 1.0);
    final balanceScore = _skillChallengeBalance(entry);
    final timeScore = entry.lostTrackOfTime ? 1.0 : 0.0;

    final raw = (concentrationScore * 0.30 +
            enjoymentScore * 0.25 +
            balanceScore * 0.25 +
            timeScore * 0.20) *
        100.0;

    return raw.clamp(0.0, 100.0);
  }

  /// Skill-challenge balance factor (0-1). Peaks when both are high and equal.
  double _skillChallengeBalance(FlowEntry entry) {
    final diff = (entry.skillLevel - entry.challengeLevel).abs();
    final avgLevel = (entry.skillLevel + entry.challengeLevel) / 2.0;
    // Penalise large gaps; reward high average level
    final closeness = 1.0 - (diff / 10.0);
    final height = avgLevel / 10.0;
    return ((closeness * 0.6 + height * 0.4)).clamp(0.0, 1.0);
  }

  // ─── 8-Channel Model ──────────────────────────────────────────────

  /// Map skill & challenge levels to one of 8 channels relative to personal
  /// baselines (Nakamura & Csikszentmihalyi, 2002).
  FlowChannel getChannel(
    double skillLevel,
    double challengeLevel,
    double skillBaseline,
    double challengeBaseline,
  ) {
    final highSkill = skillLevel >= skillBaseline;
    final highChallenge = challengeLevel >= challengeBaseline;
    // Anxiety is the extreme high-challenge / very-low-skill corner of the
    // octant; arousal is the milder high-challenge state nearer flow (skill
    // low but not collapsed). Requiring both axes to be extreme keeps the two
    // distinct (per Massimini & Carli's 1987 8-channel model).
    final veryHighChallenge = challengeLevel >= challengeBaseline + 3.0;
    final veryLowSkill = skillLevel < skillBaseline - 2.0;

    if (highSkill && highChallenge) return FlowChannel.flow;
    if (!highSkill && highChallenge) {
      if (veryLowSkill && veryHighChallenge) return FlowChannel.anxiety;
      return FlowChannel.arousal;
    }
    if (highSkill && !highChallenge) {
      // distinguish boredom vs control vs relaxation by skill margin
      final margin = skillLevel - challengeLevel;
      if (margin > 3) return FlowChannel.boredom;
      return FlowChannel.control;
    }
    // Low-skill / low-challenge region (both at or below baseline):
    //  • worry      — skill collapses well below baseline (anxious, unskilled)
    //  • relaxation — some skill margin over the (low) challenge
    //  • apathy     — challenge and skill both low and roughly balanced
    // Per the canonical model, "both challenge and skill low ⇒ apathy", with
    // relaxation reserved for the low-challenge-relative-to-skill case.
    if (veryLowSkill) return FlowChannel.worry;
    if (skillLevel > challengeLevel) return FlowChannel.relaxation;
    return FlowChannel.apathy;
  }

  // ─── Recommendations (Turkish) ─────────────────────────────────────

  /// Context-specific Turkish advice based on current channel.
  String getRecommendation(FlowChannel channel, FlowEntry entry) {
    switch (channel) {
      case FlowChannel.flow:
        return 'Harika! Akış halindesin. Bu odaklanmayı ve enerjiyi koru. '
            'Dikkat dağıtıcıları uzak tut.';
      case FlowChannel.arousal:
        return 'Akışa çok yakınsın! Becerilerini biraz geliştir veya '
            'konuyu parçalara böl. Biraz daha pratik seni akışa taşır.';
      case FlowChannel.anxiety:
        return 'Zorluk seviyesi becerilerinin üzerinde. Görevi daha küçük '
            'parçalara böl veya temel bilgileri gözden geçir.';
      case FlowChannel.worry:
        return 'Hem beceri hem de zorluk dengesini kurman gerekiyor. '
            'Temel kavramlarla başla ve adım adım ilerle.';
      case FlowChannel.apathy:
        return 'Ne zorlayıcı ne de ilgi çekici bir durum. Kendine net '
            'hedefler belirle veya tamamen farklı bir aktiviteye geç.';
      case FlowChannel.boredom:
        return 'Bu aktivite artık seni zorlamıyor. Daha karmaşık hedefler '
            'belirle, yeni teknikler dene veya başkalarına öğret.';
      case FlowChannel.relaxation:
        return 'Rahat bir moddasın. Toparlanma için iyi ama üretkenlik '
            'istiyorsan zorluğu biraz artır.';
      case FlowChannel.control:
        return 'Konforlu bir ustalık alanındasın. Akışa geçmek için '
            'zorluğu bir kademe yükselt.';
    }
  }

  // ─── Statistics ────────────────────────────────────────────────────

  /// Compute aggregated flow statistics over a list of entries.
  FlowStatistics computeStatistics(
    List<FlowEntry> entries, {
    int days = 30,
  }) {
    if (entries.isEmpty) {
      return const FlowStatistics(
        totalFlowMinutes: 0,
        flowPercentage: 0,
        averageFlowScore: 0,
        channelDistribution: {},
        flowTrend: [],
        personalSkillBaseline: _defaultBaseline,
        personalChallengeBaseline: _defaultBaseline,
        totalEntries: 0,
      );
    }

    final cutoff = DateTime.now().subtract(Duration(days: days));
    final recent = entries
        .where((e) => e.timestamp.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (recent.isEmpty) {
      return FlowStatistics(
        totalFlowMinutes: 0,
        flowPercentage: 0,
        averageFlowScore: 0,
        channelDistribution: {},
        flowTrend: [],
        personalSkillBaseline: _computeBaseline(entries, (e) => e.skillLevel),
        personalChallengeBaseline:
            _computeBaseline(entries, (e) => e.challengeLevel),
        totalEntries: 0,
      );
    }

    final skillBL = _computeBaseline(recent, (e) => e.skillLevel);
    final challengeBL = _computeBaseline(recent, (e) => e.challengeLevel);

    int totalFlowMins = 0;
    int totalMins = 0;
    double scoreSum = 0;
    final channelDist = <FlowChannel, int>{};
    final hourBuckets = <int, List<double>>{};
    final activityBuckets = <String, List<double>>{};

    for (final e in recent) {
      final channel = getChannel(e.skillLevel, e.challengeLevel, skillBL, challengeBL);
      final score = computeFlowScore(e);

      totalMins += e.durationMinutes;
      scoreSum += score;

      channelDist[channel] =
          (channelDist[channel] ?? 0) + e.durationMinutes;

      if (channel == FlowChannel.flow) {
        totalFlowMins += e.durationMinutes;
      }

      hourBuckets.putIfAbsent(e.timestamp.hour, () => []).add(score);
      activityBuckets.putIfAbsent(e.activityType, () => []).add(score);
    }

    // Best hour of day
    int? bestHour;
    double bestHourAvg = 0;
    for (final entry in hourBuckets.entries) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      if (avg > bestHourAvg) {
        bestHourAvg = avg;
        bestHour = entry.key;
      }
    }

    // Best activity
    String? bestActivity;
    double bestActivityAvg = 0;
    for (final entry in activityBuckets.entries) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      if (avg > bestActivityAvg) {
        bestActivityAvg = avg;
        bestActivity = entry.key;
      }
    }

    // Weekly trend (7-day buckets)
    final flowTrend = _computeWeeklyTrend(recent);

    return FlowStatistics(
      totalFlowMinutes: totalFlowMins,
      flowPercentage: totalMins > 0 ? (totalFlowMins / totalMins) * 100 : 0,
      averageFlowScore: scoreSum / recent.length,
      channelDistribution: channelDist,
      bestHourOfDay: bestHour,
      bestActivity: bestActivity,
      flowTrend: flowTrend,
      personalSkillBaseline: skillBL,
      personalChallengeBaseline: challengeBL,
      totalEntries: recent.length,
    );
  }

  // ─── Flow Triggers ─────────────────────────────────────────────────

  /// Analyze entries to find conditions that correlate with flow.
  List<FlowTrigger> getFlowTriggers(List<FlowEntry> entries) {
    if (entries.length < 5) return [];

    final triggers = <FlowTrigger>[];
    final skillBL = _computeBaseline(entries, (e) => e.skillLevel);
    final challengeBL = _computeBaseline(entries, (e) => e.challengeLevel);

    // Separate flow vs non-flow entries
    final flowEntries = <FlowEntry>[];
    final nonFlowEntries = <FlowEntry>[];
    for (final e in entries) {
      final ch = getChannel(e.skillLevel, e.challengeLevel, skillBL, challengeBL);
      if (ch == FlowChannel.flow) {
        flowEntries.add(e);
      } else {
        nonFlowEntries.add(e);
      }
    }

    if (flowEntries.isEmpty) return triggers;

    // Time-of-day trigger
    final hourCounts = <int, int>{};
    for (final e in flowEntries) {
      hourCounts[e.timestamp.hour] = (hourCounts[e.timestamp.hour] ?? 0) + 1;
    }
    if (hourCounts.isNotEmpty) {
      final bestHour =
          hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      final confidence = bestHour.value / flowEntries.length;
      if (confidence > 0.25) {
        triggers.add(FlowTrigger(
          type: 'time_of_day',
          description:
              'Akış halin en çok saat ${bestHour.key}:00 civarında gerçekleşiyor',
          confidence: confidence.clamp(0.0, 1.0),
          data: {'hour': bestHour.key, 'count': bestHour.value},
        ));
      }
    }

    // Activity trigger
    final activityCounts = <String, int>{};
    for (final e in flowEntries) {
      activityCounts[e.activityType] =
          (activityCounts[e.activityType] ?? 0) + 1;
    }
    if (activityCounts.isNotEmpty) {
      final bestAct =
          activityCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      final confidence = bestAct.value / flowEntries.length;
      if (confidence > 0.2) {
        triggers.add(FlowTrigger(
          type: 'activity',
          description: '"${bestAct.key}" aktivitesi akışa en çok yol açan tür',
          confidence: confidence.clamp(0.0, 1.0),
          data: {'activity': bestAct.key, 'count': bestAct.value},
        ));
      }
    }

    // Duration range trigger
    final flowDurations = flowEntries.map((e) => e.durationMinutes).toList()
      ..sort();
    if (flowDurations.length >= 3) {
      final p25 = flowDurations[(flowDurations.length * 0.25).floor()];
      final p75 = flowDurations[(flowDurations.length * 0.75).floor()];
      triggers.add(FlowTrigger(
        type: 'duration_range',
        description: 'Akış genellikle $p25-$p75 dakika arası seanslarda oluşuyor',
        confidence: 0.7,
        data: {'minMinutes': p25, 'maxMinutes': p75},
      ));
    }

    return triggers;
  }

  // ─── Flow Readiness ────────────────────────────────────────────────

  /// Predict likelihood of achieving flow right now (0-100).
  ///
  /// Considers: time-of-day match, recovery since last session,
  /// recent flow frequency (burnout risk).
  double flowReadinessScore(List<FlowEntry> recentEntries, DateTime now) {
    if (recentEntries.isEmpty) return 50.0; // neutral baseline

    final skillBL = _computeBaseline(recentEntries, (e) => e.skillLevel);
    final challengeBL =
        _computeBaseline(recentEntries, (e) => e.challengeLevel);

    // 1. Time-of-day match (0-30 pts)
    double timeScore = 15.0; // default neutral
    final hourScores = <int, List<double>>{};
    for (final e in recentEntries) {
      final ch =
          getChannel(e.skillLevel, e.challengeLevel, skillBL, challengeBL);
      final s = ch == FlowChannel.flow ? 1.0 : 0.0;
      hourScores.putIfAbsent(e.timestamp.hour, () => []).add(s);
    }
    if (hourScores.containsKey(now.hour)) {
      final vals = hourScores[now.hour]!;
      final avg = vals.reduce((a, b) => a + b) / vals.length;
      timeScore = avg * 30.0;
    }

    // 2. Recovery since last session (0-35 pts)
    double recoveryScore = 25.0;
    final sorted = recentEntries.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final lastSession = sorted.first;
    final hoursSinceLast = now.difference(lastSession.timestamp).inHours;
    if (hoursSinceLast < 1) {
      recoveryScore = 10.0; // too soon
    } else if (hoursSinceLast < 4) {
      recoveryScore = 20.0;
    } else if (hoursSinceLast < 12) {
      recoveryScore = 35.0; // optimal
    } else if (hoursSinceLast < 48) {
      recoveryScore = 30.0;
    } else {
      recoveryScore = 20.0; // long gap, momentum lost
    }

    // 3. Recent flow frequency — burnout check (0-35 pts)
    double frequencyScore = 20.0;
    final weekAgo = now.subtract(const Duration(days: 7));
    final thisWeek =
        recentEntries.where((e) => e.timestamp.isAfter(weekAgo)).toList();
    final flowCount = thisWeek
        .where((e) =>
            getChannel(
                e.skillLevel, e.challengeLevel, skillBL, challengeBL) ==
            FlowChannel.flow)
        .length;
    if (flowCount == 0) {
      frequencyScore = 15.0;
    } else if (flowCount <= 3) {
      frequencyScore = 35.0; // healthy frequency
    } else if (flowCount <= 6) {
      frequencyScore = 25.0;
    } else {
      frequencyScore = 10.0; // burnout risk
    }

    return (timeScore + recoveryScore + frequencyScore).clamp(0.0, 100.0);
  }

  // ─── Insights Summary ──────────────────────────────────────────────

  /// Generate human-readable Turkish insights.
  String generateFlowInsightsSummary(List<FlowEntry> entries) {
    final stats = computeStatistics(entries);
    final triggers = getFlowTriggers(entries);

    final buffer = StringBuffer();
    buffer.writeln('📊 Akış Durumu Özeti');
    buffer.writeln('─────────────────');

    if (stats.totalEntries == 0) {
      buffer.writeln('Henüz yeterli veri yok. Odaklanma seanslarını '
          'değerlendirmeye başla!');
      return buffer.toString();
    }

    buffer.writeln(
        'Toplam akış süresi: ${stats.totalFlowMinutes} dk (${stats.flowPercentage.toStringAsFixed(1)}%)');
    buffer.writeln(
        'Ortalama akış skoru: ${stats.averageFlowScore.toStringAsFixed(1)}/100');

    if (stats.bestHourOfDay != null) {
      buffer.writeln('En verimli saat: ${stats.bestHourOfDay}:00');
    }
    if (stats.bestActivity != null) {
      buffer.writeln('En iyi aktivite: ${stats.bestActivity}');
    }

    if (triggers.isNotEmpty) {
      buffer.writeln('\n🎯 Akış Tetikleyicileri:');
      for (final t in triggers) {
        buffer.writeln('  • ${t.description}');
      }
    }

    // Channel distribution
    if (stats.channelDistribution.isNotEmpty) {
      buffer.writeln('\n📈 Kanal Dağılımı:');
      final sorted = stats.channelDistribution.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (final entry in sorted.take(4)) {
        buffer.writeln('  • ${entry.key.label}: ${entry.value} dk');
      }
    }

    return buffer.toString();
  }

  // ─── Private Helpers ───────────────────────────────────────────────

  double _computeBaseline(
    List<FlowEntry> entries,
    double Function(FlowEntry) selector,
  ) {
    if (entries.length < _minEntriesForBaseline) return _defaultBaseline;

    final cutoff =
        DateTime.now().subtract(const Duration(days: _baselineDays));
    final recent = entries.where((e) => e.timestamp.isAfter(cutoff)).toList();

    if (recent.length < _minEntriesForBaseline) {
      // Fall back to all entries
      final sum = entries.map(selector).reduce((a, b) => a + b);
      return sum / entries.length;
    }

    final sum = recent.map(selector).reduce((a, b) => a + b);
    return sum / recent.length;
  }

  List<double> _computeWeeklyTrend(List<FlowEntry> entries) {
    if (entries.isEmpty) return [];

    final now = DateTime.now();
    final weeks = <int, List<double>>{};

    for (final e in entries) {
      final weeksAgo = now.difference(e.timestamp).inDays ~/ 7;
      final score = computeFlowScore(e);
      weeks.putIfAbsent(weeksAgo, () => []).add(score);
    }

    final maxWeek =
        weeks.keys.reduce((a, b) => a > b ? a : b);
    final trend = <double>[];
    for (int w = maxWeek; w >= 0; w--) {
      final scores = weeks[w];
      if (scores != null && scores.isNotEmpty) {
        trend.add(scores.reduce((a, b) => a + b) / scores.length);
      } else {
        trend.add(0);
      }
    }
    return trend;
  }
}
