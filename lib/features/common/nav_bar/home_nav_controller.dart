import 'package:get/get.dart';

class HomeNavController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _handleInitialIndex();
  }

  void _handleInitialIndex() {
    // Check if arguments are passed during navigation
    final args = Get.arguments;

    if (args != null && args is Map && args.containsKey('index')) {
      final index = args['index'];
      if (index is int && index >= 0) {
        selectedIndex.value = index;
      }
    }
  }

  void changeIndex(int index) {
    if (index == selectedIndex.value) return;



    selectedIndex.value = index;
  }

  // Method to reset to home tab
  void resetToHome() {
    selectedIndex.value = 0;
  }
}