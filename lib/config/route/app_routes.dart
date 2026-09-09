import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/profile/presentation/screen/business_information_screen.dart';
import 'package:rizipt_receipt_app/features/user/home/presentation/screen/user_home_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/about_us_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/faq_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/edit_profile_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/profile/presentation/screen/merchant_edit_profile_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/my_coupon_screen_here.dart';
import '../../features/common/auth/change_password/presentation/screen/change_password_screen.dart';
import '../../features/common/auth/forgot password/presentation/screen/create_password.dart';
import '../../features/common/auth/forgot password/presentation/screen/forgot_password.dart';
import '../../features/common/auth/forgot password/presentation/screen/verify_screen.dart';
import '../../features/common/auth/sign in/presentation/screen/sign_in_screen.dart';
import '../../features/common/auth/sign up/presentation/screen/sign_up_screen.dart';
import '../../features/common/auth/sign up/presentation/screen/verify_user.dart';
import '../../features/common/nav_bar/nav_bar.dart';
import '../../features/common/onboarding_screen/screen/onboarding_screen.dart';
import '../../features/common/role_selection/screen/role_selection_screen.dart';
import '../../features/common/splash/splash_screen.dart';
import '../../features/message/presentation/screen/chat_screen.dart';
import '../../features/message/presentation/screen/message_screen.dart';
import '../../features/notifications/presentation/screen/notifications_screen.dart';
import '../../features/setting/presentation/screen/privacy_policy_screen.dart';
import '../../features/setting/presentation/screen/setting_screen.dart';
import '../../features/setting/presentation/screen/terms_of_services_screen.dart';

class AppRoutes {
  static const String test = '/test_screen.dart';
  static const String splash = '/';
  static const String onboarding = '/onboarding_screen.dart';
  static const String roleSelection = '/role_selection_screen.dart';
  static const String signUp = '/sign_up_screen.dart';
  static const String verifyUser = '/verify_user.dart';
  static const String signIn = '/sign_in_screen.dart';
  static const String forgotPassword = '/forgot_password.dart';
  static const String verifyEmail = '/verify_screen.dart';
  static const String createPassword = '/create_password.dart';
  static const String changePassword = '/change_password_screen.dart';
  static const String notifications = '/notifications_screen.dart';
  static const String chat = '/chat_screen.dart';
  static const String message = '/message_screen.dart';
  static const String profile = '/profile_screen.dart';
  static const String editProfile = '/edit_profile.dart';
  static const String privacyPolicy = '/privacy_policy_screen.dart';
  static const String termsOfServices = '/terms_of_services_screen.dart';
  static const String setting = '/setting_screen.dart';
  static const String homeNav = '/home_nav.dart';
  static const String homeScreen = '/homeScreen';
  static const String aboutUsScreen = '/aboutUsScreen';
  static const String faqScreen = '/faqScreen';
  static const String businessInformationScreen = '/businessInformationScreen';
  static const String myCouponScreen = '/myCouponScreen';
  static const String merchantEditProfile = '/merchant_edit_profile.dart';

  static List<GetPage<String>> routes = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onboarding, page: () => const OnboardingScreen()),
    GetPage(name: roleSelection, page: () => const RoleSelectionScreen()),
    GetPage(name: signUp, page: () => SignUpScreen()),
    GetPage(name: verifyUser, page: () => const VerifyUser()),
    GetPage(name: signIn, page: () => SignInScreen()),
    GetPage(name: forgotPassword, page: () => ForgotPasswordScreen()),
    GetPage(name: verifyEmail, page: () => VerifyScreen()),
    GetPage(name: createPassword, page: () => CreatePassword()),
    GetPage(name: changePassword, page: () => ChangePasswordScreen()),
    GetPage(name: notifications, page: () => const NotificationScreen()),
    GetPage(name: chat, page: () => const ChatListScreen()),
    GetPage(name: message, page: () => const MessageScreen()),
    GetPage(name: privacyPolicy, page: () => const PrivacyPolicyScreen()),
    GetPage(name: termsOfServices, page: () => const TermsOfServicesScreen()),
    GetPage(name: setting, page: () => const SettingScreen()),
    GetPage(name: homeNav, page: () => HomeNavScreen()),
    GetPage(name: homeScreen, page: () => HomeScreen()),
    GetPage(name: aboutUsScreen, page: () => AboutUsScreen()),
    GetPage(name: faqScreen, page: () => FaqsScreen()),
    GetPage(name: businessInformationScreen, page: () => BusinessInformationScreen()),
    GetPage(name: myCouponScreen, page: () => MyCouponScreen()),
    GetPage(name: editProfile, page: () => const EditProfileScreen()),
    GetPage(name: merchantEditProfile, page: () => const MerchantEditProfileScreen()),
  ];
}
