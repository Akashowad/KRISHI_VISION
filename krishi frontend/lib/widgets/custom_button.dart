import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_sizes.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String title;
  final IconData? icon;
  final bool isPrimary;
  final double? width;
  final double? height;
  final TextStyle? style;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.icon,
    this.isPrimary = true,
    this.width,
    this.height,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppSizes.buttonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor:
              isPrimary ? AppColors.buttonPrimary : AppColors.buttonSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: AppColors.primary),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: AppSizes.iconM,
                color: isPrimary ? AppColors.textWhite : AppColors.primary,
              ),
              const SizedBox(width: AppSizes.spaceS),
            ],
            Text(
              title,
              style: style ??
                  TextStyle(
                    color: isPrimary ? AppColors.textWhite : AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
