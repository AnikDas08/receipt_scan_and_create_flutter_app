import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'common_image.dart';

class FullScreenImageViewer extends StatelessWidget {
  final String? imageSrc;
  final File? imageFile;
  final String defaultImage;

  const FullScreenImageViewer({
    super.key,
    this.imageSrc,
    this.imageFile,
    this.defaultImage = 'assets/images/profile.png',
  });

  static void open({
    String? imageSrc,
    File? imageFile,
    String defaultImage = 'assets/images/profile.png',
  }) {
    Get.to(
      () => FullScreenImageViewer(
        imageSrc: imageSrc,
        imageFile: imageFile,
        defaultImage: defaultImage,
      ),
      transition: Transition.fadeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Zoomable image container
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: imageFile != null
                  ? Image.file(imageFile!, fit: BoxFit.contain)
                  : CommonImage(
                      imageSrc: (imageSrc != null && imageSrc!.isNotEmpty)
                          ? imageSrc!
                          : defaultImage,
                      defaultImage: defaultImage,
                      fill: BoxFit.contain,
                    ),
            ),
          ),

          // Close button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
