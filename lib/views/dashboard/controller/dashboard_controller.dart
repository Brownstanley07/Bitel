import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/routes/routes.dart';

import '../../../base/utils/basic_import.dart';
import '../../auth/kyc_information/controller/kyc_information_controller.dart';
import '../../menu_section/profile/controller/profile_controller.dart';
import '../model/dashboard_info_model.dart';

class DashboardController extends GetxController {
  get onNotificationHistory => Routes.notificationScreen.toNamed;
  get onProfile => Routes.drawerMenuScreen.toNamed;
  get onTransactionHistory => Routes.transactionHistoryScreen.toNamed;
  get onAddMoney => Routes.addMoneyScreen.toNamed;

  final controller = Get.put(ProfileController());

  RxString expandedTransactionId = ''.obs;
  Rxn<UserWallet> selectWallet = Rxn<UserWallet>();
  List<UserWallet> userWalletList = <UserWallet>[];
  RxList<UserCard> myCards = <UserCard>[].obs;
  Rxn<ModuleAccess> moduleAccess = Rxn<ModuleAccess>();

  @override
  void onInit() {
    getDashboardInfo();
    super.onInit();
  }

  // Get Dashboard Info
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final _dashboardInfo = Rxn<DashboardInfoModel>();

  /// True once a dashboard response has been parsed successfully.
  bool get hasDashboardInfo => _dashboardInfo.value != null;

  /// Only read this after checking [hasDashboardInfo]; the dashboard screen
  /// shows a retry state instead of its widgets while it is null.
  DashboardInfoModel get dashboardInfoModel => _dashboardInfo.value!;

  /// Observable dashboard data, for controllers that wait on it.
  Rxn<DashboardInfoModel> get dashboardInfoRx => _dashboardInfo;

  Future<DashboardInfoModel?> getDashboardInfo() async {
    return RequestProcess().request<DashboardInfoModel>(
      fromJson: DashboardInfoModel.fromJson,
      apiEndpoint: ApiEndpoint.dashboardInfo,
      isLoading: _isLoading,
      showErrorMessage: false,
      onSuccess: (value) {
        // ApiServices returns null when the request or JSON parsing fails.
        if (value == null) return;
        _dashboardInfo.value = value;
        _getDashboardInfo(value);
      },
    );
  }

  void _getDashboardInfo(DashboardInfoModel info) {
    final wallets = info.data.userWallets;
    selectWallet.value = wallets.isNotEmpty ? wallets.first : null;
    userWalletList.assignAll(wallets);
    myCards.assignAll(info.data.userCards);
    moduleAccess.value = info.data.moduleAccess;
  }

  var isAmountVisible = false.obs;
  void toggleVisibility() {
    isAmountVisible.value = true;

    if (isAmountVisible.value) {
      Timer(const Duration(seconds: 4), () {
        isAmountVisible.value = false;
      });
    }
  }

  void checkModuleAccess({
    required bool isAccessible,
    required VoidCallback onGranted,
  }) {
    // Module flags do not block users in this build.
    onGranted();
  }

  void _showKycRestrictedBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(Dimensions.paddingSize),
        decoration: BoxDecoration(
          color: CustomColor.whiteColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radius * 2),
          ),
        ),
        child: Column(
          mainAxisSize: mainMin,
          children: [
            Container(
              height: 5,
              width: 40,
              decoration: BoxDecoration(
                color: CustomColor.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            Sizes.height.v20,
            Icon(
              Icons.lock_outline_rounded,
              color: CustomColor.rejected,
              size: Dimensions.iconSizeLarge * 2,
            ),
            Sizes.height.v20,
            TextWidget(
              Strings.kycRestricted,
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.titleLarge,
              color: CustomColor.backgroundDark,
            ),
            Sizes.height.v10,
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: Dimensions.widthSize * 2),
              child: TextWidget(
                Strings.pleaseVerifyKyc,
                typographyStyle: TypographyStyle.bodyMedium,
                textAlign: TextAlign.center,
                color: CustomColor.backgroundDark.withValues(alpha: 0.7),
              ),
            ),
            Sizes.height.v25,
            PrimaryButton(
              title: Strings.submit.tr,
              onPressed: () {
                Get.back();
                Get.toNamed(Routes.kycInformationScreen);
              },
              buttonColor: CustomColor.primary,
            ),
            Sizes.height.v10,
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showFeatureDisabledBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(Dimensions.paddingSize),
        decoration: BoxDecoration(
          color: CustomColor.whiteColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radius * 2),
          ),
        ),
        child: Column(
          mainAxisSize: mainMin,
          children: [
            Container(
              height: 5,
              width: 40,
              decoration: BoxDecoration(
                color: CustomColor.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            Sizes.height.v20,
            Icon(
              Icons.lock_outline_rounded,
              color: CustomColor.rejected,
              size: Dimensions.iconSizeLarge * 2,
            ),
            Sizes.height.v20,
            TextWidget(
              Strings.featureRestricted,
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.titleLarge,
              color: CustomColor.backgroundDark,
            ),
            Sizes.height.v10,
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: Dimensions.widthSize * 2),
              child: TextWidget(
                Strings.theFeatureIsCurrently,
                typographyStyle: TypographyStyle.bodyMedium,
                textAlign: TextAlign.center,
                color: CustomColor.backgroundDark.withValues(alpha: 0.7),
              ),
            ),
            Sizes.height.v25,
            PrimaryButton(
              title: Strings.close.tr,
              onPressed: () {
                Get.back();
              },
              buttonColor: CustomColor.primary,
            ),
            Sizes.height.v10,
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
