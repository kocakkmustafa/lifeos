part of 'chat_page.dart';

/// YENİ-18: sohbet sayfasının görünüm parçaları ([ChatPage] durumundan
/// taşındı; davranış, anahtar ve semantics aynı).
extension _ChatPageView on _ChatPageState {
  /// The messages (or the guide while there are none).
  Widget _messages(BuildContext context, ChatStrings s) => _msgs.isEmpty
      ? _guide(context, s)
      : ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          itemCount: _msgs.length + (_busy ? 1 : 0),
          itemBuilder: (ctx, i) => i == _msgs.length
              ? _bubble(
                  ctx,
                  _Who.assistant,
                  Text(s.thinking, style: LifeType.caption(ctx)),
                )
              : _msgView(ctx, _msgs[i], s),
        );

  Widget _header(BuildContext context, ChatStrings s, int pending) {
    final p = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('chat-close'),
            tooltip: s.close,
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.inkPrimary),
          ),
          Expanded(child: Text(s.title, style: LifeType.h2(context))),
          if (pending > 0)
            LifeChip(label: s.pending(pending), selected: false, onTap: null),
          _temporarySwitch(context, s),
        ],
      ),
    );
  }

  Widget _guide(BuildContext context, ChatStrings s) {
    // Scrolls when large text needs more than the room above the field.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: LifeEnter(
          index: 4,
          child: Text(
            s.guide,
            key: const ValueKey('chat-guide'),
            textAlign: TextAlign.center,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ),
      ),
    );
  }

  /// L2-214: the scaffold is only the part above the composer, so a snack bar
  /// stands there and never covers the field.
  Widget _aboveComposer(LayoutWidgetBuilder builder) => Scaffold(
    backgroundColor: Colors.transparent,
    resizeToAvoidBottomInset: false,
    body: LayoutBuilder(builder: builder),
  );

  /// The page over the room the keyboard leaves, as a Scaffold lays it out.
  Widget _aboveKeyboard(
    BuildContext context, {
    required Color color,
    required Widget child,
  }) => Material(
    color: color,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child,
      ),
    ),
  );

  Widget _bubble(BuildContext context, _Who who, Widget child) {
    final p = LifePalette.of(context);
    final user = who == _Who.user;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: math.min(MediaQuery.sizeOf(context).width * .82, 640),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: user ? p.accent : p.glassCard,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: user ? null : Border.all(color: p.line),
        ),
        child: child,
      ),
    );
  }

  TextStyle _msgStyle(BuildContext context, {Color? color}) =>
      LifeType.body(context).copyWith(fontSize: 17, color: color);

  Widget _msgView(BuildContext context, _Msg m, ChatStrings s) {
    final p = LifePalette.of(context);
    if (m.image != null) {
      return _bubble(
        context,
        _Who.user,
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(m.image!),
            width: 180,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Icon(Icons.image_outlined, color: p.onAccent),
          ),
        ),
      );
    }
    if (m.card != null) return _cardView(context, m.card!, s);
    if (m.pendingCount == -1) {
      return _bubble(
        context,
        _Who.assistant,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.aiOffTitle,
              style: _msgStyle(context).copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(s.aiOffBody, style: _msgStyle(context)),
          ],
        ),
      );
    }
    if (m.pendingCount > 0) {
      return _bubble(
        context,
        _Who.assistant,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.pendingReady(m.pendingCount), style: _msgStyle(context)),
            const SizedBox(height: 8),
            _pill(context, s.processNow, _processPending, filled: true),
          ],
        ),
      );
    }
    final user = m.who == _Who.user;
    return _bubble(
      context,
      m.who,
      m.links.isNotEmpty || m.saved.isNotEmpty || m.toErase
          ? _linkedAnswer(context, m)
          : m.deleteId == null
          ? Text(
              m.text!,
              style: _msgStyle(context, color: user ? p.onAccent : null),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.text!, style: _msgStyle(context)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (m.retryId != null)
                      _pill(
                        context,
                        s.sendNoteAgain,
                        _busy || _writingNotes.contains(m.retryId)
                            ? null
                            : () => _retryNote(m.retryId!),
                        filled: true,
                      ),
                    _pill(context, s.deleteNote, () async {
                      await ref
                          .read(chatPendingNotesProvider.notifier)
                          .remove(m.deleteId!);
                    }, filled: false),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _pill(
    BuildContext context,
    String label,
    VoidCallback? onTap, {
    required bool filled,
  }) {
    final p = LifePalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: kLifeTouchTarget,
        minWidth: kLifeTouchTarget,
      ),
      child: Material(
        color: filled ? p.accent : p.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: LifeType.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: filled ? p.onAccent : p.inkPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _symbols = {
    'TRY': '₺',
    'USD': r'$',
    'EUR': '€',
    'JPY': '¥',
    'CNY': '¥',
    'KRW': '₩',
    'INR': '₹',
    'BRL': r'R$',
    'IDR': 'Rp',
    'PLN': 'zł',
  };

  /// Kartın para adayları metinde açık ve profilinkinden FARKLI bir para birimi
  /// taşıyorsa eyleme dönük uyarı (tutar dönüştürülmez, yazılmaz); yoksa null.
  String? _currencyNote(_Card c, String? profile) {
    final list = c.candidates;
    if (list == null || profile == null) return null;
    for (final x in list) {
      if (!captureCandidateNeedsCurrencyContext(x)) continue;
      final code = captureExplicitCurrencyCode(x.raw, profileCurrency: profile);
      // The button under this card, by its own label (L2-214).
      final button = ChatStrings.of(context).fix;
      final b = NehirB.of(context);
      if (code == null) return b.currencyUnclear(dugme: button);
      if (code != profile.toUpperCase()) {
        return b.currencyMismatchDetail(code, profile, dugme: button);
      }
    }
    return null;
  }

  /// Açık birim varsa onun sembolü; birim işareti hiç yoksa profil sembolü;
  /// işaret var ama anlaşılamıyorsa (GBP, çoklu) sembol gösterilmez.
  String _moneySymbol(
    CaptureCandidate x,
    String profileSymbol,
    String? profile,
  ) {
    if (!captureCandidateNeedsCurrencyContext(x)) return profileSymbol;
    return _symbols[captureExplicitCurrencyCode(
          x.raw,
          profileCurrency: profile,
        )] ??
        '';
  }

  String _moneyText(
    CaptureCandidate x,
    String symbol,
    String? profile,
    ChatStrings s,
  ) => '${_moneySymbol(x, symbol, profile)}${s.number(x.amount!)}';

  /// The button that names the uncertain amount the person has to look at.
  String _amountAsk(BuildContext context, _Card c, ChatStrings s) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.aiSourceConfirm(
      l10n.aiSourceFieldAmount,
      [
        for (final x in c.candidates!.where(c.amountUnsure))
          _moneyText(
            x,
            ref.watch(currencySymbolProvider).asData?.value ?? '',
            ref.watch(currencyCodeProvider).asData?.value,
            s,
          ),
      ].join(', '),
    );
  }

  /// Gün ayrı seçiciyle sorulur; notlar ve onay düğmeleri öbür alanlar için.
  SourceVerdict _withoutDay(SourceVerdict v) => SourceVerdict(
    gaps: [
      for (final g in v.gaps)
        if (g.field != SourceField.day) g,
    ],
    refused: v.refused,
    conversions: v.conversions,
  );

  String _dayText(BuildContext context, DateTime d) => DateFormat.yMMMEd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(d);

  /// Günü çözülemeyen kayıt için kullanıcıya gün seçtirir (gelecek gün yok).
  /// [aiRow]: AI kartında yalnız o satırın günü.
  Future<void> _pickDay(_Card c, {int? aiRow}) async {
    // A day pill shown for a live ask opens the picker too (L2-061).
    if (c.state != _CardState.idle || (c.aiAsk.isEmpty && !c.askDay)) return;
    final today = DateUtils.dateOnly(c.day);
    final picked = await showDatePicker(
      context: context,
      initialDate:
          c.aiPicked[aiRow] ?? c.recordDay ?? c.candidates?.first.date ?? today,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked == null || !mounted || c.state != _CardState.idle) return;
    final ai = c.ai;
    _setCard(() {
      c.moodSwap = null;
      if (c.health != null) {
        c.recordDay = picked;
        return;
      }
      if (ai != null && aiRow != null) {
        c.aiPicked[aiRow] = picked;
        // Kişinin seçtiği gün bir kaynaktır (L2-061).
        c.aiSource?.confirmed.add((aiRow, SourceField.day, 'date'));
        c.ai = AiParseResult(
          confidence: ai.confidence,
          actions: [
            for (final (i, a) in ai.actions.indexed)
              i == aiRow
                  ? AiAction(
                      type: a.type,
                      date: _ChatPageState._ymd(picked),
                      data: a.data,
                    )
                  : a,
          ],
        );
        return;
      }
      c.candidates = [
        for (final x in c.candidates!) x.edited(date: picked, at: c.day),
      ];
    });
  }

  List<String> _rows(BuildContext context, _Card c, ChatStrings s) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = ref.watch(currencySymbolProvider).asData?.value ?? '';
    final profile = ref.watch(currencyCodeProvider).asData?.value;
    if (c.health != null) {
      return [
        ...c.health!.rows,
        if (c.dayMissing)
          l10n.captureSheetDateNeeded
        else if (c.health!.showDay)
          _dayText(context, c.recordDay ?? c.day),
      ];
    }
    if (c.ai != null) {
      final verdict = c.aiVerdict;
      return [
        for (final (i, a) in c.ai!.actions.indexed)
          if (a.type == 'unknown')
            '${s.unknownRow}: ${a.reason ?? '—'}'
          else
            [
              aiActionSummary(l10n, a, currencySymbol: symbol),
              // Yazılacak gün her zaman görünür.
              c.aiAsk.contains(i) && !c.aiPicked.containsKey(i)
                  ? l10n.captureSheetDateNeeded
                  : _dayText(context, DateTime.tryParse(a.date) ?? c.day),
              // L2-061: metinde kaynağı olmayan alan ya da yazılmama nedeni.
              if (verdict != null)
                for (final n in aiSourceNotes(l10n, _withoutDay(verdict), i)) n,
            ].join(' · '),
      ];
    }
    return [
      if (c.moodSwap case final m?) ...[
        s.editFixTitle,
        l10n.chatFixRow(
          '${NehirB.of(context).kindLabel(CandidateKind.mood)} ${m.from} · '
              '${_dayText(context, m.day)}',
          '${m.to}',
        ),
      ],
      for (final x in c.candidates!)
        [
          x.raw,
          if (x.amount != null)
            x.kind == CandidateKind.expense ||
                    x.kind == CandidateKind.receipt ||
                    x.kind == CandidateKind.income
                // Metindeki açık para birimi gösterilir (profil sembolü
                // uydurulmaz); açık işaret yoksa profil sembolü.
                ? _moneyText(x, symbol, profile, s)
                : s.amount(x.amount!, x.unit),
          // Fiş kartının günü zaten notta yazar.
          if (x.date == null && c.askDay)
            l10n.captureSheetDateNeeded
          else if (c.note == null)
            _dayText(context, x.date ?? c.day),
          if (c.amountUnsure(x)) l10n.captureSheetLowConfidence,
          ?_currencyNote(c, profile),
        ].join(' · '),
    ];
  }

  Widget _cardView(BuildContext context, _Card c, ChatStrings s) {
    final p = LifePalette.of(context);
    final rows = _rows(context, c, s);
    final done = c.state == _CardState.done;
    final dismissed = c.state == _CardState.dismissed;
    return _bubble(
      context,
      _Who.assistant,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // L2-177: a card the online AI made says so.
          if (c.ai != null) const AiMadeTag(),
          Text(
            c.health?.title ?? c.health?.heading ?? s.candidates(c.count),
            style: _msgStyle(context),
          ),
          const SizedBox(height: 8),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(r, style: LifeType.body(context)),
            ),
          if (c.note != null) ...[
            const SizedBox(height: 4),
            Text(c.note!, style: LifeType.caption(context)),
          ],
          if (c.result != null) ...[
            const SizedBox(height: 4),
            Text(
              c.result!,
              style: LifeType.caption(context).copyWith(
                color: done && !c.undoError ? p.success : p.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (done && c.undoable(_writes).isNotEmpty) ...[
            const SizedBox(height: 8),
            KeyedSubtree(
              key: const ValueKey('chat-card-undo'),
              child: _pill(
                context,
                s.undo,
                c.undoing ? null : () => _undoCard(c),
                filled: false,
              ),
            ),
          ],
          if (!done && !dismissed) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final i in c.aiAsk)
                  _pill(
                    context,
                    [
                      MaterialLocalizations.of(context).datePickerHelpText,
                      if (c.aiAsk.length > 1) rows[i].split(' · ').first,
                    ].join(': '),
                    c.state == _CardState.busy
                        ? null
                        : () => _pickDay(c, aiRow: i),
                    filled: !c.aiPicked.containsKey(i),
                  ),
                // L2-061: günden başka kaynaksız alan, tek tek onaylanır.
                if (c.aiVerdict case final v?)
                  for (final g in aiSourceAsks(_withoutDay(v), -1, all: true))
                    if (c.ai!.actions[g.row].type != 'unknown')
                      _pill(
                        context,
                        AppLocalizations.of(context)!.aiSourceConfirm(
                          aiSourceFieldLabel(
                            AppLocalizations.of(context)!,
                            g.field,
                          ),
                          aiSourceValue(
                            context,
                            c.ai!.actions[g.row],
                            g,
                            day: c.aiSource!.now,
                          ),
                        ),
                        c.state == _CardState.busy
                            ? null
                            : () => _setCard(() => c.aiSource!.confirm(g)),
                        filled: true,
                      ),
                if (c.amountOpen)
                  _pill(
                    context,
                    _amountAsk(context, c, s),
                    c.state == _CardState.busy
                        ? null
                        : () => _setCard(() => c.amountSeen = true),
                    filled: true,
                  ),
                if (c.askDay && c.aiAsk.isEmpty)
                  _pill(
                    context,
                    MaterialLocalizations.of(context).datePickerHelpText,
                    c.state == _CardState.busy ? null : () => _pickDay(c),
                    filled: c.dayMissing,
                  ),
                _pill(
                  context,
                  c.moodSwap != null
                      ? s.confirmFix
                      : c.health?.confirmLabel ?? s.approve,
                  c.state == _CardState.busy ||
                          c.count == 0 ||
                          c.dayMissing ||
                          c.sourceOpen ||
                          c.amountOpen ||
                          (c.ai != null && c.aiSavable == 0)
                      ? null
                      : () => _approve(c),
                  filled: !c.dayMissing && !c.sourceOpen && !c.amountOpen,
                ),
                _pill(
                  context,
                  c.health?.edit == true ? s.cancelEdit : s.fix,
                  c.state == _CardState.busy
                      ? null
                      : c.health?.edit == true
                      ? () => _cancelEditCard(c)
                      : () => _fix(c),
                  filled: false,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _composer(BuildContext context, ChatStrings s, bool aiOff) {
    final p = LifePalette.of(context);
    final hasText = _ctrl.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // L2-177: where the voice goes, from the one table, as soon as the
          // microphone is asked for and while it listens.
          if (_voiceStarting || _listening)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: Text(
                dataFlowLine(AppLocalizations.of(context)!, DataFlow.voice),
                key: const ValueKey('chat-voice-destination'),
                style: LifeType.caption(context),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                key: const ValueKey('chat-plus'),
                tooltip: s.add,
                constraints: const BoxConstraints(
                  minWidth: kLifeTouchTarget,
                  minHeight: kLifeTouchTarget,
                ),
                onPressed: _busy || _listening ? null : _plus,
                icon: Icon(Icons.add_rounded, color: p.accent),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.bgInset,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.line),
                  ),
                  child: TextField(
                    key: const ValueKey('chat-input'),
                    controller: _ctrl,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: LifeType.body(context).copyWith(fontSize: 17),
                    decoration: InputDecoration(
                      hintText: aiOff ? s.hintAiOff : s.hint,
                      // Desk 19 D: one line, so a large text with the
                      // keyboard open leaves the strip its room.
                      hintMaxLines: 1,
                      hintStyle: LifeType.body(
                        context,
                      ).copyWith(fontSize: 17, color: p.inkSecondary),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
              if (hasText && !_listening)
                IconButton(
                  key: const ValueKey('chat-send'),
                  tooltip: s.send,
                  constraints: const BoxConstraints(
                    minWidth: kLifeTouchTarget,
                    minHeight: kLifeTouchTarget,
                  ),
                  onPressed: _busy ? null : _send,
                  icon: Icon(Icons.arrow_upward_rounded, color: p.accent),
                )
              else
                IconButton(
                  key: const ValueKey('chat-voice'),
                  // L2-177: the start says where the voice goes.
                  tooltip: _listening
                      ? s.voiceStop
                      : '${s.voiceStart}. '
                            '${dataFlowLine(AppLocalizations.of(context)!, DataFlow.voice)}',
                  constraints: const BoxConstraints(
                    minWidth: kLifeTouchTarget,
                    minHeight: kLifeTouchTarget,
                  ),
                  onPressed: _busy || _voiceStarting ? null : _toggleVoice,
                  icon: Icon(
                    _listening
                        ? Icons.stop_circle_outlined
                        : Icons.mic_none_rounded,
                    color: p.accent,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
