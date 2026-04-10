import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../atoms/app_skeleton.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.itemCount = 3,
    this.itemHeight = 100,
  });

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, _) => AppSkeletonCard(height: itemHeight),
    );
  }
}
