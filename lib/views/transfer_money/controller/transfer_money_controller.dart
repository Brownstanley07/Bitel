import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/routes/routes.dart';

import '../../../../base/api/model/common_success_model.dart';
import '../../../../base/utils/basic_import.dart';
import '../../congratulations/model/congratulations_model.dart';
import '../../congratulations/screen/congratulations_screen.dart';
import '../model/transfer_money_charge_info_model.dart';
import '../model/transfer_money_check_model.dart';
import '../model/transfrer_money_preview_model.dart';

class TransferMoneyController extends GetxController {
  final amountController = TextEditingController();
  final remarkController = TextEditingController();
  final receiverEmailController = TextEditingController();
  RxBool isFormValid = false.obs;
  RxBool isAvailableChargeInfo = false.obs;
  RxInt availableReceiverStatus = (-1).obs;
  RxDouble selectPaymentGateway = 0.0.obs;
  RxDouble selectUserWalletRate = 0.0.obs;
  RxDouble exchangeRate = 0.0.obs;

  RxString baseCurrencyCode = ''.obs;
  RxDouble baseCurrencyRate = 0.0.obs;
  RxDouble availableBalance = 0.0.obs;
  RxDouble totalFee = 0.0.obs;
  RxDouble fixedCharge = 0.0.obs;
  RxDouble percentCharge = 0.0.obs;
  RxDouble totalAmount = 0.0.obs;
  RxDouble senderAmount = 0.0.obs;
  RxDouble minLimit = 0.0.obs;
  RxDouble maxLimit = 0.0.obs;
  RxString baseCurrencyImage = ''.obs;
  RxString receiverImage = ''.obs;
  RxDouble amount = 0.0.obs;
  RxString receiverEmail = ''.obs;
  RxString imagePath = ''.obs;

  RxInt selectedBeneficiaryId = 0.obs;

  Rxn<UserWallet> selectFromWallet = Rxn<UserWallet>();
  final List<UserWallet> fromWalletList = [];

  Rxn<Currency> selectToWallet = Rxn<Currency>();
  final List<Currency> toWalletList = [];

  @override
  void onInit() {
    getTransferMoneyChargeWithWallet();

    amount.listen((_) {
      _updateFormValidity();
    });

    receiverEmail.listen((_) {
      _updateFormValidity();
    });
    availableReceiverStatus.listen((_) {
      _updateFormValidity();
    });
    super.onInit();
  }

  void _updateFormValidity() {
    isFormValid.value = amount.value > 0 &&
        availableReceiverStatus.value == 1 &&
        isAvailableChargeInfo.value;
  }

  // Select Charge Info
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late TransferMoneyChargeInfoModel _transferMoneyChargeInfoModel;
  TransferMoneyChargeInfoModel get transferMoneyChargeInfoModel =>
      _transferMoneyChargeInfoModel;

  Future<TransferMoneyChargeInfoModel?>
      getTransferMoneyChargeWithWallet() async {
    return RequestProcess().request<TransferMoneyChargeInfoModel>(
      fromJson: TransferMoneyChargeInfoModel.fromJson,
      apiEndpoint: ApiEndpoint.chargeInfo,
      isLoading: _isLoading,
      onSuccess: (value) {
        _transferMoneyChargeInfoModel = value!;

        _setDataFromTransferMoneyInfo();
        _setWalletData();
        isAvailableChargeInfo.value = true;
        imagePath.value =
            "${_transferMoneyChargeInfoModel.data.currencyImagePaths.baseUrl}${_transferMoneyChargeInfoModel.data.currencyImagePaths.pathLocation}/";
      },
    );
  }

  void _setDataFromTransferMoneyInfo() {
    var feesAndCharges = _transferMoneyChargeInfoModel.data.charges;
    baseCurrencyCode.value =
        _transferMoneyChargeInfoModel.data.userWallets.first.currency.code;
    baseCurrencyRate.value = double.parse(
        _transferMoneyChargeInfoModel.data.userWallets.first.currency.rate);
    selectPaymentGateway.value = double.parse(
        _transferMoneyChargeInfoModel.data.receiverCurrencies.first.rate);

    fixedCharge.value = feesAndCharges.fixedCharge;
    percentCharge.value = feesAndCharges.percentCharge;
    minLimit.value = feesAndCharges.minLimit;
    maxLimit.value = feesAndCharges.maxLimit;
  }

