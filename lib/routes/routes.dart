import 'package:get/get.dart';
import 'package:ibanking/bindings/profile_binding.dart';
import 'package:ibanking/views/onboard/screen/onboard_screen.dart';

import 'auth_guard.dart';

import '../bindings/add_money_binding.dart';
import '../bindings/bank_statement_binding.dart';
import '../bindings/change_password_binding.dart';
import '../bindings/exchange_money_binding.dart';
import '../bindings/forgot_password_binding.dart';
import '../bindings/kyc_information_binding.dart';
import '../bindings/login_binding.dart';
import '../bindings/money_out_binding.dart';
import '../bindings/navigation_bindings.dart';
import '../bindings/notification_binding.dart';
import '../bindings/onboard_binding.dart';
import '../bindings/otp_verification_binding.dart';
import '../bindings/reg_email_binding.dart';
import '../bindings/registration_binding.dart';
import '../bindings/subscription_binding.dart';
import '../bindings/transaction_history_binding.dart';
import '../bindings/transfer_money_binding.dart';
import '../bindings/two_fa_binding.dart';
import '../bindings/two_fa_verification_binding.dart';
import '../views/add_money/screen/add_money_screen.dart';
import '../views/money_out/screen/bitel_bank_withdraw_screen.dart';
import '../views/add_money/widget/add_money_manual_field_widget.dart';
import '../views/auth/forgot_password/screen/forgot_password_screen.dart';
import '../views/auth/kyc_information/screen/kyc_information_screen.dart';
import '../views/auth/login/screen/login_screen.dart';
import '../views/auth/email_otp/screen/email_otp_screen.dart';
import '../views/auth/complete_profile/screen/complete_profile_screen.dart';
import '../views/auth/otp_verification/screen/otp_verification_screen.dart';
import '../views/auth/registration/screen/registration_screen.dart';
import '../views/auth/registration_email_verify/screen/registration_email_verify_screen.dart';
import '../views/auth/reset_password/screen/reset_password_screen.dart';
import '../views/auth/set_passcode/screen/set_passcode_screen.dart';
import '../views/auth/two_fa/screen/two_fa_screen.dart';
import '../views/auth/two_fa_verification_screen/screen/two_fa_verification_screen_screen.dart';
import '../views/bank_statement/screen/bank_statement_screen.dart';
import '../views/exchange_money/screen/exchange_money_screen.dart';
import '../views/logs/notification/screen/notification_screen.dart';
import '../views/transaction_history/screen/transaction_account_summary_screen.dart';
import '../views/menu_section/change_password/screen/change_password_screen.dart';
import '../views/subscription/screen/mtn_services_screens.dart';
import '../views/menu_section/drawer_menu/screen/mtn_more_screen.dart';
import '../views/menu_section/profile/screen/profile_screen.dart';
import '../views/menu_section/settings/screen/settings_screen.dart';
import '../views/money_out/screen/money_out_screen.dart';
import '../views/money_out/widget/instructions_field_widget.dart';
import '../views/money_out/widget/money_out_preview.dart';
import '../views/navigation/screen/navigation_screen.dart';
import '../views/subscription/screen/subscription_screen.dart';
import '../views/transfer_money/screen/transfer_money_screen.dart';
import '../views/wallets/screen/wallets_screen.dart';
import '../views/support/screen/support_screen.dart';

part '../routes/route_pages.dart';

class Routes {
  // Page List
  static var list = RoutePageList.list;

  // Route Names
  static const String onboardScreen = '/onboardScreen';
  static const String loginScreen = '/loginScreen';
  static const String emailLinkSentScreen = '/emailLinkSentScreen';
  static const String completeProfileScreen = '/completeProfileScreen';
  static const String otpVerificationScreen = '/otpVerificationScreen';
  static const String resetPasswordScreen = '/resetPasswordScreen';
  static const String setPasscodeScreen = '/setPasscodeScreen';
  static const String registrationScreen = '/registrationScreen';
  static const String registrationEmailVerifyScreen =
      '/registrationEmailVerifyScreen';
  static const String forgotPasswordScreen = '/forgotPasswordScreen';
  static const String kycInformationScreen = '/kycInformationScreen';
  static const String navigation = '/navigation';
  static const String notificationScreen = '/notificationScreen';
  static const String merchantDetailsScreen = '/merchantDetailsScreen';
  static const String addMoneyScreen = '/addMoneyScreen';
  static const String transferMoneyScreen = '/transferMoneyScreen';

  static const String drawerMenuScreen = '/drawerMenuScreen';
  static const String profileScreen = '/profileScreen';
  static const String settingsScreen = '/settingsScreen';
  static const String changePasswordScreen = '/changePasswordScreen';
  static const String transactionHistoryScreen = '/transactionHistoryScreen';
  static const String addMoneyManualFieldWidget = '/addMoneyManualFieldWidget';
  static const String twoFaScreen = '/twoFaScreen';
  static const String twoFaVerificationScreenScreen =
      '/twoFaVerificationScreenScreen';

  static const String moneyOutScreen = '/moneyOutScreen';
  static const String instructionsFieldWidget = '/instructionsFieldWidget';

  static const String addBeneficiaryScreen = '/addBeneficiaryScreen';
  static const String moneyOutPreview = '/moneyOutPreview';
  static const String transferMoneyPreview = '/transferMoneyPreview';

  static const String bankStatementScreen = '/bankStatementScreen';
  static const String subscriptionScreen = '/subscriptionScreen';
  static const String exchangeMoneyScreen = '/exchange_moneyScreen';
  static const String walletsScreen = '/walletsScreen';
  static const String exchangePreview = '/exchangePreview';
  static const String purchasePlan = '/purchasePlan';

  // MTN Services
  static const String airtimeScreen = '/airtimeScreen';
  static const String dataScreen = '/dataScreen';
  static const String supportScreen = '/supportScreen';
  static const String tawkChatScreen = '/tawkChatScreen';
}
