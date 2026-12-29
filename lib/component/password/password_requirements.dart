import 'package:flutter/material.dart';

import '../../utils/constants/app_colors.dart';
import '../../utils/helpers/validation.dart';
import '../text/common_text.dart';

/// Live password checklist shown under a "new password" field.
///
/// Listens to [controller] directly, so it rebuilds on every keystroke
/// without needing any GetX update() calls. Each rule turns into a green
/// check once it is met, and a strength bar shows Weak / Medium / Strong.
class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({
    super.key,
    required this.controller,
    this.top = 10,
  });

  final TextEditingController controller;
  final double top;

  static const Color _metColor = Color(0xFF16A34A);
  static const Color _unmetColor = AppColors.secondaryText;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final password = value.text;
        final metCount = PasswordRules.metCount(password);
        final total = PasswordRules.all.length;

        return Padding(
          padding: EdgeInsets.only(top: top),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (password.isNotEmpty) ...[
                _StrengthBar(metCount: metCount, total: total),
                const SizedBox(height: 10),
              ],
              for (final rule in PasswordRules.all)
                _RuleRow(label: rule.label, isMet: rule.isMet(password)),
            ],
          ),
        );
      },
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.label, required this.isMet});

  final String label;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    final color =
        isMet ? PasswordRequirements._metColor : PasswordRequirements._unmetColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isMet ? Icons.check_circle_rounded : Icons.circle_outlined,
              key: ValueKey(isMet),
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              text: label,
              fontSize: 12,
              fontWeight: isMet ? FontWeight.w500 : FontWeight.w400,
              color: color,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}

class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.metCount, required this.total});

  final int metCount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    if (metCount == total) {
      label = 'Strong';
      color = PasswordRequirements._metColor;
    } else if (metCount >= 3) {
      label = 'Medium';
      color = const Color(0xFFF59E0B);
    } else {
      label = 'Weak';
      color = const Color(0xFFDC2626);
    }

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: metCount / total),
              duration: const Duration(milliseconds: 250),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                backgroundColor: const Color(0xFFE5E7EB),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        AppText(
          text: label,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ],
    );
  }
}