  void _setWalletData() {
    // From Wallet
    selectFromWallet.value =
        _transferMoneyChargeInfoModel.data.userWallets.first;
    fromWalletList.assignAll(_transferMoneyChargeInfoModel.data.userWallets);
    selectUserWalletRate.value = double.parse(
        _transferMoneyChargeInfoModel.data.userWallets.first.currency.rate);

    // Receiver Currencies
    selectToWallet.value =
        _transferMoneyChargeInfoModel.data.receiverCurrencies.first;
    toWalletList
        .assignAll(_transferMoneyChargeInfoModel.data.receiverCurrencies);
  }

  void getFee() {
    // Parse the entered amount or default to 0.0
    double amount = double.tryParse(amountController.text) ?? 0.0;

    // Calculate exchange rate between selected payment gateway and user's wallet rate
    exchangeRate.value =
        selectUserWalletRate.value / selectPaymentGateway.value;

    // Calculate sender amount based on exchange rate
    senderAmount.value = amount / exchangeRate.value;

    // Calculate percentage-based charge (converted to sender's currency)
    double percentFee =
        ((amount / 100) * percentCharge.value) / exchangeRate.value;

    // Calculate fixed charge (converted to sender's currency)
    double fixedFee = selectPaymentGateway.value * fixedCharge.value;

    // Calculate total fee
    totalFee.value = percentFee + fixedFee;

    totalAmount.value =
        (selectPaymentGateway.value / selectUserWalletRate.value) +
            totalFee.value;
  }

  final _isSubmitLoading = false.obs;
  bool get isSubmitLoading => _isSubmitLoading.value;

  late TransferMoneyPreviewModel _transferMoneyPreviewModel;
  TransferMoneyPreviewModel get transferMoneyPreviewModel =>
      _transferMoneyPreviewModel;

  Future<TransferMoneyPreviewModel?> moneyTransferSubmitProcess() async {
    Map<String, dynamic> inputBody = {
      'receiver_amount': amountController.text,
      'receiver': receiverEmailController.text,
      'sender_currency': selectFromWallet.value!.currency.code,
      'receiver_currency': selectToWallet.value!.code,
      'remarks': remarkController.text,
    };

    return RequestProcess().request<TransferMoneyPreviewModel>(
      fromJson: TransferMoneyPreviewModel.fromJson,
      apiEndpoint: ApiEndpoint.moneyTransferPreviewSubmit,
      isLoading: _isSubmitLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _transferMoneyPreviewModel = value!;
        // Get.toNamed(Routes.transferMoneyPreview);
      },
    );
  }

  // Check user
  final _isCheckReceiverLoading = false.obs;
  bool get isCheckReceiverLoading => _isCheckReceiverLoading.value;

  late TransferMoneyCheckModel _transferMoneyCheckModel;
  TransferMoneyCheckModel get transferMoneyCheckModel =>
      _transferMoneyCheckModel;

  Future<TransferMoneyCheckModel?> checkReceiver() async {
    Map<String, dynamic> inputBody = {
      'email': receiverEmailController.text,
    };

    return RequestProcess().request<TransferMoneyCheckModel>(
      fromJson: TransferMoneyCheckModel.fromJson,
      apiEndpoint: ApiEndpoint.moneyTransferCheckUser,
      isLoading: _isCheckReceiverLoading,
      method: HttpMethod.POST,
      showErrorMessage: false,
      body: inputBody,
      onSuccess: (value) {
        _transferMoneyCheckModel = value!;
        availableReceiverStatus.value = 1;
        receiverName.value = _transferMoneyCheckModel.data.existUser.firstname;
        moneyTransferSubmitProcess();
      },
      showResult: true,
      onError: (v) {
        availableReceiverStatus.value = 3;
      },
    );
  }

  var receiverName = "".obs;

  // Transfer Money Confirm
  final _isConfirmLoading = false.obs;
  bool get isConfirmLoading => _isConfirmLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> transferMoneyConfirm() async {
    Map<String, dynamic> inputBody = {
      'receiver_amount': amountController.text,
      'receiver': receiverEmailController.text,
      'sender_currency': selectFromWallet.value!.currency.code,
      'receiver_currency': selectToWallet.value!.code,
      'remarks': remarkController.text,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.moneyTransferSubmit,
      isLoading: _isConfirmLoading,
      method: HttpMethod.POST,
      showSuccessMessage: false,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        _confirmation(_commonSuccessModel);
      },
    );
  }

  void _confirmation(CommonSuccessModel commonSuccessModel) {
    Congratulation congratulation = Congratulation(
      details: commonSuccessModel.message.success.first,
      route: Routes.navigation,
      buttonText: Strings.backToHome,
      type: Strings.moneyTransfer,
      amount: num.tryParse(amountController.text.replaceAll(',', '')),
    );

    Get.to(
      () => CongratulationsScreen(),
      arguments: congratulation,
    );
  }
}
