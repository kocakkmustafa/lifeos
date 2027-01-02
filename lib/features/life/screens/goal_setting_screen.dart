import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/core/sync/record_arrivals.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/domain/models/life/goal_progress.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/features/life/screens/goal_plan_screen.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/goals/new` — Gümüş Erik hedef ekranı. Hedef kurma formu kalktı:
/// hedefler sohbette kurulur. Ekran kısa bilgi, kayıtlı hedeflerin okunmuş
/// listesi ve "Sohbette ekle" satırı gösterir.
class GoalSettingScreen extends ConsumerStatefulWidget {
  const GoalSettingScreen({super.key});

  @override
  ConsumerState<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends ConsumerState<GoalSettingScreen> {
  /// Null until a read ended well: nothing is claimed before.
  List<LongTermGoal>? _saved;
  List<LongTermGoal> get _goals => _saved ?? const [];

  /// L2-084: the newest kept progress step of each goal.
  List<GoalProgress> _steps = const [];
  Map<String, GoalProgress> _newest = const {};
  int _reads = 0;

  @override
  void initState() {
    super.initState();
    _loadGoals();
    // A save or an undo in the chat pushed over this screen.
    storyWrites.addListener(_loadGoals);
    recordArrivals.addListener(_loadGoals);
  }

  @override
  void dispose() {
    storyWrites.removeListener(_loadGoals);
    recordArrivals.removeListener(_loadGoals);
    super.dispose();
  }

  /// Kayıtlı hedefleri GERÇEK depodan okur; okuma başarısızsa liste boş
  /// kalır, sahte hedef gösterilmez.
  Future<void> _loadGoals() async {
    final read = ++_reads;
    try {
      final repo = ref.read(lifeReadRepositoryProvider);
      final goals = await repo.getLongTermGoals();
      if (!mounted || read != _reads) return;
      setState(() => _saved = goals);
      // A failed read of the steps leaves the goals on the screen.
      final steps = await repo.getGoalProgress();
      if (!mounted || read != _reads) return;
      setState(() => _steps = steps);
    } catch (_) {
      // okuma başarısız: boş liste
    }
  }

  /// The goal's own target and the day of its newest progress.
  String? _subtitle(BuildContext context, LongTermGoal goal) {
    final parts = [
      if (goal.measurableTarget case final t? when t.trim().isNotEmpty) t,
      if (_newest[goal.id] case final p?) goalDay(context, p),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    // A step that waits for a choice, without a common value, is not the
    // newest state of anything yet.
    final leftOut = (ref.watch(openChoicesProvider).value ?? OpenChoices.none)
        .leftOut('goal_progress');
    _newest = {
      for (final p in _steps.reversed)
        if (!leftOut.contains(p.id)) p.goalId: p,
    };
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.goalIntroTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeCard(child: Text(s.goalIntroBody, style: LifeType.body(context))),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
          const SizedBox(height: LifeTokens.space5),
          Text(s.goalsSaved, style: LifeType.label(context)),
          const SizedBox(height: LifeTokens.space2),
          if (_saved == null)
            const SizedBox.shrink()
          else if (_goals.isEmpty)
            LifeCard(
              child: Text(s.goalsNoneSaved, style: LifeType.caption(context)),
            )
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < _goals.length; i++)
                    LifeRow(
                      title: _goals[i].title,
                      subtitle: _subtitle(context, _goals[i]),
                      value: switch (_newest[_goals[i].id]) {
                        final p? => goalPercent(context, p),
                        null => null,
                      },
                      divider: i < _goals.length - 1,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GoalPlanScreen(goal: _goals[i]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: LifeTokens.space5),
          Text(s.goalSafetyNote, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
