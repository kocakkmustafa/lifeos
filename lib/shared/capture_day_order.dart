import 'package:flutter/widgets.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayFirst;

/// L2-059: sayısal kısa tarihte ("03/04") gün mü ay mı önce? Arayüz dili ve
/// yer (uygulamanın ülkesi, yoksa cihazınki) [captureDayFirst] kuralına
/// verilir. null: bilinmiyor, iki okuması olan tarih sorulur.
bool? captureDayFirstOf(BuildContext context) {
  final app = Localizations.localeOf(context);
  final country =
      app.countryCode ??
      View.maybeOf(context)?.platformDispatcher.locale.countryCode;
  return captureDayFirst(languageCode: app.languageCode, countryCode: country);
}
