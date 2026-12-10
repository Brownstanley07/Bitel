import 'dart:async';

import 'package:get/get.dart';

import '../../../base/api/model/common_success_model.dart';
import '../../../base/utils/basic_import.dart';
import '../model/subscription_info_model.dart';

class SubscriptionController extends GetxController {
  Rxn<UserWallet> selectUserWallet = Rxn<UserWallet>();
  RxString selectedCardCode = ''.obs;
  final List<UserWallet> userWalletList = [];
  Rxn<DefaultCurrency> defaultCurrency = Rxn<DefaultCurrency>();

  var isExpanded = false.obs;
  var selectedActivePackage = (-1).obs;

  var subscriptionId = "".obs;
  var type = "".obs;

  var selectedPlanId = "".obs;

  RxInt selectedToggleIndex = 0.obs;

  final _isInfoLoading = false.obs;
  bool get isInfoLoading => _isInfoLoading.value;

  late SubscriptionInfoModel _subscriptionInfoModel;
  SubscriptionInfoModel get subscriptionInfoModel => _subscriptionInfoModel;

  List<Package> get allPackages => _subscriptionInfoModel.data.packages;

  List<Package> get filteredPackages {
    return allPackages.where((pkg) => pkg.status).toList();
  }

  Package? getPackageByIndex(int index) {
    final list = filteredPackages;
    if (index < 0 || index >= list.length) return null;
    return list[index];
  }

  /// Currently active user subscription (if any)
  List<UserSubscription> get currentSubscription =>
      _subscriptionInfoModel.data.userSubscription.isNotEmpty
          ? _subscriptionInfoModel.data.userSubscription
          : [];

  bool isPurchached(int id) {
    return currentSubscription.any((sub) => sub.packageId == id);
  }

  @override
  void onInit() {
    super.onInit();
    getSubscriptionInfoProcess();
  }

  /// Fetch subscription info from API
  Future<SubscriptionInfoModel?> getSubscriptionInfoProcess() async {
    return RequestProcess().request<SubscriptionInfoModel>(
      fromJson: SubscriptionInfoModel.fromJson,
      apiEndpoint: ApiEndpoint.subscriptionInfo,
      isLoading: _isInfoLoading,
      onSuccess: (value) {
        _subscriptionInfoModel = value!;
        _setValue();
      },
    );
  }

  // Subscription End
  Rx<Duration> remaining = Duration.zero.obs;
  late Timer _timer;

  void startCountdown(DateTime expiryDate) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final diff = expiryDate.difference(DateTime.now());
      remaining.value = diff.isNegative ? Duration.zero : diff;
    });
  }

  String getFormattedCountdown() => formatCountdown(remaining.value);

  String formatCountdown(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    return '${days}d ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  void onClose() {
    _timer.cancel();
    super.onClose();
  }

  void _setValue() {
    selectUserWallet.value = _subscriptionInfoModel.data.userWallet.first;
    userWalletList.assignAll(_subscriptionInfoModel.data.userWallet);
    selectedCardCode.value =
        _subscriptionInfoModel.data.userWallet.first.currency.code;
    defaultCurrency.value = _subscriptionInfoModel.data.defaultCurrency;
  }

  // Purchase Plan
  final _isPurchasePlanLoading = false.obs;
  bool get isPurchasePlanLoading => _isPurchasePlanLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> purchasePlanProcess() async {
    Map<String, dynamic> inputBody = {
      'plan': selectedPlanId.value,
      'wallet_id': selectUserWallet.value!.id,
      'type': selectedToggleIndex.value == 1 ? 'monthly' : 'yearly',
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.subscriptionPurchase,
      isLoading: _isPurchasePlanLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        getSubscriptionInfoProcess();
        Get.close(1);
      },
    );
  }

  // Update Plan
  final _isUpgradePlanLoading = false.obs;
  bool get isUpgradePlanLoading => _isUpgradePlanLoading.value;

  Future<CommonSuccessModel?> upgradePlanProcess() async {
    Map<String, dynamic> inputBody = {
      'subscription_id': subscriptionId.value,
      'wallet_id': selectUserWallet.value!.id,
      "type": type.value
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.subscriptionUpgrade,
      isLoading: _isUpgradePlanLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        getSubscriptionInfoProcess();
      },
    );
  }

  final _isPackageCancelLoading = false.obs;
  bool get isPackageCancelLoading => _isPackageCancelLoading.value;

  Future<CommonSuccessModel?> cancelPackage() async {
    Map<String, dynamic> inputBody = {
      'subscription_id': subscriptionId.value,
    };

    return RequestProcess().request(
        fromJson: CommonSuccessModel.fromJson,
        apiEndpoint: ApiEndpoint.cancelSubscription,
        body: inputBody,
        method: HttpMethod.POST,
        isLoading: _isPackageCancelLoading,
        onSuccess: (value) {
          _commonSuccessModel = value!;
          getSubscriptionInfoProcess();
        });
  }

  // Feature List Expansion
  var expandedPackages = <int, bool>{}.obs;

  bool isPackageExpanded(int id) {
    return expandedPackages[id] ?? false;
  }

  void togglePackageExpansion(int id) {
    expandedPackages[id] = !(expandedPackages[id] ?? false);
  }
}
