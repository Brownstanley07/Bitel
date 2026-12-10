import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/routes/routes.dart';

import '../../../base/api/model/common_success_model.dart';
import '../../../base/utils/basic_import.dart';
import '../../congratulations/model/congratulations_model.dart';
import '../../congratulations/screen/congratulations_screen.dart';
import '../model/exchange_money_info_model.dart';
import '../model/exchange_money_preview_model.dart';

class ExchangeMoneyController extends GetxController {
  final exchangeFromController = TextEditingController();
  final exchangeToController = TextEditingController();

  RxDouble selectUserWalletFromCurrenctyRate = 0.0.obs;
  RxDouble selectUserWalletToCurrenctyRate = 0.0.obs;
  RxString selectUserWalletFromCurrencyCode = "".obs;
  RxString selectUserWalletToCurrencyCode = "".obs;
  RxDouble totalPayable = 0.0.obs;
  RxDouble selectUserWalletFromFixedCharge = 0.0.obs;
  RxDouble selectUserWalletFromPercentCharge = 0.0.obs;

  RxDouble exchangeRate = 0.0.obs;
  RxDouble fixedCharge = 0.0.obs;
  RxDouble totalCharge = 0.0.obs;
  RxDouble percentCharge = 0.0.obs;
  RxDouble totalFee = 0.0.obs;
  RxDouble totalAmount = 0.0.obs;
  RxDouble willGet = 0.0.obs;
  RxString exchangeRateText = ''.obs;
  RxString limitText = ''.obs;
  RxString chargeText = ''.obs;
  RxDouble minLimit = 0.0.obs;
  RxDouble maxLimit = 0.0.obs;
  RxString baseCurrency = ''.obs;
  RxString baseCurrencyImage = ''.obs;
  RxDouble availableBalance = 0.0.obs;
  RxDouble baseCurrencyRate = 0.0.obs;
  RxString gatewayImage = ''.obs;
  RxBool isFormValid = false.obs;
  RxBool isPreviewShow = false.obs;
  RxDouble percantageCharge = 0.0.obs;

  RxDouble amount = 0.0.obs;

  @override
  void onInit() {
    exchangeMoneyInfoProcess();
    exchangeFromController.addListener(_updateFormValidity);
    super.onInit();
  }

  void _updateFormValidity() {
    isFormValid.value = exchangeFromController.text.isNotEmpty;
  }

  Rxn<UserWallet> selectUserWallet = Rxn<UserWallet>();
  final List<UserWallet> userWalletList = [];

  Rxn<Currency> selectReceiverCurrency = Rxn<Currency>();
  final List<Currency> receiverCurrencyList = [];

  final _isInfoLoading = false.obs;
  bool get isInfoLoading => _isInfoLoading.value;

  late ExchangeMoneyInfoModel _exchangeMoneyInfoModel;
  ExchangeMoneyInfoModel get exchangeMoneyInfoModel => _exchangeMoneyInfoModel;

  Future<ExchangeMoneyInfoModel?> exchangeMoneyInfoProcess() async {
    return RequestProcess().request<ExchangeMoneyInfoModel>(
      fromJson: ExchangeMoneyInfoModel.fromJson,
      apiEndpoint: ApiEndpoint.exchangeMoneyWallets,
      isLoading: _isInfoLoading,
      onSuccess: (value) {
        _exchangeMoneyInfoModel = value!;
        _setValue();
      },
    );
  }

  _setValue() {
    // Set User Wallet
    selectUserWallet.value = _exchangeMoneyInfoModel.data.userWallets.first;
    userWalletList.assignAll(_exchangeMoneyInfoModel.data.userWallets);

    // Set Receiver Currency
    selectReceiverCurrency.value =
        _exchangeMoneyInfoModel.data.receiverCurrencies[1];
    receiverCurrencyList
        .assignAll(_exchangeMoneyInfoModel.data.receiverCurrencies);
    selectUserWalletFromCurrenctyRate.value = double.parse(
        _exchangeMoneyInfoModel.data.userWallets.first.currency.rate);
    selectUserWalletFromFixedCharge.value = double.parse(
        _exchangeMoneyInfoModel.data.charges.fixedCharge.toString());
    selectUserWalletFromPercentCharge.value = double.parse(
        _exchangeMoneyInfoModel.data.charges.percentCharge.toString());

    selectUserWalletToCurrenctyRate.value =
        double.parse(_exchangeMoneyInfoModel.data.userWallets[1].currency.rate);
    selectUserWalletFromCurrencyCode.value =
        _exchangeMoneyInfoModel.data.userWallets.first.currency.code;
    selectUserWalletToCurrencyCode.value =
        _exchangeMoneyInfoModel.data.userWallets[1].currency.code;
  }

