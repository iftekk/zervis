import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ZervisCard extends StatelessWidget {
  final Widget child;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  const ZervisCard({
    super.key,
    required this.child,
    this.height,
    this.width,
    this.padding,
    this.borderRadius = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.cardBorder,
          width: 1,
        ),
      ),
      padding: padding ?? const EdgeInsets.all(20.0),
      child: child,
    );
  }
}
