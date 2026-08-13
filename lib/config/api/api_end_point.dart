class ApiEndPoint {

  static const baseUrl = 'http://10.10.26.188:5010/api/v1/';
  static const imageUrl = 'http://10.10.26.188:5010';
  static const socketUrl = 'http://10.10.26.188:5010';
  static const refreshToken = '';

  static const signUp = 'users/create-user';
  static const verifyEmail = 'auth/verify-email';
  static const signIn = 'auth/login';
  static const forgotPassword = 'auth/forget-password';
  static const verifyOtp = 'auth/verify-email';
  static const resetPassword = 'auth/reset-password';
  static const changePassword = 'users/change-password';
  static const user = 'users';
  static const notifications = 'notifications';
  static const privacyPolicies = 'privacy-policies';
  static const termsOfServices = 'terms-and-conditions';
  static const chats = 'chats';
  static const messages = 'messages';
  static const uploadMedia = 'media-uploads/upload';
  static const merchantProfile = 'merchants/profile';
}
