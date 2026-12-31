/// Application-wide static configuration values for Splitra.
abstract final class AppConstants {
  static const String appName = 'Splitra';
  static const String appTagline = 'Share expenses, stay connected';
  static const String appVersion = '1.0.0';
  static const String defaultCurrencySymbol = '₹';
  static const String defaultCurrencyCode = 'INR';

  // Splash animation timing (optimized for fast startup)
  static const Duration splashDuration = Duration(milliseconds: 1800);

  // Local storage keys
  static const String themeModeStorageKey = 'splitra_theme_mode';
  static const String onboardingCompleteKey = 'splitra_onboarding_complete';
  static const String isSignedInKey = 'splitra_is_signed_in';
  static const String userNameKey = 'splitra_user_name';
  static const String userEmailKey = 'splitra_user_email';
  static const String userPhoneKey = 'splitra_user_phone';
  static const String userAvatarKey = 'splitra_user_avatar';
  static const String userPhotoUrlKey = 'splitra_user_photo_url';
  static const String userPasswordHashKey = 'splitra_user_password_hash';
  static const String groupsStorageKey = 'splitra_expense_groups';
  static const String expensesStorageKey = 'splitra_expense_entries';
  static const String requestsStorageKey = 'splitra_expense_requests';
  static const String paymentsStorageKey = 'splitra_payment_records';
  static const String notificationsStorageKey = 'splitra_notifications';
  static const String remindersStorageKey = 'splitra_automatic_reminders';
}
