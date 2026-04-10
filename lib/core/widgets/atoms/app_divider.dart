import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.height = 1,
    this.color,
    this.indent = 0,
    this.endIndent = 0,
    this.vertical = false,
  });

  final double height;
  final Color? color;
  final double indent;
  final double endIndent;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    if (vertical) {
      return Container(
        width: height,
        margin: EdgeInsets.symmetric(vertical: AppSpacing.xs),
        color: color ?? AppColors.border,
      );
    }
    return Divider(
      height: height,
      thickness: height,
      color: color ?? AppColors.border,
      indent: indent,
      endIndent: endIndent,
    );
  }
}
