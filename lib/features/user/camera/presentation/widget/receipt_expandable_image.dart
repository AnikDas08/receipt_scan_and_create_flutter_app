import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Custom widget that displays the receipt image with a "Tap to expand" overlay
/// and opens a full-screen InteractiveViewer with pinch-to-zoom on tap.
class ReceiptExpandableImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;

  const ReceiptExpandableImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.circular(16.r);

    return Center(
      child: GestureDetector(
        onTap: () => _openFullScreen(context),
        child: Container(
          width: width ?? double.infinity,
          height: height ?? 200.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: effectiveRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Receipt Image
              ClipRRect(
                borderRadius: effectiveRadius,
                child: _buildImageWidget(imageUrl),
              ),

              // "Tap to expand" badge on bottom-right
              Positioned(
                right: 12.w,
                bottom: 12.h,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 14.sp,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'Tap to expand',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    if (imageUrl.isEmpty) return;
    Get.to(
      () => FullScreenReceiptImageViewer(imageUrl: imageUrl),
      transition: Transition.fadeIn,
      fullscreenDialog: true,
    );
  }

  Widget _buildImageWidget(String url) {
    if (url.isEmpty) {
      return _buildPlaceholder();
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded /
                      progress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              color: const Color(0xFF008DFE),
            ),
          );
        },
      );
    }
    // Local file path
    final file = File(url);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_outlined, size: 40.sp, color: Colors.grey.shade400),
            SizedBox(height: 6.h),
            Text(
              'No image available',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full screen viewer with InteractiveViewer (pinch-to-zoom and pan)
class FullScreenReceiptImageViewer extends StatelessWidget {
  final String imageUrl;

  const FullScreenReceiptImageViewer({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Pinch to zoom image
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.5,
              clipBehavior: Clip.none,
              child: _buildZoomableImage(imageUrl),
            ),
          ),

          // Top close button
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  Text(
                    'Receipt Preview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 40.r), // Balance row
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomableImage(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Text(
            'Failed to load image',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    final file = File(url);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Text(
            'Failed to load image',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    return const Center(
      child: Text(
        'Image not found',
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}
