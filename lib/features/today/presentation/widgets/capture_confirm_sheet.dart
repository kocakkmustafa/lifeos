import 'package:flutter/material.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// v2 L3 — ZORUNLU onay-önizleme sheet'i ("bunu mu demek istedin?").
///
/// Dürüstlük kuralları:
/// - `unknown`/sayısız parçalar SEÇİLEMEZ ve "anlaşılmadı — yazılmayacak"
///   olarak açıkça görünür (sessizce yutulmaz, uydurulmaz).
/// - Düşük-güvenli yorum sarı "kontrol et" çipiyle vurgulanır.
/// - Kullanıcı istemediği parçayı tek dokunuşla çıkarır; onay olmadan
///   HİÇBİR ŞEY yazılmaz.
class CaptureConfirmSheet extends StatefulWidget {
  const CaptureConfirmSheet({
    super.key,
    required this.entries,
    this.currencySymbol = r'$',
  });
  final List<CapturedEntry> entries;

  /// Kullanıcının para birimi sembolü. Parser `unit: 'tl'` gibi DAHİLİ bir kod
  /// üretiyor (depolama ve testler ona bağlı, değiştirilmedi); gösterimde o kod
  /// kullanıcının gerçek para birimine çevriliyor. Sheet'i Riverpod'a bağlamak
  /// yerine dışarıdan geçiriyoruz: widget aptal kalıyor ve mevcut widget testi
  /// `ProviderScope` olmadan çalışmaya devam ediyor.
  final String currencySymbol;

  /// Kullanıcının onayladığı parçaları döndürür; iptalde null.
  static Future<List<CapturedEntry>?> show(
    BuildContext context,
    List<CapturedEntry> entries, {
    String currencySymbol = r'$',
  }) {
    if (BackupLifecycle.isWiping) return Future.value(null);
    final revision = BackupLifecycle.revision;
    return showModalBottomSheet<List<CapturedEntry>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => AnimatedBuilder(
        animation: BackupLifecycle.changes,
        builder: (_, _) {
          if (BackupLifecycle.isWiping ||
              revision != BackupLifecycle.revision) {
            // Hide private content immediately; remove only this modal route.
            final route = ModalRoute.of(sheetContext);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (route != null && route.isActive) {
                route.navigator?.removeRoute(route);
              }
            });
            return const SizedBox.shrink();
          }
          return CaptureConfirmSheet(
            entries: entries,
            currencySymbol: currencySymbol,
          );
        },
      ),
    );
  }

  @override
  State<CaptureConfirmSheet> createState() => _CaptureConfirmSheetState();
}

class _CaptureConfirmSheetState extends State<CaptureConfirmSheet> {
  late final Set<int> _selected = {
    for (var i = 0; i < widget.entries.length; i++)
      if (_writable(widget.entries[i])) i,
  };

  static bool _writable(CapturedEntry e) =>
      e.type != CaptureType.unknown && e.amount != null;

  /// Parser'ın DAHİLİ birim kodlarını gösterime çevirir.
  ///
  /// Neden burada: `quick_capture_parser` birimleri sabit Türkçe yazıyor
  /// (`saat`, `tl`, `adım`, `dk`, `adet`) ve bunlar 10 dilin hepsinde aynen
  /// basılıyordu — İngilizce arayüzde "7 saat" / "120 tl" görünüyordu, üstelik
  /// aynı kayıt Today ekranında "−$120" olarak gösteriliyordu. Parser'a
  /// dokunmuyoruz: depolama, z-report pipeline'ı ve mevcut testler o kodlara
  /// bağlı. Çeviri yalnız gösterim katmanında yapılıyor.
  ///
  /// Seçilen karşılıklar bilinçli olarak DİL-NÖTR: `h`, `min`, `ml`, `kcal`
  /// her dilde okunuyor, bu yüzden 10 ayrı l10n anahtarı eklemeye gerek kalmıyor.
  /// Para birimi kullanıcının ayarından geliyor ve Today ekranıyla aynı biçimde
  /// ÖNEK olarak yazılıyor.
  String _valueText(CapturedEntry e) {
    final n = _num(e.amount!);
    if (e.type == CaptureType.expense || e.type == CaptureType.income) {
      return '${widget.currencySymbol}$n';
    }
    final u = switch (e.unit) {
      'saat' => 'h',
      'dk' => 'min',
      'adet' => '×',
      'adım' => null, // satırdaki tip etiketi zaten "Adım/Steps" diyor
      null => null,
      final other => other, // ml, kcal, km, kg… zaten evrensel
    };
    return u == null ? n : '$n $u';
  }

