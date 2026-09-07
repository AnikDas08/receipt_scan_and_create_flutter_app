import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_doc_scanner/flutter_doc_scanner.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'details_screen.dart';

/// DocumentScannerScreen
///
/// Since [flutter_doc_scanner ^0.0.20] launches the native OS scanner UI
/// (ML Kit on Android / VisionKit on iOS) — there is no embeddable camera
/// widget. This screen acts as the launching pad:
///
///   1. Shows a styled UI matching the app design.
///   2. Immediately triggers the native scanner on load via [_launchScanner].
///   3. On result → navigates to [DocumentScannedDetailsScreen] (OCR).
///   4. On cancel  → pops back to [CameraScreen].
///
/// For the GALLERY path, [CameraScreen] calls [openGallery()] directly on
/// the controller and routes to [DocumentConfirmScreen] — this screen is
/// NOT involved in that path.
class DocumentScannerScreen extends StatefulWidget {
  const DocumentScannerScreen({super.key});

  @override
  State<DocumentScannerScreen> createState() =>
      _DocumentScannerScreenState();
}

class _DocumentScannerScreenState extends State<DocumentScannerScreen>
    with SingleTickerProviderStateMixin {
  // ── Animation for the pulsing scan ring ───────────────────────────────────
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  bool _isLaunching = false;
  bool _hasFired = false; // fire only once

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Launch after first frame so the screen paints before the native UI opens
    WidgetsBinding.instance.addPostFrameCallback((_) => _launchScanner());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Launch native scanner
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _launchScanner() async {
    if (_hasFired || !mounted) return;
    _hasFired = true;

    setState(() => _isLaunching = true);

    try {
      // getScannedDocumentAsImages returns:
      //   { 'images': List<String>, 'count': int }   ← new API key
      //   { 'Uri':   List<String>, 'Count': int }    ← legacy Android key
      final dynamic result = await FlutterDocScanner()
          .getScannedDocumentAsImages(page: 1);

      if (!mounted) return;
      setState(() => _isLaunching = false);

      if (result == null) {
        // User cancelled the native scanner
        Get.back();
        return;
      }

      final List<String> paths = _extractPaths(result);
      if (paths.isEmpty) {
        Get.back();
        return;
      }

      final File scannedFile = File(paths.first);

      // Native scanner already crop-confirmed — skip confirm screen
      Get.off(
        () => const ScannedDetailsScreen(),
        transition: Transition.fadeIn,
        arguments: {
          'receiptImageUrl': scannedFile.path,
        },
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _isLaunching = false);

      debugPrint('flutter_doc_scanner PlatformException: $e');

      if (e.code == 'CANCELLED' || e.code == 'cancelled') {
        Get.back();
        return;
      }

      _showError('Scanner Error', e.message ?? 'Could not open scanner.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLaunching = false);
      debugPrint('Unexpected scanner error: $e');
      _showError('Error', 'Something went wrong. Please try again.');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────
  List<String> _extractPaths(dynamic result) {
    if (result is Map) {
      for (final key in ['images', 'Uri', 'uri', 'Images']) {
        if (result.containsKey(key)) {
          final val = result[key];
          if (val is List) return val.whereType<String>().toList();
          if (val is String && val.isNotEmpty) return [val];
        }
      }
    }
    if (result is List) return result.whereType<String>().toList();
    if (result is String && result.isNotEmpty) return [result];
    return [];
  }

  void _showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
    Get.back();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UI
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Faux camera background ─────────────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0A0A0A),
                    Color(0xFF111B22),
                    Color(0xFF0A0A0A),
                  ],
                ),
              ),
            ),
          ),

          // ── Dark overlay with scan-window cutout ───────────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _ScanOverlayPainter(),
            ),
          ),

          // ── Pulsing corner-frame + content inside scan window ──────────
          Center(
            child: LayoutBuilder(builder: (context, constraints) {
              final scanW = constraints.maxWidth * 0.75;
              final scanH = constraints.maxHeight * 0.55;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: constraints.maxHeight * 0.225 - 40.h),

                  // Pulsing ring behind scan area
                  AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (_, child) => Transform.scale(
                      scale: _pulseAnim.value,
                      child: child,
                    ),
                    child: SizedBox(
                      width: scanW,
                      height: scanH,
                      child: CustomPaint(
                        painter: _CornerBracketPainter(
                          color: const Color(0xFF1A7CFF),
                          strokeWidth: 3,
                          cornerLength: 28,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Launching label
                  AnimatedOpacity(
                    opacity: _isLaunching ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white.withOpacity(0.85),
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'Opening scanner…',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (!_isLaunching)
                    Text(
                      'Align your receipt within the frame',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              );
            }),
          ),

          // ── Top bar ────────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding:
              EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Title
                  Text(
                    'Scan Receipt',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  // Placeholder to balance title
                  SizedBox(width: 40.w),
                ],
              ),
            ),
          ),

          // ── Bottom bar ─────────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 32.w, vertical: 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tips row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _tip(Icons.wb_sunny_outlined, 'Good lighting'),
                        SizedBox(width: 20.w),
                        _tip(Icons.crop_free_outlined, 'Fill the frame'),
                        SizedBox(width: 20.w),
                        _tip(Icons.motion_photos_off_outlined, 'Hold steady'),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    // Re-launch button (visible if scanner closed without result)
                    if (!_isLaunching)
                      GestureDetector(
                        onTap: () {
                          _hasFired = false;
                          _launchScanner();
                        },
                        child: Container(
                          width: 70.w,
                          height: 70.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00D2FB),
                            shape: BoxShape.circle,
                            border:
                            Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D2FB)
                                    .withOpacity(0.45),
                                blurRadius: 22,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      )
                    else
                    // Show spinner in place of capture button while launching
                      Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 3),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tip(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white54, size: 18),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            color: Colors.white54,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}

// ─── Dark overlay with transparent scan rectangle ─────────────────────────────
class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.58);

    final scanW = size.width * 0.75;
    final scanH = size.height * 0.55;
    final scanLeft = (size.width - scanW) / 2;
    final scanTop = (size.height - scanH) / 2;

    final scanRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(scanLeft, scanTop, scanW, scanH),
      const Radius.circular(4),
    );

    final fullPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = Path()..addRRect(scanRect);
    final combined =
    Path.combine(PathOperation.difference, fullPath, holePath);

    canvas.drawPath(combined, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Blue corner-bracket painter ─────────────────────────────────────────────
class _CornerBracketPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double cornerLength;

  const _CornerBracketPainter({
    required this.color,
    required this.strokeWidth,
    required this.cornerLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final l = 0.0;
    final t = 0.0;
    final r = size.width;
    final b = size.height;
    final len = cornerLength;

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
  bool shouldRepaint(covariant _CornerBracketPainter old) =>
      old.color != color ||
          old.strokeWidth != strokeWidth ||
          old.cornerLength != cornerLength;
}