  final _isPreviewLoading = false.obs;
  bool get isPreviewLoading => _isPreviewLoading.value;

  late ExchangeMoneyPreviewModel _exchangeMoneyPreviewModel;
  ExchangeMoneyPreviewModel get exchangeMoneyPreviewModel =>
      _exchangeMoneyPreviewModel;

  Future<ExchangeMoneyPreviewModel?> exchangeMoneyPreview() async {
    Map<String, dynamic> inputBody = {
      'amount': exchangeFromController.text,
      'from_currency': selectUserWallet.value!.currency.code,
      'to_currency': selectReceiverCurrency.value!.code,
    };

    return RequestProcess().request<ExchangeMoneyPreviewModel>(
        fromJson: ExchangeMoneyPreviewModel.fromJson,
        apiEndpoint: ApiEndpoint.exchangeMoneyPreview,
        isLoading: _isPreviewLoading,
        method: HttpMethod.POST,
        body: inputBody,
        onSuccess: (value) {
          _exchangeMoneyPreviewModel = value!;
          isPreviewShow.value = true;
          _setPreview();
        },
        onError: (v) {
          isPreviewShow.value = false;
        });
  }

  _setPreview() {
    totalCharge.value = double.parse(
        _exchangeMoneyPreviewModel.data.info.totalCharge.toString());
    willGet.value =
        double.parse(_exchangeMoneyPreviewModel.data.info.willGet.toString());
    exchangeRateText.value =
        "1 ${selectUserWallet.value!.currency.code} = ${double.parse(_exchangeMoneyPreviewModel.data.info.exchangeRate).toStringAsFixed(2)} ${selectReceiverCurrency.value!.code}";
    totalPayable.value = totalCharge.value +
        double.parse(_exchangeMoneyPreviewModel.data.info.amount.toString());
    amount.value =
        double.parse(_exchangeMoneyPreviewModel.data.info.amount.toString());
  }

  final _isConfirmLoading = false.obs;
  bool get isConfirmLoading => _isConfirmLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> exchangeMoneyConfirm() async {
    Map<String, dynamic> inputBody = {
      'exchange-from-amount': exchangeFromController.text,
      'exchange-from-currency': selectUserWallet.value!.currency.code,
      'exchange-to-currency': selectReceiverCurrency.value!.code,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.exchangeMoneySubmit,
      isLoading: _isConfirmLoading,
      method: HttpMethod.POST,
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
      type: Strings.exchangeMoney,
      amount: num.tryParse(exchangeFromController.text.replaceAll(',', '')),
    );

    Get.to(
      () => CongratulationsScreen(),
      arguments: congratulation,
    );
  }

  void getCharge() {
    double amount = double.tryParse(exchangeFromController.text) ?? 0.0;

    // Calculate exchange rate
    exchangeRate.value = selectUserWalletToCurrenctyRate.value /
        selectUserWalletFromCurrenctyRate.value;

    // Percent charge (amount * percent / 100)
    double percentCharge =
        ((amount / 100) * selectUserWalletFromPercentCharge.value);

    // Fixed charge in sender currency (fixed * senderCurrencyRate)
    double fixedCharge = selectUserWalletFromCurrenctyRate.value *
        selectUserWalletFromFixedCharge.value;

    // Total charge
    totalCharge.value = percentCharge + fixedCharge;

    // Total payable = original amount + total charge
    totalPayable.value = amount + totalCharge.value;

    // Exchange amount = amount * exchangeRate
    exchangeToController.text =
        (amount * exchangeRate.value).toStringAsFixed(3);

    // Optional: for debugging
    print("Exchange Rate: ${exchangeRate.value}");
    print("Percent Charge: $percentCharge");
    print("Fixed Charge: $fixedCharge");
    print("Total Charge: ${totalCharge.value}");
    print("Total Payable: ${totalPayable.value}");
  }
}
