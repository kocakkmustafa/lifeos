part of 'chat_page.dart';

/// YENİ-18: yerel yaşam akışları ([ChatPage] durumundan taşındı; davranış
/// aynı). İlaç/alışkanlık/hedef/plan/şükran ile izlenen/okunan/oynanan.
extension _ChatLocalLife on _ChatPageState {
  String get _language => Localizations.localeOf(context).languageCode;

  /// Arayüz dilinin ay adları ("3 de noviembre"); intl verisi, 12'nin katı.
  List<String> get _monthNames {
    final d = DateFormat.MMMM(
      Localizations.localeOf(context).toLanguageTag(),
    ).dateSymbols;
    return [...d.MONTHS, ...d.STANDALONEMONTHS, ...d.SHORTMONTHS];
  }

  /// LIFE-UI-08a: cihazda kural tabanlı tanıma; tanınmayan metin bekleyen nota.
  /// [whole]: [text] bir parçaysa mesajın tamamı (günü orada geçebilir).
  Future<void> _localCapture(
    String text,
    ChatStrings s,
    bool dayFirst, {
    String? whole,
  }) async {
    final now = ref.read(clockProvider).now();
    LocalChatParse parse(String? before) => parseLocalChat(
      text,
      now: now,
      dayFirst: dayFirst,
      languageCode: _language,
      monthNames: _monthNames,
      context: [?before, ?whole].join('\n'),
    );
    var local = parse(null);
    final before = _openDay;
    final kinds = {for (final c in local.ready) c.kind, ...local.askedKinds};
    final follows = before != null && kinds.any(before.kinds.contains);
    if (follows) local = parse(before.text);
    if (local.elsewhere && local.askedKinds.isNotEmpty) {
      _openDay = (
        text: follows ? before.text : whole ?? text,
        kinds: {...local.askedKinds, if (follows) ...before.kinds},
      );
    } else if (kinds.isNotEmpty) {
      _openDay = null;
    }
    if (local.recognized) {
      // Her aday kendi kartında: kısmi yazma hatasında diğer adayın yeniden
      // onayı çift yazım üretmez.
      for (final cand in local.ready) {
        _add(_Msg.card(_Card(original: text, candidates: [cand], day: now)));
      }
      for (final cand in local.needDay) {
        _add(
          _Msg.card(
            _Card(original: text, candidates: [cand], askDay: true, day: now),
          ),
        );
      }
      if (local.needAmount.isNotEmpty) {
        _add(_Msg.text(_Who.assistant, s.askAmount(local.needAmount)));
      }
      if (local.leftover.isNotEmpty) {
        final ok = await ref
            .read(chatPendingNotesProvider.notifier)
            .add(local.leftover.join('; '));
        if (mounted && !ok) _add(_Msg.text(_Who.assistant, s.saveFailed));
      }
      return;
    }
    final ok = await ref.read(chatPendingNotesProvider.notifier).add(text);
    if (!mounted) return;
    if (ok) {
      _add(_Msg.aiOff());
    } else {
      _ctrl.text = text;
      _add(_Msg.text(_Who.assistant, s.saveFailed));
    }
  }

