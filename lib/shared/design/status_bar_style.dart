import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Durum çubuğunun arkasında [background] rengi varken çubuk biçimi: saat,
/// pil ve sinyal simgeleri o renkte okunur kalsın. Android simge
/// parlaklığına, iOS çubuk parlaklığına bakar. Yalnız durum çubuğu alanları
/// dolu: gezinme çubuğuna dokunulmaz (boş alan değiştirilmez).
SystemUiOverlayStyle statusBarStyleOn(Color background) {
  final dark =
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
  );
}

/// [child] durum çubuğunun arkasında duran bir yüzeyse (üst şerit ya da
/// kabuğun zemini) çubuk biçimini onun rengine göre verir. İç içe olanlardan
/// durum çubuğunun altındaki noktayı kaplayan en içteki geçerlidir; bu yüzden
/// kabuk zemini bir şerit kapanınca biçimi geri alır (yoksa son biçim kalır).
class StatusBarStripRegion extends StatelessWidget {
  const StatusBarStripRegion({
    super.key,
    required this.background,
    required this.child,
  });

  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: statusBarStyleOn(background),
    child: child,
  );
}
