import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Durum çubuğunun arkasına boyanan bir şerit (afiş) için çubuk biçimi:
/// saat, pil ve sinyal simgeleri şeridin renginde okunur kalsın.
/// Android simge parlaklığına, iOS çubuk parlaklığına bakar.
SystemUiOverlayStyle statusBarStyleOn(Color background) {
  final dark =
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
  return (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
      .copyWith(statusBarColor: Colors.transparent);
}

/// [child] üstte, durum çubuğunun arkasında duran bir şeritse onu sarar.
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
