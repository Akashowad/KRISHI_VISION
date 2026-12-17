import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_sizes.dart';

class CardWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? radius;
  final VoidCallback? onTap;
  final Color? color;

  const CardWidget({
    super.key,
    required this.child,
    this.padding,
    this.radius,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(AppSizes.space),
      decoration: BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: BorderRadius.circular(
          radius ?? AppSizes.cardRadius,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow, // safe shadow color
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        borderRadius: BorderRadius.circular(
          radius ?? AppSizes.cardRadius,
        ),
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }
}
