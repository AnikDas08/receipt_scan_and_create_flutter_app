import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:rizipt_receipt_app/features/common/auth/sign%20up/presentation/entity/sign_up_entity.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../config/route/app_routes.dart';
import '../../../../../../services/api/api_client.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../services/storage/storage_keys.dart';
import '../../../../../../services/storage/storage_services.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../../../../../../utils/helpers/other_helper.dart';

import '../screen/business_setup_screen.dart';

class SignUpController extends GetxController with WidgetsBindingObserver {
  static SignUpController get instance => Get.find<SignUpController>();

  bool isLoading = false;
  bool isLoadingVerify = false;
  bool termsAccepted = false;
  String selectRole = 'User';
  String countryCode = '';
  String? image;
  String signUpToken = '';
  Timer? _timer;
  int _seconds = 0;

  final locationController = TextEditingController();
  final passwordController = TextEditingController();

  double? latitude;
  double? longitude;
  bool isFetchingLocation = false;

  SignUpEntity signUpEntity = SignUpEntity();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    fetchDeviceLocation();
  }

  @override
  void onReady() {
    super.onReady();
    fetchDeviceLocation();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      fetchDeviceLocation();
    }
  }

  /// Request location permission & fetch device coordinates and address
  Future<void> fetchDeviceLocation({bool isManualClick = false}) async {
    try {
      isFetchingLocation = true;
      update();

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (isManualClick) {
          await Geolocator.openLocationSettings();
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (isManualClick) {
          await Geolocator.openAppSettings();
        }
        return;
      }

      // 1. Try last known position first for instant response
      Position? position = await Geolocator.getLastKnownPosition();

      // 2. If no cached position, request current position with medium accuracy & 5s timeout
      position ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );

      latitude = position.latitude;
      longitude = position.longitude;

      // 3. Immediately populate location text so input field is never left empty
      String defaultText =
          "Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}";
      locationController.text = defaultText;
      signUpEntity.location = defaultText;
      update();

      // 4. Try reverse geocoding to human-readable address with 5s timeout
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 5));

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          List<String> addressParts = [];
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          }
          if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }

          String fullAddress = addressParts.join(", ");
          if (fullAddress.trim().isNotEmpty) {
            locationController.text = fullAddress;
            signUpEntity.location = fullAddress;
          }
        }
      } catch (_) {
        // Keeps the default coordinates text already set above
      }
    } catch (e) {
      print("Location fetch exception: $e");
    } finally {
      isFetchingLocation = false;
      update();
    }
  }

  /// Get formatted timer text (mm:ss)
  String get time {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Change selected country
  void onCountryChange(Country value) {
    countryCode = value.dialCode;
  }

  /// Change role
  void setSelectedRole(String value) {
    selectRole = value;
    update();
  }

  /// Toggle terms accepted
  void toggleTermsAccepted() {
    termsAccepted = !termsAccepted;
    update();
  }

  /// Pick image from gallery
  Future<void> openGallery() async {
    image = await OtherHelper.pickImage();
    update();
  }

  /// Set loading state
  void _setLoading(bool value) {
    isLoading = value;
    update();
  }

  /// Set verify loading state
  void _setVerifyLoading(bool value) {
    isLoadingVerify = value;
    update();
  }

  /// Sign up user API call
  Future<void> signUpUser() async {
    try {
      _setLoading(true);

      final Map<String, dynamic> body = {
        'firstName': signUpEntity.firstName?.trim() ?? '',
        'lastName': signUpEntity.lastName?.trim() ?? '',
        'role': LocalStorage.role.toLowerCase().isNotEmpty
            ? LocalStorage.role.toLowerCase()
            : 'user',
        'email': signUpEntity.email?.trim() ?? '',
        'password': signUpEntity.password?.trim() ?? '',
        'phone': {
          'countryCode': countryCode.isNotEmpty ? countryCode : '+1',
          'number': signUpEntity.phoneNumber?.trim() ?? '',
        },
        'address': signUpEntity.location?.trim() ?? locationController.text.trim(),
      };

      // Only send location coordinates if device location permission was enabled & captured
      if (latitude != null && longitude != null) {
        body['location'] = {
          'type': 'Point',
          'coordinates': [longitude, latitude],
        };
      }

      final response = await ApiService.post(ApiEndPoint.signUp, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data['data'] ?? {};
        signUpToken = data['signUpToken'] ?? response.data['signUpToken'] ?? '';

        Get.toNamed(AppRoutes.verifyUser);
      } else {
        if (response.message.toLowerCase().contains('already exist')) {
          Get.offAllNamed(AppRoutes.signIn);
          AppSnackbar.error(
            title: 'Notice',
            message: "Email already exist please sign in",
          );
        } else {
          AppSnackbar.error(
            title: 'Error',
            message: response.message,
          );
        }
      }
    } catch (e) {
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Start OTP countdown timer (3 minutes)
  void startTimer() {
    _timer?.cancel();
    _seconds = 180;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
        return;
      }
      _seconds--;
      update();
    });
  }

  /// Verify OTP API call
  Future<void> verifyOtp() async {
    try {
      _setVerifyLoading(true);
      final int otpValue = int.tryParse(signUpEntity.otp?.trim() ?? '') ?? 0;
      final body = {
        "email": signUpEntity.email,
        'oneTimeCode': otpValue,
      };
      final response = await ApiService.post(
        ApiEndPoint.verifyEmail,
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data['data'] ?? response.data ?? {};
        final token = data['accessToken'] ?? '';
        final refreshToken = data['refreshToken'] ?? '';
        final userId = data['_id'] ?? '';
        final role = data['role'] ?? LocalStorage.role;

        final bool isMerchantProfileFulfilled = data['isMerchantProfileFulfilled'] ?? false;

        if (token.toString().isNotEmpty) {
          LocalStorage.token = token;
          LocalStorage.refreshToken = refreshToken;
          LocalStorage.userId = userId;
          LocalStorage.role = role;

          await LocalStorage.setString(LocalStorageKeys.token, token);
          await LocalStorage.setString(LocalStorageKeys.refreshToken, refreshToken);
          await LocalStorage.setString(LocalStorageKeys.userId, userId);
          await LocalStorage.setString(LocalStorageKeys.role, role);
        }

        /// Directly navigate based on user role & isMerchantProfileFulfilled
        if (role.toString().toLowerCase() == "user") {
          Get.offAllNamed(AppRoutes.homeNav);
        } else {
          if (isMerchantProfileFulfilled) {
            Get.offAllNamed(AppRoutes.homeNav);
          } else {
            Get.offAll(() => BusinessSetupStep1Screen());
          }
        }
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message,
        );
      }
    } catch (e) {
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      _setVerifyLoading(false);
    }
  }

  /// Dispose controllers & timer
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.onClose();
  }
}
