import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Pozitif-an store review istemi (Faz 1.7).
///
/// Politika-uyumlu kullanım:
///  - Ön-soru YOK ("uygulamayı beğendin mi?" pre-qualifying Play'de ihlal),
///    buton-tetiklemeli akış YOK — yalnız kazanım anlarında sistem API'sine
///    istek bırakılır; göstermek tamamen OS'in kararıdır (iOS 365 günde 3
///    gösterimi kendisi sınırlar, Play kotası gizlidir).
///  - Kendi guard'larımız: en erken [_minActiveDays] FARKLI aktif günden
///    sonra (ilk açılışta asla), istekler arası [_cooldownDays] gün,
///    ömür boyu en fazla [_maxLifetimeRequests] istek.
///
/// Tetikleyiciler: rutin tamamlama (günlük pozitif an) ve program
/// mezuniyeti gibi kilometre taşları (`milestone: true` gün eşiğini
/// beklemez — guard'lar yine geçerli).
class ReviewPromptService {
  ReviewPromptService({InAppReview? review})
    : _review = review ?? InAppReview.instance;

  final InAppReview _review;
  final _log = Logger('ReviewPromptService');

  static const String _kDaysKey = 'reviewActiveDays'; // List<yyyy-MM-dd>
  static const String _kLastAtKey = 'reviewLastPromptAt'; // ISO-8601
  static const String _kCountKey = 'reviewPromptCount';

  static const int _minActiveDays = 7;
  static const int _cooldownDays = 90;
  static const int _maxLifetimeRequests = 3;

  /// Günlük pozitif an (ör. rutin tamamlama) → aktif günü kaydet; eşik
  /// aşıldıysa sistemden review iste. Hata asla yüzeye çıkmaz — kutlama
  /// akışını bloklamak bu özelliğin amacını bozar.
  Future<void> recordPositiveMoment({bool milestone = false}) async {
    try {
      final meta = PersonalMetaBox.read();
      final days =
          ((meta[_kDaysKey] as List?)?.cast<String>() ?? const <String>[])
              .toSet();
      days.add(DateTime.now().toIso8601String().substring(0, 10));
      final sortedDays = days.toList()..sort();
      final updated = {...meta, _kDaysKey: sortedDays};
      // Yalnız bu servisin anahtarı yazılır: kutudaki başka kişisel
      // anahtarlar (hatırlatma, su hedefi…) eski anlık görüntüyle ezilmez.
      await PersonalMetaBox.write({_kDaysKey: sortedDays});

      if (milestone || days.length >= _minActiveDays) {
        await _maybeRequest(updated);
      }
    } catch (e) {
      _log.fine('recordPositiveMoment skipped: $e');
    }
  }

  Future<void> _maybeRequest(Map<String, dynamic> meta) async {
    final count = meta[_kCountKey] as int? ?? 0;
    if (count >= _maxLifetimeRequests) return;

    final lastStr = meta[_kLastAtKey] as String?;
    if (lastStr != null) {
      final last = DateTime.tryParse(lastStr);
      if (last != null &&
          DateTime.now().difference(last).inDays < _cooldownDays) {
        return;
      }
    }

    if (!await _review.isAvailable()) return;
    await _review.requestReview();
    // İstek beklerken başka yazımlar olmuş olabilir: anlık görüntü yayılmaz.
    await PersonalMetaBox.write({
      _kLastAtKey: DateTime.now().toIso8601String(),
      _kCountKey: count + 1,
    });
    _log.info('review requested (#${count + 1})');
  }
}

final reviewPromptServiceProvider = Provider<ReviewPromptService>((ref) {
  return ReviewPromptService();
});
