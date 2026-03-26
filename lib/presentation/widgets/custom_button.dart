import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

enum ButtonVariant { primary, secondary, outline }

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final ButtonVariant variant;
  final double? width;
  final double? height;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
    this.width,
    this.height,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = isLoading || onPressed == null;

    switch (variant) {
      case ButtonVariant.primary:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? AppDimensions.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: isDisabled ? null : onPressed,
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : (icon != null ? Icon(icon) : const SizedBox.shrink()),
            label: Text(label),
          ),
        );
      case ButtonVariant.secondary:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? AppDimensions.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: isDisabled ? null : onPressed,
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.secondary),
                    ),
                  )
                : (icon != null ? Icon(icon) : const SizedBox.shrink()),
            label: Text(label),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
            ),
          ),
        );
      case ButtonVariant.outline:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? AppDimensions.buttonHeight,
          child: OutlinedButton.icon(
            onPressed: isDisabled ? null : onPressed,
            icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
            label: Text(label),
          ),
        );
    }
  }
}
