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
  static const changePassword = 'auth/change-password';
  static const user = 'users';
  static const notifications = 'notifications';
  static const privacyPolicies = 'disclaimers/privacy_policy';
  static const termsOfServices = 'disclaimers/terms_of_service';
  static const chats = 'chats';
  static const messages = 'messages';
  static const uploadMedia = 'media-uploads/upload';
  static const merchantProfile = 'merchants/profile';
  static const publicCoupons = 'coupons/public';
  static const singleCoupon = 'coupons/single/';
  static const createRedeem = 'redeems/create';
  static const userProfile = 'users/profile';
  static const myRedeems = 'redeems/my-redeems';
  static const faq = 'faqs';
  static const aboutUs = 'disclaimers/about_us';
  static const receipts = 'receipts/my-receipts';
  static const createCoupon = 'coupons/create';
  static const myCoupons = 'coupons/my-coupons';
  static const coupon = 'coupons/';
  static const myCustomers = 'customers/my-customers';
  static const createCustomer = 'customers/create';
  static const createReceipt = 'receipts/create';
}
