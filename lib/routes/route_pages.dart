part of '../routes/routes.dart';

class RoutePageList {
  static var list = [
    GetPage(
      name: Routes.completeProfileScreen,
      page: () => const CompleteProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.emailLinkSentScreen,
      page: () => const EmailLinkSentScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.walletsScreen,
      page: () => const WalletsScreen(),
    ),
    GetPage(
      name: Routes.exchangeMoneyScreen,
      page: () => const ExchangeMoneyScreen(),
      binding: ExchangeMoneyBinding(),
    ),
    GetPage(
      name: Routes.subscriptionScreen,
      page: () => const SubscriptionScreen(),
      binding: SubscriptionBinding(),
    ),
    GetPage(
      name: Routes.airtimeScreen,
      page: () => const MtnAirtimeScreen(),
    ),
    GetPage(
      name: Routes.dataScreen,
      page: () => const MtnDataScreen(),
    ),
    GetPage(name: Routes.supportScreen, page: () => const TawkChatScreen()),
    GetPage(name: Routes.tawkChatScreen, page: () => const TawkChatScreen()),
    GetPage(
      name: Routes.bankStatementScreen,
      page: () => const BankStatementScreen(),
      binding: BankStatementBinding(),
    ),
    GetPage(
      name: Routes.moneyOutPreview,
      page: () => MoneyOutPreview(),
    ),
    GetPage(
      name: Routes.instructionsFieldWidget,
      page: () => InstructionsFieldWidget(),
    ),
    GetPage(
      name: Routes.moneyOutScreen,
      page: () => const BitelBankWithdrawScreen(),
    ),
    GetPage(
      name: Routes.twoFaVerificationScreenScreen,
      page: () => const TwoFaVerificationScreenScreen(),
      binding: TwoFaVerificationBinding(),
    ),
    GetPage(
      name: Routes.twoFaScreen,
      page: () => const TwoFaScreen(),
      binding: TwoFaBinding(),
    ),
    GetPage(
      name: Routes.addMoneyManualFieldWidget,
      page: () => AddMoneyManualFieldWidget(),
    ),
    GetPage(
      name: Routes.transactionHistoryScreen,
      page: () => const TransactionAccountSummaryScreen(),
      binding: TransactionHistoryBinding(),
    ),
    GetPage(
      name: Routes.changePasswordScreen,
      page: () => ChangePasswordScreen(),
      binding: ChangePasswordBinding(),
    ),
    GetPage(
      name: Routes.settingsScreen,
      page: () => SettingsScreen(),
    ),
    GetPage(
      name: Routes.drawerMenuScreen,
      page: () => const MtnMoreScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.profileScreen,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.transferMoneyScreen,
      page: () => const TransferMoneyScreen(),
      binding: TransferMoneyBinding(),
    ),
    GetPage(
      name: Routes.addMoneyScreen,
      page: () => const AddMoneyScreen(),
      binding: AddMoneyBinding(),
    ),
    GetPage(
      name: Routes.notificationScreen,
      page: () => const NotificationScreen(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: Routes.navigation,
      page: () => const NavigationScreen(),
      binding: NavigationBindings(),
      middlewares: [AuthGuard(requiresAuthentication: true)],
    ),
    GetPage(
      name: Routes.loginScreen,
      page: () => const LoginScreen(),
      binding: LoginBindings(),
      middlewares: [AuthGuard(requiresAuthentication: false)],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: Routes.onboardScreen,
      page: () => const OnboardScreen(),
      bindings: [
        OnboardBinding(),
        LoginBindings(),
        RegistrationBinding(),
      ],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: Routes.otpVerificationScreen,
      page: () => const OtpVerificationScreen(),
      binding: OtpVerificationBinding(),
    ),
    GetPage(
      name: Routes.setPasscodeScreen,
      page: () => const SetPasscodeScreen(),
    ),
    GetPage(
      name: Routes.resetPasswordScreen,
      page: () => const ResetPasswordScreen(),
    ),
    GetPage(
      name: Routes.registrationScreen,
      page: () => const RegistrationScreen(),
      binding: RegistrationBinding(),
    ),
    GetPage(
      name: Routes.registrationEmailVerifyScreen,
      page: () => const RegistrationEmailVerifyScreen(),
      binding: RegistrationEmailBinding(),
    ),
    GetPage(
      name: Routes.forgotPasswordScreen,
      page: () => const ForgotPasswordScreen(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: Routes.kycInformationScreen,
      page: () => const KycInformationScreen(),
      binding: KycInformationBinding(),
    ),
    GetPage(
      name: Routes.exchangePreview,
      page: () => ExchangePreview(),
    ),
    GetPage(
      name: Routes.purchasePlan,
      page: () => PurchasePlan(),
    ),
  ];
}
