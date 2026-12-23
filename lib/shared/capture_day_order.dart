import 'package:flutter/widgets.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayFirst;

/// L2-059: sayısal kısa tarihte ("03/04") gün mü ay mı önce? Arayüz dili ve
/// yer (uygulamanın ülkesi, yoksa cihazınki) [captureDayFirst] kuralına
/// verilir. null: bilinmiyor, iki okuması olan tarih sorulur.
bool? captureDayFirstOf(BuildContext context) => captureDayFirst(
  languageCode: Localizations.localeOf(context).languageCode,
  countryCode: captureCountryOf(context),
);

/// Kaydın yeri: uygulama dilinin ülkesi, yoksa cihazınki (L2-060: Çincede
/// gün sırası, Hong Kong ve Makao gün önce).
String? captureCountryOf(BuildContext context) =>
    Localizations.localeOf(context).countryCode ??
    View.maybeOf(context)?.platformDispatcher.locale.countryCode;
