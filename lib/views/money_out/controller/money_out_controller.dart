import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/routes/routes.dart';

import '../../../base/api/model/common_success_model.dart';
import '../../../base/utils/basic_import.dart';
import '../../congratulations/model/congratulations_model.dart';
import '../../congratulations/screen/congratulations_screen.dart';
import '../model/instruction_model.dart';
import '../model/withdraw_preview_model.dart';
import '../model/withdraw_wallet_gateways_model.dart';
import '../widget/money_out_dynamic_input_field.dart';

class MoneyOutController extends GetxController {
  final amountController = TextEditingController();
  RxString baseCurrency = ''.obs;
  RxString baseCurrencyImage = ''.obs;
  RxDouble baseCurrencyRate = 0.0.obs;
  RxBool isFormValid = false.obs;
  RxDouble totalFee = 0.0.obs;
  RxDouble totalAmount = 0.0.obs;
  RxString exchangeRateText = ''.obs;
  RxString limitText = ''.obs;
  RxString chargeText = ''.obs;
  RxDouble minLimit = 0.0.obs;
  RxDouble maxLimit = 0.0.obs;
  RxDouble fixedCharge = 0.0.obs;
  RxDouble percentCharge = 0.0.obs;
  RxDouble exchangeRate = 0.0.obs;
  RxDouble wilGet = 0.0.obs;
  RxDouble totalPayable = 0.0.obs;
  RxString selectedCurrencyCode = ''.obs;

  RxDouble selectedCurrencyRate = 0.0.obs;

  Rxn<CurrencyElement> selectPaymentGateway = Rxn<CurrencyElement>();
  final List<CurrencyElement> paymentGatewayList = [];

  Rxn<UserWallet> selectUserWallet = Rxn<UserWallet>();
  final List<UserWallet> userWalletList = [];

  RxString gatewayImage = ''.obs;

  // Dynamic Input Field
  List<TextEditingController> inputFieldControllers = [];
  RxList inputFields = [].obs;
  RxList inputFileFields = [].obs;
  RxBool hasFile = false.obs;
  RxString selectType = "".obs;
  List<String> listImagePath = [];
  List<String> listFieldName = [];

  //

  @override
  void onInit() {
    amountController.addListener(_updateFormValidity);
    getMoneyOutInfo();
    super.onInit();
  }

