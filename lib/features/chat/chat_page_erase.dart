part of 'chat_page.dart';

/// L2-036: sohbette yazılmış kaydın silinmesi. Söylenen söz, olan bitenle aynı.
extension _ChatErase on _ChatPageState {
  /// The record a chat write stands for, as the erase looks it up.
  CaptureRecordSpec _specOf(ChatWrite w) => CaptureRecordSpec(
    kind: _ChatPageState._eraseToEdit.entries
        .firstWhere((e) => e.value == w.kind)
        .key,
    day: DateTime.parse(w.day),
    amount: w.amount,
    raw: w.raw,
    candidateId: w.candidateId,
    ownerRef: w.ownerRef,
    labId: w.kind == EditKind.lab ? w.id : null,
  );

  /// Başlamış (ya da şu an süren) bir silme vazgeçmekle durmaz: "hiçbir şeyi
  /// değiştirmedim" denmez.
  String _cancelText(Iterable<ChatWrite?> of, ChatStrings s) =>
      of.any(
        (w) =>
            w != null &&
            (w.eraseStarted ||
                (w.running != null && kRecordKinds.contains(w.kind))),
      )
      ? s.eraseUnfinished
      : s.editCancelled;

  /// Kayıt bitti: günlükten düşer, aynı kayda açık öteki kartlar kapanır.
  /// Silme değere göre seçer; açık kalan kart eş değerli başka kaydı silerdi.
  /// Yalnız onay akışından çağrılır; ekranı [_ChatPageState._approve] tazeler.
  void _closeWrite(ChatWrite w) {
    _writes.remove(w);
    w.eraseStarted = false;
    for (final m in _msgs) {
      final c = m.card;
      if (c?.health?.edits == w && c!.state == _CardState.idle) {
        c
          ..state = _CardState.dismissed
          ..result = null; // "başladı ama bitmedi" artık doğru değil
      }
    }
  }

  /// Aynı kaydın onayları sıraya girer; öndeki bitirdiyse sonraki, eş değerli
  /// başka bir kayda dokunmadan durur.
  Future<bool> _oneAtATime(
    ChatWrite w,
    ChatStrings s,
    Future<bool> Function() body,
  ) async {
    final before = w.running;
    final done = Completer<void>();
    w.running = done.future;
    try {
      await before;
      if (!_writes.contains(w)) throw _EraseNotDone(s.eraseGone);
      return await body();
    } finally {
      if (w.running == done.future) w.running = null;
      done.complete();
    }
  }

  /// Su/uyku/harcama/gelir/ruh hâli/tahlil: izleriyle siler. "Silindi"
  /// denemeyecek her sonuç [_EraseNotDone] ile kendi sözünü taşır.
  Future<void> _eraseRecord(
    ChatWrite w,
    ChatStrings s,
    ProviderContainer container,
  ) async {
    void refresh() {
      invalidateFinanceProviders(container.invalidate);
      container.invalidate(moodTodayProvider);
      container.invalidate(moodHistoryProvider);
      container.invalidate(sleepEntriesProvider);
      container.invalidate(brainCrossMetricInsightsProvider);
      container.invalidate(todayPriorityCardsProvider);
      container.invalidate(bloodworkEntriesProvider);
    }

    final CaptureEraseOutcome out;
    try {
      out = await ref
          .read(captureRecordEraserProvider)
          .erase(_specOf(w), onUnfinished: () => w.eraseStarted = true);
    } catch (_) {
      if (!w.eraseStarted) throw _EraseNotDone(s.eraseNotStarted);
      refresh(); // ana kayıt gitmiş olabilir
      throw _EraseNotDone(s.eraseUnfinished);
    }
    final started = w.eraseStarted;
    switch (out) {
      case CaptureEraseOutcome.erased:
        _closeWrite(w);
        refresh();
      case CaptureEraseOutcome.notFound:
        // Yarım kalan silme arkada bitmişse kayıt silinmiştir; değilse kayıt
        // yoktu, yalnız kalan izi temizlendi.
        _closeWrite(w);
        refresh();
        if (!started) throw _EraseNotDone(s.eraseGone);
      case CaptureEraseOutcome.blocked:
        if (!started) throw _EraseNotDone(s.editBlocked);
        // Silme arkada bitti; günde duran yeni bir kayıttır.
        _closeWrite(w);
        refresh();
        throw _EraseNotDone(s.eraseGone);
      case CaptureEraseOutcome.interrupted:
        // Hesap değişti: kalanı o hesaba dönülünce silinir.
        w.eraseStarted = true;
        throw _EraseNotDone(s.eraseUnfinished);
    }
  }
}
