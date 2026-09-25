import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// v2 L3 — Today "hızlı giriş" doğal-dil çubuğu.
///
/// "kahve 45, su 500, 8 saat uyudum" → deterministik parse → ZORUNLU
/// onay-önizleme → gerçek log'lar. Model gerekmez; her cihazda çalışır.
/// Onaysız hiçbir şey yazılmaz; sonuç snack'i yazılan gerçek sayıyı söyler.
class CaptureBar extends ConsumerStatefulWidget {
  const CaptureBar({super.key});

  @override
  ConsumerState<CaptureBar> createState() => _CaptureBarState();
}

class _CaptureBarState extends ConsumerState<CaptureBar>
    with AutomaticKeepAliveClientMixin<CaptureBar> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy) return;
    final l10n = AppLocalizations.of(context)!;

    final parsed = parseQuickCapture(text);
    if (parsed.isEmpty) return;

    // Onay sayfası tutarları kullanıcının GERÇEK para birimiyle göstersin.
    // Parser dahili olarak `unit: 'tl'` üretiyor; sabit "tl" basmak İngilizce
    // arayüzde Today ekranındaki "$" ile çelişiyordu.
    final symbol = ref.read(currencySymbolProvider).value ?? r'$';
    final selected = await CaptureConfirmSheet.show(
      context,
      parsed,
      currencySymbol: symbol,
    );
    if (!mounted || selected == null) return; // iptal — hiçbir şey yazılmadı

    setState(() => _busy = true);
    final writableCount = parsed
        .where((e) => e.type != CaptureType.unknown && e.amount != null)
        .length;
    final written = await ref
        .read(quickCaptureApplyProvider)
        .apply(selected, DateTime.now());
    if (!mounted) return;

    // Yerel kalite defteri (cihazdan çıkmaz): parser nerede zayıf kaldı?
    await logCaptureEvent(
      parsed: parsed.length,
      unknownCount: parsed.length - writableCount,
      lowConfidence: parsed.where((e) => !e.confident).length,
      removedByUser: writableCount - selected.length,
      written: written,
    );

    if (!mounted) return;
    setState(() => _busy = false);
    if (written > 0) {
      _ctrl.clear();
      // Yeni ölçümler korelasyon taramasına anında yansısın.
      ref.invalidate(brainCrossMetricInsightsProvider);
      // v2 L-036 — hızlı kayıt "ruh 4" yazdığında mood sağlayıcıları
      // (autoDispose DEĞİL) tazelenmezse Today mood kartı bayat kalıyordu;
      // import akışıyla AYNI boşluktu (paylaşılan sink mimarisi).
      ref.invalidate(moodTodayProvider);
      ref.invalidate(moodHistoryProvider);
      ref.invalidate(todayTransactionsProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.todayCaptureSaved(written))));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return LifeGlass(
      level: GlassLevel.control,
      borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      padding: const EdgeInsets.only(left: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              enabled: !_busy,
              style: LifeType.body(context).copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.todayCaptureHint,
                hintStyle: LifeType.caption(context).copyWith(fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ),
          IconButton(
            onPressed: _busy ? null : _submit,
            icon: Icon(
              Icons.arrow_upward_rounded,
              size: 20,
              color: LifePalette.of(context).accent,
            ),
            tooltip: l10n.todayCaptureHint,
          ),
        ],
      ),
    );
  }
}
