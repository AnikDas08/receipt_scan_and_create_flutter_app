import 'package:flutter/material.dart';

import '../../utils/constants/app_colors.dart';
import '../other_widgets/common_loader.dart';
import '../text/common_text.dart';

class CommonButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String titleText;
  final Color titleColor;
  final Color buttonColor;
  final Color? borderColor;
  final double borderWidth;
  final Color? backgroundColor;
  final double titleSize;
  final FontWeight titleWeight;
  final double buttonRadius;
  final double buttonHeight;
  final double buttonWidth;
  final bool isLoading;
  final bool isGradient;
  final List<Color>? gradientColors;

  const CommonButton({
    this.onTap,
    required this.titleText,
    this.titleColor = AppColors.white,
    this.buttonColor = AppColors.primaryColor,
    this.titleSize = 16,
    this.buttonRadius = 16,
    this.titleWeight = FontWeight.w600,
    this.buttonHeight = 56,
    this.borderWidth = 1,
    this.isLoading = false,
    this.buttonWidth = double.infinity,
    this.borderColor = AppColors.primaryColor,
    this.backgroundColor,
    this.isGradient = false,
    this.gradientColors,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return _buildElevatedButton();
  }

  Widget _buildElevatedButton() {
    final effectiveRadius = isGradient ? 100.0 : buttonRadius;
    
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isGradient ? null : (backgroundColor ?? buttonColor),
        side: borderColor != null 
            ? BorderSide(color: borderColor!, width: borderWidth)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(effectiveRadius),
        ),
        padding: EdgeInsets.zero,
      ),
      child: Container(
        width: buttonWidth,
        height: buttonHeight,
        decoration: isGradient && gradientColors != null
            ? BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors!,
                ),
                borderRadius: BorderRadius.circular(effectiveRadius),
              )
            : null,
        child: Center(
          child: isLoading ? _buildLoader() : _buildText(),
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return CommonLoader(size: buttonHeight - 12);
  }

  Widget _buildText() {
    return CommonText(
      text: titleText,
      fontSize: titleSize,
      color: titleColor,
      fontWeight: titleWeight,
    );
  }
}