  /// LIFE-UI-08c: ilaç/takviye planı + alışkanlık. true = tanındı (kart ve/veya
  /// soru eklendi); yazma YALNIZ onayda.
  Future<bool> _handleLocalLife(String text, ChatStrings s) async {
    final habitRepo = ref.read(habitRepositoryProvider);
    var habits = <Habit>[];
    if (mayNeedHabitList(text)) {
      await readOr<void>(habitRepo.ensureBoxOpen, null);
      habits = await readOr(habitRepo.getHabits, habits);
    }
    if (!mounted) return false;
    final parsed = parseLocalLife(
      text,
      habits: [for (final h in habits) HabitInfo(h.id, h.name)],
    );
    if (!parsed.recognized) return false;
    if (parsed.mixed.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.mixedLife(parsed.mixed)));
      return true;
    }
    final container = ProviderScope.containerOf(context, listen: false);

    for (final m in parsed.meds) {
      final medsRepo = ref.read(medsManagementRepoProvider);
      final dupe = medsRepo.load().any(
        (e) =>
            e.isActive &&
            foldTr(e.name) == foldTr(m.name) &&
            foldTr(e.dose) == foldTr(m.dose),
      );
      if (dupe) {
        _add(_Msg.text(_Who.assistant, s.medExists(m.name)));
        continue;
      }
      final medId = const Uuid().v4();
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.med,
                id: medId,
                label: m.name,
                dose: m.dose,
              ),
              rows: [s.medRow(m), s.rawLine(m.raw), if (m.hedged) s.hedgeNote],
              write: () async {
                final now = DateTime.now();
                final item = MedManagementModel(
                  id: medId,
                  name: m.name,
                  type: m.type,
                  dose: m.dose,
                  frequency: m.frequency,
                  intakeTiming: m.timing,
                  startDate: DateTime(now.year, now.month, now.day),
                  createdAt: now,
                  updatedAt: now,
                );
                final cur = medsRepo.load();
                if (cur.any(
                  (e) =>
                      e.isActive &&
                      foldTr(e.name) == foldTr(m.name) &&
                      foldTr(e.dose) == foldTr(m.dose),
                )) {
                  return false;
                }
                await medsRepo.saveAll([...cur, item]);
                container.invalidate(medsManagementProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final h in parsed.habitAdds) {
      final dupe = habits.any((e) => foldTr(e.name) == foldTr(h.name));
      if (dupe) {
        _add(_Msg.text(_Who.assistant, s.habitExists(h.name)));
        continue;
      }
      final newHabit = Habit(
        name: h.name,
        frequency: h.weeklyTarget == null
            ? HabitFrequency.daily
            : HabitFrequency.flexible,
        weeklyTarget: h.weeklyTarget ?? 4,
      );
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.habit,
                id: newHabit.id,
                label: h.name,
              ),
              rows: [
                s.habitAddRow(h),
                s.rawLine(h.raw),
                if (h.hedged) s.hedgeNote,
              ],
              write: () async {
                if ((await habitRepo.getHabits()).any(
                  (e) => foldTr(e.name) == foldTr(h.name),
                )) {
                  return false;
                }
                await habitRepo.addHabit(newHabit);
                container.invalidate(habitProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final d in parsed.habitDones) {
      // toggleHabit işaretliyi KALDIRIR: bugün zaten işaretliyse kart yok.
      if (habitRepo.isHabitDone(d.habitId, DateTime.now())) {
        _add(_Msg.text(_Who.assistant, s.habitAlreadyDone(d.habitName)));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              rows: [
                s.habitDoneRow(d),
                s.rawLine(d.raw),
                if (d.hedged) s.hedgeNote,
              ],
              write: () async {
                if (habitRepo.isHabitDone(d.habitId, DateTime.now())) {
                  return false;
                }
                await habitRepo.toggleHabit(d.habitId, DateTime.now());
                container.invalidate(habitProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final g in parsed.goals) {
      final repo = ref.read(quarterlyPlanRepositoryProvider);
      final plan = await readOr<QuarterlyPlan?>(repo.getActivePlan, null);
      if (!mounted) return false;
      if (plan == null) {
        _add(_Msg.text(_Who.assistant, s.goalNoPlan));
        continue;
      }
      if (plan.goals.any((e) => foldTr(e.title) == foldTr(g.title))) {
        _add(_Msg.text(_Who.assistant, s.goalExists(g.title)));
        continue;
      }
      if (plan.goals.length >= 4) {
        _add(_Msg.text(_Who.assistant, s.goalPlanFull));
        continue;
      }
      final goalId = const Uuid().v4();
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.goal,
                id: goalId,
                label: g.title,
                target: g.target,
                unit: g.unit,
              ),
              rows: [s.goalRow(g), s.rawLine(g.raw)],
              write: () async {
                final cur = await repo.getActivePlan();
                if (cur == null ||
                    cur.goals.length >= 4 ||
                    cur.goals.any((e) => foldTr(e.title) == foldTr(g.title))) {
                  return false;
                }
                await repo.savePlan(
                  cur.copyWith(
                    goals: [
                      ...cur.goals,
                      QuarterlyGoal(
                        id: goalId,
                        title: g.title,
                        module: 'life',
                        targetValue: g.target,
                        unit: g.unit,
                        priority: cur.goals.length + 1,
                      ),
                    ],
                  ),
                );
                container.invalidate(quarterlyPlanProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final p in parsed.plans) {
      final repo = ref.read(quarterlyPlanRepositoryProvider);
      final start = DateTime(p.year, (p.quarter - 1) * 3 + 1, 1);
      final end = DateTime(
        p.year,
        p.quarter * 3 + 1,
        1,
      ).subtract(const Duration(seconds: 1));
      bool clash(List<QuarterlyPlan> all) => all.any(
        (e) =>
            e.title == p.title ||
            (!e.startDate.isAfter(end) && !e.endDate.isBefore(start)),
      );
      final all = await readOr(repo.getAllPlans, <QuarterlyPlan>[]);
      if (!mounted) return false;
      if (clash(all)) {
        _add(_Msg.text(_Who.assistant, s.planExists(p.title)));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              rows: [s.planRow(p), s.rawLine(p.raw)],
              write: () async {
                if (clash(await repo.getAllPlans())) return false;
                await repo.savePlan(
                  QuarterlyPlan(
                    id: const Uuid().v4(),
                    title: p.title,
                    startDate: start,
                    endDate: end,
                  ),
                );
                container.invalidate(quarterlyPlanProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }

    for (final g in parsed.gratitudes) {
      final store = ref.read(chatGratitudeStoreProvider);
      final day = DateTime.now().toIso8601String().substring(0, 10);
      List<String> lines;
      try {
        lines = await store.readDay(day);
      } catch (_) {
        if (mounted) _add(_Msg.text(_Who.assistant, s.saveFailed));
        continue;
      }
      if (!mounted) return false;
      final norm = foldTr(g.text).trim();
      if (lines.any((l) => foldTr(l).trim() == norm)) {
        _add(_Msg.text(_Who.assistant, s.gratitudeExists));
        continue;
      }
      final slot = lines.indexWhere((l) => l.trim().isEmpty);
      if (slot < 0) {
        _add(_Msg.text(_Who.assistant, s.gratitudeFull));
        continue;
      }
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.gratitude,
                id: '',
                label: g.text,
                day: day,
              ),
              rows: [s.gratitudeRow(g, slot + 1), s.rawLine(g.raw)],
              write: () async {
                // Var olan satır EZİLMEZ: onay anında boş yer yeniden aranır.
                final cur = await store.readDay(day);
                if (cur.any((l) => foldTr(l).trim() == norm)) return false;
                final i = cur.indexWhere((l) => l.trim().isEmpty);
                if (i < 0) return false;
                final next = [...cur]..[i] = g.text;
                await store.writeDay(day, next);
                return true;
              },
            ),
          ),
        ),
      );
    }

    if (parsed.asks.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.askLife(parsed.asks)));
    }
    return true;
  }

  /// LIFE-UI-10: izlenen/okunan/oynanan/hobi. true = tanındı (kart ve/veya
  /// soru eklendi); yazma YALNIZ onayda. Sağlık verisi değildir; para yoktur.
  Future<bool> _handleLocalLifestyle(String text, ChatStrings s) async {
    final parsed = parseLocalLifestyle(text);
    if (!parsed.recognized) return false;
    if (parsed.mixed.isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.mixedLife(parsed.mixed)));
      return true;
    }
    if (parsed.askTitle) {
      _add(_Msg.text(_Who.assistant, s.askLifestyleTitle));
      return true;
    }
    final store = ref.read(chatLifestyleStoreProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    for (final c in parsed.candidates) {
      LifestyleActivity? same() {
        for (final e in store.all()) {
          if (e.category == c.category &&
              foldTr(e.title).trim() == foldTr(c.title).trim()) {
            return e;
          }
        }
        return null;
      }

      final done = c.status == ActivityStatus.completed;
      final now = DateTime.now();
      // Takvim günü: yaz saati geçişinde 24 saat çıkarmak günü kaydırır.
      final when = c.yesterday
          ? DateTime(now.year, now.month, now.day - 1, now.hour, now.minute)
          : now;
      final cur = same();
      if (cur != null) {
        // Aynı ad var. Durum ilerliyorsa (bitmemiş → bitti, listede → sürüyor)
        // YENİ satır değil, onay kartıyla durum güncellemesi; aksi hâlde
        // "zaten var" (yinelenen satır yazılmaz).
        final advances =
            (done && cur.status != ActivityStatus.completed) ||
            (!done &&
                (cur.status == ActivityStatus.todo ||
                    cur.status == ActivityStatus.dropped));
        if (!advances) {
          _add(_Msg.text(_Who.assistant, s.lifestyleExists(c.title)));
          continue;
        }
        final before = cur.status;
        _add(
          _Msg.card(
            _Card(
              original: text,
              day: DateTime.now(),
              health: _HealthItem(
                rows: [s.lifestyleRow(c), s.rawLine(c.raw)],
                write: () async {
                  final now = same();
                  if (now == null || now.id != cur.id || now.status != before) {
                    return false;
                  }
                  await store.update(
                    now.copyWith(
                      status: c.status,
                      completedAt: done ? when : null,
                    ),
                  );
                  container.invalidate(lifestyleActivitiesProvider);
                  return true;
                },
              ),
            ),
          ),
        );
        continue;
      }
      final act = LifestyleActivity.create(
        category: c.category,
        title: c.title,
        status: c.status,
      ).copyWith(completedAt: done ? when : null);
      _add(
        _Msg.card(
          _Card(
            original: text,
            day: DateTime.now(),
            health: _HealthItem(
              track: ChatWrite(
                kind: EditKind.lifestyle,
                id: act.id,
                label: c.title,
                unit: c.category.name,
              ),
              rows: [s.lifestyleRow(c), s.rawLine(c.raw)],
              write: () async {
                // Çift onayda/aynı adla ikinci satır yazılmaz.
                if (same() != null) return false;
                await store.add(act);
                container.invalidate(lifestyleActivitiesProvider);
                return true;
              },
            ),
          ),
        ),
      );
    }
    return true;
  }
}
