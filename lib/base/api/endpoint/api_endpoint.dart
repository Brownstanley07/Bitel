import 'package:dynamic_languages/dynamic_languages.dart';

class ApiConfig {
  // Override with --dart-define=BITEL_API_BASE_URL=https://dev.globalfarmers.co for development.
  static const String mainDomain = String.fromEnvironment(
    'BITEL_API_BASE_URL',
    defaultValue: 'https://api.bitel.com.ng',
  );

  static const String baseUrl = "$mainDomain/api/v1";
  static const String languageUrl = "$baseUrl/settings/languages";
}

enum ApiEndpoint {
  // Settings
  basicSettings('/settings/basic-settings'),

  // Auth
  login('/login'),
  forgotPassword('/password/forgot/find/user'),
  forgotPasswordVerifyCode('/password/forgot/verify/code'),
  resendForgotOtpCode('/password/forgot/resend/code'),
  resetPassword('/password/forgot/reset'),

  register('/register'),
  emailOtpVerify('/authorize/mail/verify/code'),
  resendEmailOtp('/authorize/mail/resend/code'),

  kycInfo('/authorize/kyc/input-fields'),
  kycSubmit('/authorize/kyc/submit'),

  // 2FA
  twoFaInfo('/authorize/google/2fa/status'),
  twoFaStatusUpdate('/authorize/google/2fa/status-update'),
  twoFaOtpVerify('/authorize/google/2fa/verify'),

  logOut('/user/logout'),

  // Dashboard
  dashboardInfo('/user/dashboard'),

  // Notification
  notification('/user/notifications'),

  // Customer support
  supportTickets('/user/support/tickets'),
  supportTicketReply('/user/support/tickets'),

  // Transfer Money
  chargeInfo('/user/money-transfer/wallets'),
  moneyTransferPreviewSubmit('/user/money-transfer/preview'),
  moneyTransferSubmit('/user/money-transfer/submit'),
  moneyTransferCheckUser('/user/money-transfer/exist'),

  // Profile
  profileInfo('/user/profile/info'),
  updateProfile('/user/profile/info/update'),
  updatePassword('/user/profile/password/update'),
  deleteAccount('/user/profile/delete-account'),

  // Card
  cardInfo('/user/card-method/all'),
  cardStore('/user/card-method/store'),
  cardDefault('/user/card-method/make-default'),
  cardDelete('/user/card-method/delete'),

  // Transaction Log
  transactionLog('/user/transaction/log'),

  // Add Money
  addMoneyConfirm('/user/add-money/automatic/submit'),
  addMoneyManualConfirm('/user/add-money/manual/submit'),
  addMoneyManualInput('/user/add-money/manual/input-fields'),
  addMoneyInfo('/user/add-money/payment-gateways'),

  // Strowallet Virtual Card
  strowalletCard('/user/strowallet-virtual-card/info'),
  strowalletCardCharges('/user/strowallet-virtual-card/charge/info'),
  strowalletCardCreateInfo('/user/strowallet-card/create/info'),
  strowalletCardUpdateCustomerStatus(
      '/user/strowallet-card/update/customer/status'),

  // Bank Statement
  bankStatement('/user/statement'),

  //Cardyfie
  getMyCardsInfo('/user/cardyfie-card'),
  cardClose('/user/cardyfie-card/close'),
  createCard('/user/cardyfie-card/create'),
  createCustomer('/user/cardyfie-card/create/customer'),
  createCustomerInfo('/user/cardyfie-card/create/info'),
  getUpdateCustomerInfo('/user/cardyfie-card/edit/customer/page'),
  updateCustomerInfo('/user/cardyfie-card/update/customer'),
  cardFundWithdraw('/user/cardyfie-card/withdraw'),
  transactionLimit('/user/cardyfie-card/trx-limit'),
  cardDetailsInfo('/user/cardyfie-card/details'),
  cardStatusChange('/user/cardyfie-card/change/status'),
  cardTransactionHistory('/user/cardyfie-card/transaction'),
  cardyfieFundAdd('/user/cardyfie-card/deposit'),

  // Sudo Africa virtual card (only available when Sudo is the active provider)
  sudoCards('/user/my-card/sudo'),
  sudoCharges('/user/my-card/sudo/charges'),
  sudoCardDetails('/user/my-card/sudo/details'),
  sudoCreateCard('/user/my-card/sudo/create'),
  sudoFundCard('/user/my-card/sudo/fund'),
  sudoCardTransactions('/user/my-card/sudo/transaction'),
  sudoBlockCard('/user/my-card/sudo/block'),
  sudoUnblockCard('/user/my-card/sudo/unblock'),
  sudoMakeRemoveDefault('/user/my-card/sudo/make-remove/default'),
  sudoTrxLimit('/user/my-card/sudo/trx-limit'),
  sudoEditCustomer('/user/my-card/sudo/edit/customer'),
  sudoUpdateCustomer('/user/my-card/sudo/update/customer'),

  // Exchange Money
  exchangeMoneyWallets('/user/money-exchange/wallets'),
  exchangeMoneyPreview('/user/money-exchange/preview'),
  exchangeMoneySubmit('/user/money-exchange/submit'),

  // Subscription
  subscriptionInfo('/user/subscription/info'),
  subscriptionPurchase('/user/subscription/purchase'),
  subscriptionUpgrade('/user/subscription/upgrade'),
  cancelSubscription('/user/subscription/cancel'),

  // Money Out
  withdrawWalletGateways('/user/withdraw/wallet-gateways'),
  withdrawGatewayInputFields('/user/withdraw/gateway/input-fields'),
  withdrawPreview('/user/withdraw/preview'),
  withdrawSubmit('/user/withdraw/submit');

  final String path;
  const ApiEndpoint(this.path);

  /// Returns the full URL with optional query parameters
  String url({Map<String, String>? params}) {
    var fullUrl = "${ApiConfig.baseUrl}$path";
    if (params != null && params.isNotEmpty) {
      fullUrl +=
          '?${params.entries.map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}').join('&')}&lang=${Uri.encodeQueryComponent(DynamicLanguage.selectedLanguage.value)}';
    } else {
      fullUrl += '?lang=${DynamicLanguage.selectedLanguage.value}';
    }
    return fullUrl;
  }

  /// Convenience method to append query parameters
  String withParams(Map<String, String> params) => url(params: params);
}
