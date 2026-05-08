import 'package:get/get.dart';
import 'package:rizipt_receipt_app/services/storage/storage_keys.dart';
import 'package:rizipt_receipt_app/services/storage/storage_services.dart';

class RoleSelectionController extends GetxController {
  final RxString selectedRole = ''.obs;

  bool get isRoleSelected => selectedRole.value.isNotEmpty;

  // ✅ Single place that both selects visually AND saves to storage
  Future<void> selectRole(String title) async {
    selectedRole.value = title;

    // Map card title → storage value
    final roleValue = title == 'Personal Account' ? 'PERSONAL' : 'MERCHANT';

    LocalStorage.role = roleValue;
    await LocalStorage.setString(LocalStorageKeys.role, roleValue);

    print("Role selected and saved: ${LocalStorage.role}");
  }
}