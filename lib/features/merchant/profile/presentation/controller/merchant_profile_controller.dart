import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../config/route/app_routes.dart';
import '../../../../../services/api/api_response_model.dart';
import '../../../../../services/api/api_service.dart';
import '../../../../../utils/app_snackbar.dart';

class MerchantProfileController extends GetxController {
  final RxString firstName = ''.obs;
  final RxString lastName = ''.obs;
  final RxString name = ''.obs;
  final RxString email = ''.obs;
  final RxString userImageUrl = ''.obs;
  final RxBool notificationEnabled = true.obs;
  final Rx<File?> profileImage = Rx<File?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isUpdatingImage = false.obs;
  final RxBool isUpdatingName = false.obs;

  final ImagePicker _picker = ImagePicker();

  Future<void> fetchMerchantProfile() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiEndPoint.userProfile);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? response.data['data']
            : {};
        firstName.value = data['firstName']?.toString() ?? '';
        lastName.value = data['lastName']?.toString() ?? '';
        final fullName = '${firstName.value} ${lastName.value}'.trim();
        if (fullName.isNotEmpty) {
          name.value = fullName;
        }
        email.value = data['email']?.toString() ?? '';
        if (data.containsKey('isNotificationEnabled')) {
          notificationEnabled.value = data['isNotificationEnabled'] == true;
        }

        // Use merchant logo from roleRef as the profile picture
        String logoUrl = '';
        if (data['roleRef'] is Map && data['roleRef']['logo'] != null) {
          logoUrl = data['roleRef']['logo']?.toString() ?? '';
        }
        if (logoUrl.isEmpty && data['image'] != null) {
          logoUrl = data['image']?.toString() ?? '';
        }
        if (logoUrl.isNotEmpty) {
          userImageUrl.value = logoUrl;
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchMerchantProfile error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Toggle notification & PATCH profile ────────────────────────────────────
  Future<void> toggleNotification(bool value) async {
    final bool previousValue = notificationEnabled.value;
    notificationEnabled.value = value;

    try {
      final response = await ApiService.patch(
        ApiEndPoint.userProfile,
        body: {'isNotificationEnabled': value},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(
          title: 'Success',
          message: 'Notification setting updated successfully!',
        );
      } else {
        notificationEnabled.value = previousValue;
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to update notification setting.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ toggleNotification error: $e');
      debugPrintStack(stackTrace: s);
      notificationEnabled.value = previousValue;
      AppSnackbar.error(title: 'Error', message: e.toString());
    }
  }

  // ── Open gallery, upload file, and PATCH merchant logo ─────────────────────
  Future<void> onEditProfileImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    try {
      isUpdatingImage.value = true;

      // 1. Upload file to media-uploads/upload API
      final uploadResponse = await ApiService.multipart(
        ApiEndPoint.uploadMedia,
        imageName: 'image',
        imagePath: picked.path,
      );

      if (uploadResponse.statusCode == 200 ||
          uploadResponse.statusCode == 201) {
        final Map<String, dynamic> body = uploadResponse.data is Map
            ? uploadResponse.data
            : {};
        final Map<String, dynamic> data = body['data'] is Map
            ? body['data']
            : {};
        final List<dynamic> images = data['images'] is List
            ? data['images']
            : [];

        if (images.isNotEmpty) {
          final String uploadedUrl = images.first.toString();

          // 2. PATCH merchant profile logo and user profile image
          final patchResponse = await ApiService.patch(
            ApiEndPoint.merchantProfile,
            body: {'logo': uploadedUrl},
          );

          await ApiService.patch(
            ApiEndPoint.userProfile,
            body: {'image': uploadedUrl},
          );

          if (patchResponse.statusCode == 200 ||
              patchResponse.statusCode == 201) {
            userImageUrl.value = uploadedUrl;
            profileImage.value = null; // Clear local file fallback

            AppSnackbar.success(
              title: 'Success',
              message: 'Profile picture updated successfully!',
            );
          } else {
            userImageUrl.value = uploadedUrl;
            profileImage.value = null;

            AppSnackbar.success(
              title: 'Success',
              message: 'Profile picture updated successfully!',
            );
          }
        } else {
          AppSnackbar.error(
            title: 'Error',
            message: 'Failed to obtain uploaded logo URL.',
          );
        }
      } else {
        AppSnackbar.error(title: 'Error', message: uploadResponse.message);
      }
    } catch (e, s) {
      debugPrint('❌ onEditProfileImage error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isUpdatingImage.value = false;
    }
  }

  // ── Show edit name dialog & PATCH name ─────────────────────────────────────
  void onEditProfile(BuildContext context) {
    final TextEditingController firstNameController = TextEditingController(
      text: firstName.value,
    );
    final TextEditingController lastNameController = TextEditingController(
      text: lastName.value,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Name',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF101828),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstNameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'First Name',
                hintStyle: const TextStyle(color: Color(0xFF98A2B3)),
                filled: true,
                fillColor: const Color(0xFFF2F6FB),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF0094DA),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: lastNameController,
              decoration: InputDecoration(
                hintText: 'Last Name',
                hintStyle: const TextStyle(color: Color(0xFF98A2B3)),
                filled: true,
                fillColor: const Color(0xFFF2F6FB),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF0094DA),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0094DA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (isUpdatingName.value) return;
                  updateProfileName(
                    firstNameController.text,
                    lastNameController.text,
                    ctx,
                  );
                },
                child: Obx(
                  () => isUpdatingName.value
                      ? Center(
                          child: Platform.isIOS
                              ? const CupertinoActivityIndicator(
                                  color: Colors.white,
                                )
                              : const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                        )
                      : const Text(
                          'Update',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> updateProfileName(
    String newFirstName,
    String newLastName,
    BuildContext ctx,
  ) async {
    final first = newFirstName.trim();
    final last = newLastName.trim();

    if (first.isEmpty && last.isEmpty) return;

    try {
      isUpdatingName.value = true;

      final response = await ApiService.patch(
        ApiEndPoint.userProfile,
        body: {'firstName': first, 'lastName': last},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        firstName.value = first;
        lastName.value = last;
        final fullName = '$first $last'.trim();
        name.value = fullName;

        if (ctx.mounted) {
          Navigator.of(ctx).pop();
        }

        AppSnackbar.success(
          title: 'Success',
          message: 'Name updated successfully!',
        );
      } else {
        AppSnackbar.error(title: 'Error', message: response.message);
      }
    } catch (e, s) {
      debugPrint('❌ updateProfileName error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isUpdatingName.value = false;
    }
  }

  Future<bool> saveProfile({
    required String first,
    required String last,
    File? imageFile,
  }) async {
    final trimmedFirst = first.trim();
    final trimmedLast = last.trim();

    if (trimmedFirst.isEmpty && trimmedLast.isEmpty) {
      AppSnackbar.error(
        title: 'Error',
        message: 'First name and last name cannot both be empty.',
      );
      return false;
    }

    try {
      isUpdatingName.value = true;

      ApiResponseModel response;

      if (imageFile != null) {
        // When updating image (and name), use multipartImage with FormData
        debugPrint(
            '🚀 Updating merchant profile with image and name using multipartImage (FormData)...');
        response = await ApiService.multipartImage(
          ApiEndPoint.userProfile,
          method: "PATCH",
          body: {
            'firstName': trimmedFirst,
            'lastName': trimmedLast,
          },
          files: [
            {
              'name': 'image',
              'image': imageFile.path,
            },
          ],
        );

        // Fallback in case backend expects uploadMedia first
        if (!response.isSuccess) {
          debugPrint(
              '⚠️ Direct multipart on userProfile failed (${response.statusCode}), trying uploadMedia...');
          final uploadResponse = await ApiService.multipartImage(
            ApiEndPoint.uploadMedia,
            files: [
              {
                'name': 'image',
                'image': imageFile.path,
              },
            ],
          );

          if (uploadResponse.isSuccess) {
            final Map<String, dynamic> body =
                uploadResponse.data is Map ? uploadResponse.data : {};
            final Map<String, dynamic> data =
                body['data'] is Map ? body['data'] : {};
            final List<dynamic> images =
                data['images'] is List ? data['images'] : [];
            if (images.isNotEmpty) {
              final uploadedImageUrl = images.first.toString();
              debugPrint('✅ Image uploaded via uploadMedia: $uploadedImageUrl');
              response = await ApiService.patch(
                ApiEndPoint.userProfile,
                body: {
                  'firstName': trimmedFirst,
                  'lastName': trimmedLast,
                  'image': uploadedImageUrl,
                },
              );
              // Also sync merchant logo
              await ApiService.patch(
                ApiEndPoint.merchantProfile,
                body: {'logo': uploadedImageUrl},
              );
            }
          }
        } else {
          // If direct multipart succeeded, also sync merchant logo if image returned
          final Map<String, dynamic> data =
              response.data is Map && response.data['data'] is Map
                  ? response.data['data']
                  : (response.data is Map ? response.data : {});
          final String? resImage = data['image']?.toString();
          if (resImage != null && resImage.isNotEmpty) {
            await ApiService.patch(
              ApiEndPoint.merchantProfile,
              body: {'logo': resImage},
            );
          }
        }
      } else {
        // When only changing name, use general PATCH with JSON body (NO FormData)
        debugPrint('🚀 Updating merchant name only using general PATCH (JSON)...');
        response = await ApiService.patch(
          ApiEndPoint.userProfile,
          body: {
            'firstName': trimmedFirst,
            'lastName': trimmedLast,
          },
        );
      }

      if (response.isSuccess) {
        firstName.value = trimmedFirst;
        lastName.value = trimmedLast;
        final fullName = '$trimmedFirst $trimmedLast'.trim();
        name.value = fullName;

        if (imageFile != null) {
          profileImage.value = imageFile;
        }

        final Map<String, dynamic> data =
            response.data is Map && response.data['data'] is Map
                ? response.data['data']
                : (response.data is Map ? response.data : {});
        final String? resImage = data['image']?.toString();
        if (resImage != null && resImage.isNotEmpty) {
          userImageUrl.value = resImage;
          profileImage.value = null;
        }

        await fetchMerchantProfile();
        return true;
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to update profile.',
        );
        return false;
      }
    } catch (e, s) {
      debugPrint('❌ saveProfile error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
      return false;
    } finally {
      isUpdatingName.value = false;
    }
  }

  void onChangePassword() {
    Get.toNamed(AppRoutes.changePassword);
  }

  void onFAQs() {}

  void onAboutUs() {}

  void onLogout() {}

  void onDeleteAccount() {}

  @override
  void onInit() {
    super.onInit();
    fetchMerchantProfile();
  }
}