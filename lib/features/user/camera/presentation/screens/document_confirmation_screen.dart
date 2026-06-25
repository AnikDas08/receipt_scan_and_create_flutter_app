import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'details_screen.dart';

/// Shown for BOTH camera and gallery paths.
///
/// Displays the picked/captured image so the user can review it.
///   • Retake  → Get.back() to CameraScreen
///   • Confirm → Get.off() to ScannedDetailsScreen (replaces this screen)
class DocumentConfirmScreen extends StatelessWidget {
  final File imageFile;

  const DocumentConfirmScreen({super.key, required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD8EBF5),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),

            // ── Receipt image + blue corner frame ──────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: Image.file(
                        imageFile,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: 400.h,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CornerFramePainter(),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── Action buttons ─────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 32.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Retake — go back to CameraScreen
                  _CircleButton(
                    color: Colors.white,
                    shadowColor: Colors.black.withOpacity(0.12),
                    onTap: () => Get.back(),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.black54,
                      size: 28,
                    ),
                  ),

                  SizedBox(width: 40.w),

                  // ✅ Confirm — Get.off() replaces this screen with details
                  // so the back stack is: CameraScreen → ScannedDetailsScreen
                  _CircleButton(
                    color: const Color(0xFF00D2FB),
                    shadowColor: const Color(0xFF00D2FB).withOpacity(0.40),
                    spreadRadius: 2,
                    onTap: () {
                      Get.off(
                            () => const ScannedDetailsScreen(),
                        transition: Transition.fadeIn,
                        arguments: {
                          'receiptImageUrl': imageFile.path,
                        },
                      );
                    },
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable circular button ─────────────────────────────────────────────────
class _CircleButton extends StatelessWidget {
  final Color color;
  final Color shadowColor;
  final double spreadRadius;
  final VoidCallback onTap;
  final Widget child;

  const _CircleButton({
    required this.color,
    required this.shadowColor,
    required this.onTap,
    required this.child,
    this.spreadRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60.w,
        height: 60.h,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 14,
              spreadRadius: spreadRadius,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ─── Blue corner-bracket painter ──────────────────────────────────────────────
class _CornerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A7CFF)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const double len = 32.0;
    final double l = 0.0;
    final double t = 0.0;
    final double r = size.width;
    final double b = size.height;

    // Top-left
    canvas.drawLine(Offset(l, t + len), Offset(l, t), paint);
    canvas.drawLine(Offset(l, t), Offset(l + len, t), paint);
    // Top-right
    canvas.drawLine(Offset(r - len, t), Offset(r, t), paint);
    canvas.drawLine(Offset(r, t), Offset(r, t + len), paint);
    // Bottom-left
    canvas.drawLine(Offset(l, b - len), Offset(l, b), paint);
    canvas.drawLine(Offset(l, b), Offset(l + len, b), paint);
    // Bottom-right
    canvas.drawLine(Offset(r - len, b), Offset(r, b), paint);
    canvas.drawLine(Offset(r, b), Offset(r, b - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}