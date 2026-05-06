import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import 'home_nav_controller.dart';
import '../../user/home/presentation/screen/user_home_screen.dart';
import '../../user/camera/presentation/screens/camera_screen.dart';

class HomeNavScreen extends StatelessWidget {
  HomeNavScreen({super.key});

  final List<Map<String, dynamic>> _navItems = [
    {"icon": Icons.home, "label": "Home"},
    {"icon": Icons.camera_alt, "label": "Camera"},
    {"icon": Icons.folder, "label": "File"},
    {"icon": Icons.person, "label": "Profile"},
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeNavController());

    return Obx(
      () => PopScope(
        canPop: controller.selectedIndex.value == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (controller.selectedIndex.value != 0) {
            controller.changeIndex(0);
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,

          /// -------------------------
          ///      BODY (Lazy Load)
          /// -------------------------
          body: _getBody(controller.selectedIndex.value),

          /// -------------------------
          /// BOTTOM NAVIGATION BAR
          /// -------------------------
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
              ),
              child: BottomNavigationBar(
                backgroundColor: Colors.white,
                type: BottomNavigationBarType.fixed,
                currentIndex: controller.selectedIndex.value,
                onTap: controller.changeIndex,
                selectedItemColor: AppColors.primaryColor,
                unselectedItemColor: const Color(0xffC3C3C3),
                selectedFontSize: 12.sp,
                unselectedFontSize: 12.sp,
                selectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryColor,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w400,
                  color: Color(0xffC3C3C3),
                ),
                items: List.generate(
                  _navItems.length,
                  (index) {
                    final item = _navItems[index];
                    final isSelected = controller.selectedIndex.value == index;

                    return BottomNavigationBarItem(
                      icon: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 6),
                        child: Icon(
                          item["icon"]!,
                          size: isSelected ? 26 : 24,
                          color: isSelected ? AppColors.primaryColor : const Color(0xffC3C3C3),
                        ),
                      ),
                      label: item["label"],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _getBody(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const CameraScreen();
      case 2:
        return Container(
          child: Center(
            child: Text(
              'File Tab',
              style: TextStyle(fontSize: 24),
            ),
          ),
        );
      case 3:
        return Container(
          child: Center(
            child: Text(
              'Profile Tab',
              style: TextStyle(fontSize: 24),
            ),
          ),
        );
      default:
        return Container(
          child: Center(
            child: Text(
              'Tab ${index + 1}',
              style: TextStyle(fontSize: 24),
            ),
          ),
        );
    }
  }
}
