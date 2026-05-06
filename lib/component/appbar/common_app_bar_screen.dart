import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../text/common_text.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? titleColor;
  final Color? buttonColor;
  final Color? backgroundColor;
  final bool centerTitle;
  final List<Widget>? actions;
  final VoidCallback? onBackTap;
  final bool showBack;

  const CommonAppBar({
    super.key,
    required this.title,
    this.fontSize = 20,
    this.fontWeight = FontWeight.w600,
    this.titleColor = AppColors.titleColor,
    this.buttonColor = AppColors.primaryColor,
    this.backgroundColor = Colors.transparent,
    this.centerTitle = true,
    this.actions,
    this.onBackTap,
    this.showBack = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,   // ✅ fixes the shadow/color when scrolled
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      titleSpacing: 0,             // ✅ removes default title left padding
      leading: showBack
          ? Padding(
        padding: const EdgeInsets.only(left: 16),
        child: GestureDetector(
          onTap: onBackTap ??
                  () {
                if (Navigator.canPop(context)) Get.back();
              },
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: buttonColor!,
                width: 1,
              ),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: buttonColor,
              size: 18,
            ),
          ),
        ),
      )
          : null,
      title: Padding(
        padding: EdgeInsets.only(right: showBack ? 0 : 16),
        child: CommonText(
          text: title,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: titleColor ?? Colors.black,
          textAlign: TextAlign.center,
        ),
      ),
      actions: actions,
    );
  }
}