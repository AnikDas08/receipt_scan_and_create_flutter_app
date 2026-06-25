import 'package:flutter/material.dart';
import 'common_app_bar_screen.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool hideBack;

  const CommonAppBar({
    super.key,
    required this.title,
    this.hideBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      title: title,
      showBack: !hideBack,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
