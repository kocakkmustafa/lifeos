part of 'chat_page.dart';

// L2-053 — AI kapalıyken sohbetin yönlendirme adımı: mesaj önce TEK yerde,
// `routeMessage` ile parçalara ayrılır; yalnız kayıt parçası yerel
// tanıyıcılara gider.
extension _ChatRoute on _ChatPageState {
  /// AI kapalı, kriz ve PSS kontrolünden SONRA çağrılır.
  Future<void> _routeLocal(String text, ChatStrings s, bool? dayFirst) async {
    // Bekleyen düzelt seçimi ya da açık düzelt kartı varken yanıt önce
    // ona gider (seçim, vazgeç).
    if ((_pendingEdit != null || _hasOpenEditCard()) &&
        await _handleLocalEdit(text, s)) {
      return;
    }
    if (!mounted) return;
    // L2-053: her parça TEK yerde, yönlendiricide, kendi dilinin
    // kurallarıyla soru, plan, kayıt, değişiklik ya da olumsuz diye
    // ayrılır. Yalnız kayıt parçası kayda doğru gider; soru, plan ve
    // olumsuz cümle ne kart ne bekleyen not olur.
    final routed = routeMessage(text, appLanguage: _language);
    // L2-062: hikâye dilimi açıkken (bugün kapalı) bir türün aldığı kayıt
    // parçaları onay şeridine gider; dönen metin, hiçbir türün almadığı
    // kayıt parçalarıdır (boş: hepsi alındı). Soru, olumsuz, değişiklik ve
    // plan parçaları HER ZAMAN özgün mesajdan aşağıda yanıtlanır.
    final story = StorySurface.routedHook(sliceOn: StoryStripSources.sliceOn);
    StoryTaken? taken;
    if (story != null) {
      try {
        taken = await story(routed, text);
      } on Object {
        // Şerit düşerse mesaj eski yoldan gider; hiçbir kayıt kaybolmaz.
        taken = null;
      }
      if (!mounted) return;
    }
    final storyRest = taken?.rest;
    // Şeridin aldığı parça (plan, soru, olumsuz da olsa) yeniden
    // yanıtlanmaz: bir girdinin tek yanıtı olur (cihaz masası 19, B).
    final left = [
      for (final (i, p) in routed.parts.indexed)
        if (!(taken?.parts.contains(i) ?? false)) p,
    ];
    Iterable<RoutedPart> open(MessageRoute r) =>
        left.where((p) => p.route == r);
    if (storyRest == null && (routed.parts.isEmpty || routed.onlyRecords)) {
      // Düzelt tanıyıcısı ikinci koruma olarak kalır (adı geçen kayıt).
      if (await _handleLocalEdit(text, s)) return;
      if (!mounted) return;
      await _localRecord(text, s, dayFirst, routed.recordLanguage);
      return;
    }
    final record = storyRest == null
        ? routed.recordText
        : (storyRest.isEmpty ? null : storyRest);
    if (record != null) {
      await _localRecord(record, s, dayFirst, routed.recordLanguage);
      if (!mounted) return;
    }
    final changes = [for (final p in open(MessageRoute.change)) p.text];
    final change = changes.isEmpty ? null : changes.join('; ');
    if (change != null) {
      // Değişiklik tek kaydı adlandırır ya da sorar; yeni kayıt olmaz.
      // L2-080: a record the story saved comes first; it is offered as a button.
      final history = StoryStripSources.history(currentCaptureOwnerRef);
      final said = history == null
          ? null
          : await _addSaid(history, change, text, s);
      if (!mounted) return;
      final named = said == true || await _handleLocalEdit(change, s);
      if (!mounted) return;
      if (!named) {
        _addLinked(
          said == null ? s.routeChangeAsk : s.editNone(EditKind.any),
          change,
        );
      }
    }
    if (open(MessageRoute.question).isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.routeQuestionOffline));
    }
    var planAnswered = false;
    for (final part in open(MessageRoute.plan)) {
      // İlaç, alışkanlık ve hedef planları kendi onay kartını alır.
      if (await _handleLocalLife(part.text, s)) continue;
      if (!mounted) return;
      if (!planAnswered) {
        planAnswered = true;
        _add(_Msg.text(_Who.assistant, s.routePlanNotSaved));
      }
    }
    if (open(MessageRoute.negation).isNotEmpty) {
      _add(_Msg.text(_Who.assistant, s.routeNegationNotSaved));
    }
  }

  /// LIFE-UI-08a: kayıt parçası için cihazda kural tabanlı tanıma (kriz
  /// kontrolünden ve yönlendiriciden SONRA). Ağ/AI yok; yazma yalnız onay
  /// kartından sonra. Tanınmayan metin eskisi gibi bekleyen nota gider.
  Future<void> _localRecord(
    String text,
    ChatStrings s,
    bool? dayFirst,
    String languageCode,
  ) async {
    if (await _handleLocalLife(text, s)) return;
    if (!mounted) return;
    if (await _handleLocalLifestyle(text, s)) return;
    if (!mounted) return;
    final lab = _handleLocalHealth(text, s);
    final rest = lab?.rest;
    if (lab == null || rest == null) {
      await _localCapture(text, s, dayFirst, languageCode: languageCode);
    } else if (rest.isNotEmpty) {
      // Tahlil parçası çıkarıldı; kalan metin kaybolmaz (08a yolu).
      if (_onlyLabDay(lab.dayText)) return; // yalnız tahlilin günü
      await _localCapture(
        rest,
        s,
        dayFirst,
        whole: lab.dayText,
        languageCode: languageCode,
      );
    }
  }
}