  String _typeLabel(AppLocalizations l10n, CaptureType t) => switch (t) {
    CaptureType.expense => l10n.captureTypeExpense,
    CaptureType.income => l10n.captureTypeIncome,
    CaptureType.water => l10n.captureTypeWater,
    CaptureType.sleep => l10n.captureTypeSleep,
    CaptureType.caffeine => l10n.captureTypeCaffeine,
    CaptureType.workout => l10n.captureTypeWorkout,
    CaptureType.steps => l10n.captureTypeSteps,
    CaptureType.mood => l10n.captureTypeMood,
    CaptureType.unknown => l10n.captureSheetUnknownLabel,
  };

  IconData _typeIcon(CaptureType t) => switch (t) {
    CaptureType.expense => Icons.remove_circle_outline,
    CaptureType.income => Icons.add_circle_outline,
    CaptureType.water => Icons.water_drop_outlined,
    CaptureType.sleep => Icons.bedtime_outlined,
    CaptureType.caffeine => Icons.coffee_outlined,
    CaptureType.workout => Icons.fitness_center,
    CaptureType.steps => Icons.directions_walk,
    CaptureType.mood => Icons.sentiment_satisfied_outlined,
    CaptureType.unknown => Icons.help_outline,
  };

  /// Sayıyı gereksiz ondalıksız yazar (500.0 → 500; 7.5 → 7.5).
  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = _selected.length;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: LifePalette.of(context).line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          Text(l10n.captureSheetTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (var i = 0; i < widget.entries.length; i++)
                  _row(context, l10n, i),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: l10n.captureSheetApply(count),
              icon: Icons.check,
              onPressed: count == 0
                  ? null
                  : () => Navigator.of(context).pop(<CapturedEntry>[
                      for (final i in _selected) widget.entries[i],
                    ]),
            ),
          ),
          const SizedBox(height: LifeTokens.space2),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(
                l10n.captureSheetCancel,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, int i) {
    final e = widget.entries[i];
    final writable = _writable(e);
    final on = _selected.contains(i);

    final valueText = writable ? _valueText(e) : l10n.captureSheetUnknown;

    return InkWell(
      onTap: writable
          ? () => setState(() => on ? _selected.remove(i) : _selected.add(i))
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          children: [
            Icon(
              writable
                  ? (on ? Icons.check_circle : Icons.radio_button_unchecked)
                  : Icons.block,
              size: 20,
              color: writable
                  ? (on
                        ? LifePalette.of(context).accent
                        : LifePalette.of(context).inkTertiary)
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 12),
            Icon(
              _typeIcon(e.type),
              size: 18,
              color: writable
                  ? LifePalette.of(context).inkSecondary
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${_typeLabel(l10n, e.type)} · $valueText',
                          style: LifeType.h2(context).copyWith(
                            fontSize: 14,
                            color: writable
                                ? LifePalette.of(context).inkPrimary
                                : LifePalette.of(context).inkTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (writable && !e.confident) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: LifePalette.of(
                              context,
                            ).warning.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.captureSheetLowConfidence,
                            style: LifeType.caption(context).copyWith(
                              fontSize: 10,
                              color: LifePalette.of(context).warning,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '"${e.raw}"',
                    style: LifeType.caption(context).copyWith(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
