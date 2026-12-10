import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/money_out/controller/money_out_controller.dart';

import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/divider.dart';
import '../../../base/widgets/double_side_text_widget.dart';
import '../model/withdraw_wallet_gateways_model.dart';

class MoneyOutPaymentGateway extends StatelessWidget {
  MoneyOutPaymentGateway({super.key});
  final controller = Get.put(MoneyOutController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.defaultHorizontalSize,
      ),
      child: Column(
        children: [
          _paymentGateway(),
          _previewWidget(),
        ],
      ),
    );
  }

  _paymentGateway() {
    return Obx(
      () => Column(
        children: [
          CustomDropDown<CurrencyElement>(
            inputBoxHeight: Dimensions.inputBoxHeight * 0.95,
            fieldPadding: EdgeInsets.symmetric(
              horizontal: Dimensions.horizontalSize * 0.7,
              vertical: Dimensions.verticalSize * 0.4,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              color: CustomColor.whiteColor,
            ),
            itemsList: controller.paymentGatewayList,
            label: Strings.selectPaymentGateway,
            selectMethod: controller.selectPaymentGateway.value!.name.obs,
            onChanged: (v) {
              print("******");
              controller.selectPaymentGateway.value = v;

              controller.percentCharge.value =
                  double.parse(v!.percentCharge.toString());
              print(controller.percentCharge.value);
              controller.fixedCharge.value =
                  double.parse(v.fixedCharge.toString());
              controller.updateExchangeRateWithLimit();
              print("Heyyy");

              print(controller.selectPaymentGateway.value!.rate);
              print(controller.selectedCurrencyRate.value);

              controller.getFee();
              // controller.getFee(
              //   rate: v!.rate,
              // );
            },
          ),
        ],
      ),
    );
  }

  _previewWidget() {
    return Obx(
      () => !controller.isFormValid.value
          ? Container()
          : Card(
              elevation: 0,
              margin: EdgeInsets.symmetric(
                vertical: Dimensions.verticalSize * 0.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.radius * 2),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.defaultHorizontalSize,
                  vertical: Dimensions.verticalSize,
                ),
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    TextWidget(
                      Strings.transactionPreview,
                      typographyStyle: TypographyStyle.titleMedium,
                      fontWeight: FontWeight.w500,
                    ),
                    DividerWidget(),
                    DoubleSideTextWidget(
                      keys: Strings.amount,
                      value: Strings.charge,
                    ),
                    DoubleSideTextWidget(
                      keys:
                          "${double.parse(controller.amountController.text.isEmpty ? '0.0' : controller.amountController.text).toStringAsFixed(2)} ${controller.selectedCurrencyCode.value}",
                      value:
                          "${controller.totalFee.value.toStringAsFixed(2)} ${controller.selectedCurrencyCode.value}",
                      keyStyle: TypographyStyle.bodyMedium,
                      valueStyle: TypographyStyle.bodyMedium,
                      fontWeight: FontWeight.w500,
                    ),
                    DividerWidget(),
                    DoubleSideTextWidget(
                      keys: Strings.gateway,
                      value: Strings.totalPayableAmount,
                    ),
                    DoubleSideTextWidget(
                      keys: controller.selectPaymentGateway.value!.name,
                      value:
                          "${controller.totalPayable.value.toStringAsFixed(2)} ${controller.selectedCurrencyCode.value}",
                      keyStyle: TypographyStyle.bodyMedium,
                      valueStyle: TypographyStyle.bodyMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