  void _updateFormValidity() {
    isFormValid.value = amountController.text.isNotEmpty;
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late WithdrawWalletGatewaysModel _moneyOutInfo;
  WithdrawWalletGatewaysModel get moneyOutInfo => _moneyOutInfo;

  Future<WithdrawWalletGatewaysModel?> getMoneyOutInfo() async {
    return RequestProcess().request<WithdrawWalletGatewaysModel>(
      fromJson: WithdrawWalletGatewaysModel.fromJson,
      apiEndpoint: ApiEndpoint.withdrawWalletGateways,
      isLoading: _isLoading,
      onSuccess: (value) {
        _moneyOutInfo = value!;
        selectPaymentGateway.value =
            _moneyOutInfo.data.paymentGateways.first.currencies.first;

        print(_moneyOutInfo
            .data.paymentGateways.first.currencies.first.percentCharge);
        _moneyOutInfo.data.paymentGateways.forEach(
          (currency) {
            currency.currencies.forEach(
              (v) {
                paymentGatewayList.add(
                  CurrencyElement(
                    gatewayAlias: v.gatewayAlias,
                    id: v.id,
                    alias: v.alias,
                    paymentGatewayId: v.paymentGatewayId,
                    name: v.name,
                    currencyCode: v.currencyCode,
                    currencySymbol: v.currencySymbol,
                    image: v.image,
                    createdAt: v.createdAt,
                    updatedAt: v.updatedAt,
                    minLimit: v.minLimit,
                    maxLimit: v.maxLimit,
                    percentCharge: v.percentCharge,
                    fixedCharge: v.fixedCharge,
                    rate: v.rate,
                  ),
                );
              },
            );
          },
        );
        _setGatewayInfo();
        updateExchangeRateWithLimit();
      },
    );
  }

  _setGatewayInfo() {
    // var wallet = _moneyOutInfo.data.userWallets;
    // baseCurrency.value = wallet.currency;
    // baseCurrencyRate.value = wallet.rate;

    var paymentGateways = _moneyOutInfo.data.paymentGateways.first;
    selectPaymentGateway.value =
        _moneyOutInfo.data.paymentGateways.first.currencies.first;
    minLimit.value =
        double.parse(paymentGateways.currencies.first.minLimit.toString());
    maxLimit.value =
        double.parse(paymentGateways.currencies.first.maxLimit.toString());
    fixedCharge.value =
        double.parse(paymentGateways.currencies.first.fixedCharge.toString());
    percentCharge.value =
        double.parse(paymentGateways.currencies.first.percentCharge.toString());

    selectUserWallet.value = _moneyOutInfo.data.userWallets.first;
    userWalletList.assignAll(_moneyOutInfo.data.userWallets);
    selectedCurrencyRate.value =
        double.parse(_moneyOutInfo.data.userWallets.first.currency.rate);
    selectedCurrencyCode.value =
        _moneyOutInfo.data.userWallets.first.currency.code;
  }

  updateExchangeRateWithLimit() {
    var gateway = selectPaymentGateway.value!;
    exchangeRate.value = baseCurrencyRate.value * gateway.rate;
    // minLimit.value = gateway.minLimit / exchangeRate.value;
    // maxLimit.value = gateway.maxLimit / exchangeRate.value;

    exchangeRateText.value =
        '1 ${baseCurrency.value} - ${(selectPaymentGateway.value!.rate / selectedCurrencyRate.value).toStringAsFixed(2)} ${selectPaymentGateway.value!.currencyCode}';
    limitText.value =
        '${(selectPaymentGateway.value!.minLimit / selectPaymentGateway.value!.rate).toStringAsFixed(2)} ${selectedCurrencyCode.value} - ${(selectPaymentGateway.value!.maxLimit / selectPaymentGateway.value!.rate).toStringAsFixed(2)}  ${selectedCurrencyCode.value}';
    chargeText.value =
        '${fixedCharge.value.toStringAsFixed(2)} ${baseCurrency.value} + ${percentCharge.value.toStringAsFixed(0)}%';
  }

  getFee() {
    updateExchangeRateWithLimit();

    double value = double.parse(
        amountController.text.isEmpty ? '0.0' : amountController.text);
    exchangeRate.value =
        (1 / selectedCurrencyRate.value) * selectPaymentGateway.value!.rate;

    print(" test${selectPaymentGateway.value!.rate}");
    // fixedCharge.value = fixedCharge.value / exchangeRate.value;
    // percentCharge.value = (((value * selectPaymentGateway.value!.rate)/100) * percentCharge.value )/selectPaymentGateway.value!.rate;
    totalFee.value = (fixedCharge.value / exchangeRate.value) +
        ((((value * selectPaymentGateway.value!.rate) / 100) *
                percentCharge.value) /
            selectPaymentGateway.value!.rate);

    debugPrint("Will Get : ${wilGet.value.toStringAsPrecision(4)}");

    totalPayable.value = totalFee.value +
        double.parse(
            amountController.text.isEmpty ? '0.0' : amountController.text);
    debugPrint("total payable :${totalPayable.value.toStringAsPrecision(4)}");

    debugPrint(totalFee.value.toStringAsPrecision(4));
    return totalFee;
  }

  // Get preview

  final _isPreviewLoading = false.obs;
  bool get isPreviewLoading => _isPreviewLoading.value;

  late WithdrawPreviewModel _withdrawPreviewModel;
  WithdrawPreviewModel get withdrawPreviewModel => _withdrawPreviewModel;

  Future<WithdrawPreviewModel?> withdrawPreview() async {
    Map<String, dynamic> inputBody = {
      'amount': amountController.text,
      'alias': selectPaymentGateway.value!.alias,
      'user_wallet': selectUserWallet.value!.currency.code,
    };

    return RequestProcess().request<WithdrawPreviewModel>(
      fromJson: WithdrawPreviewModel.fromJson,
      apiEndpoint: ApiEndpoint.withdrawPreview,
      isLoading: _isPreviewLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _withdrawPreviewModel = value!;
        Get.toNamed(Routes.moneyOutPreview);
      },
    );
  }

  // Get Dynamic InputField
  final _isInstructionsLoading = false.obs;
  bool get isInstructionsLoading => _isInstructionsLoading.value;

  late InstructionModel _instructionModel;
  InstructionModel get instructionModel => _instructionModel;

  Future<InstructionModel?> instructionsInfoProcess() async {
    inputFieldControllers.clear();
    inputFields.clear();
    inputFileFields.clear();
    listImagePath.clear();
    listFieldName.clear();

    return RequestProcess().request<InstructionModel>(
      fromJson: InstructionModel.fromJson,
      apiEndpoint: ApiEndpoint.withdrawGatewayInputFields,
      isLoading: _isInstructionsLoading,
      queryParams: {
        'currency': selectPaymentGateway.value!.alias,
      },
      onSuccess: (value) {
        _instructionModel = value!;
        var data = _instructionModel.data.inputFields;

        moneyOutDynamicInputField(
          data: data,
          inputFieldControllers: inputFieldControllers,
          inputFields: inputFields,
          inputFileFields: inputFileFields,
          hasFile: hasFile,
          selectType: selectType,
        );
        Get.toNamed(Routes.instructionsFieldWidget);
      },
    );
  }

  final _isMoneyOutLoading = false.obs;
  bool get isMoneyOutLoading => _isMoneyOutLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> withdrawConfirm() async {
    Map<String, String> inputBody = {
      'gateway_currency': selectPaymentGateway.value!.alias,
      'amount': amountController.text,
      'wallet_currency': selectUserWallet.value!.currency.code,
    };

    final data = _instructionModel.data.inputFields;
    for (int i = 0; i < data.length; i += 1) {
      if (data[i].type != 'file') {
        inputBody[data[i].name] = inputFieldControllers[i].text;
      }
    }

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.withdrawSubmit,
      isLoading: _isMoneyOutLoading,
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
      type: Strings.withdraw,
      amount: num.tryParse(amountController.text.replaceAll(',', '')),
    );

    Get.to(
      () => CongratulationsScreen(),
      arguments: congratulation,
    );
  }
}
