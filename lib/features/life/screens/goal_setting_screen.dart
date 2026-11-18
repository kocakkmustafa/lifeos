import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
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
  List<LongTermGoal> _goals = const [];

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  /// Kayıtlı hedefleri GERÇEK depodan okur; okuma başarısızsa liste boş
  /// kalır, sahte hedef gösterilmez.
  Future<void> _loadGoals() async {
    try {
      final goals = await ref
          .read(lifeReadRepositoryProvider)
          .getLongTermGoals();
      if (!mounted) return;
      setState(() => _goals = goals);
    } catch (_) {
      // okuma başarısız: boş liste
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.goalIntroTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeCard(child: Text(s.goalIntroBody, style: LifeType.body(context))),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAdd),
          const SizedBox(height: LifeTokens.space5),
          Text(s.goalsSaved, style: LifeType.label(context)),
          const SizedBox(height: LifeTokens.space2),
          if (_goals.isEmpty)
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
                      subtitle: _goals[i].measurableTarget,
                      divider: i < _goals.length - 1,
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
