import 'package:get/get.dart';

class RoleSelectionController extends GetxController {
  final RxString selectedRole = ''.obs;

  final List<String> roles = ['Personal Account', 'Merchant Account'];

  void selectRole(String role) {
    if (selectedRole.value == role) {
      selectedRole.value = ''; // Deselect if already selected
    } else {
      selectedRole.value = role; // Select new role
    }
  }

  bool get isRoleSelected => selectedRole.isNotEmpty;

}
