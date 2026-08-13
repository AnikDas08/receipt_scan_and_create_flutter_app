import 'package:flutter/material.dart';
import '../../../../config/route/app_routes.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../component/image/common_image.dart';
import '../../../services/storage/storage_services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Wait for splash display AND storage to both be ready
    await Future.wait([
      Future.delayed(const Duration(seconds: 3)),
      LocalStorage.getAllPrefData(), // ✅ ensure storage is loaded before checking role
    ]);

    print("Role:================= ${LocalStorage.role}");
    print("Token:================ ${LocalStorage.token}");

    if (LocalStorage.token.isNotEmpty) {
      Get.offAllNamed(AppRoutes.homeNav);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Expanded(
              child: Center(
                child: CommonImage(
                  imageSrc: AppImages.logo,
                  height: 126,
                  width: 126,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: CommonImage(
                imageSrc: AppImages.riziptImage,
                width: 134,
                height: 35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}