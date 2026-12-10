import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/add_money/controller/add_money_controller.dart';
import 'package:r_dotted_line_border/r_dotted_line_border.dart';

import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/input_formater.dart';
import '../model/add_money_info_model.dart';

class AmountWithReceipt extends StatelessWidget {
  AmountWithReceipt({super.key});
  final controller = Get.put(AddMoneyController());
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.defaultHorizontalSize,
        ),
        child: Column(
          children: [
            _amountField(),
            _receiptWidget(context),
          ],
        ),
      ),
    );
  }

  _amountField() {
    return PrimaryInputWidget(
      controller: controller.amountController,
      label: Strings.amount,
      hintText: '0.00',
      skipEnterText: true,
      textInputType: TextInputType.number,
      showBorderSide: true,
      suffixIconPadding: EdgeInsets.zero,
      suffixIcon: Container(
        width: Dimensions.widthSize * 9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(Dimensions.radius * 1.2),
            bottomRight: Radius.circular(Dimensions.radius * 1.2),
          ),
          color: CustomColor.primary,
        ),
        child: CustomDropDown<UserWallet>(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(Dimensions.radius * 1.2),
              bottomRight: Radius.circular(Dimensions.radius * 1.2),
            ),
            color: CustomColor.primary,
          ),
          methodTypo: TypographyStyle.bodyMedium,
          iconSize: Dimensions.iconSizeDefault,
          dropdownIconColor: CustomColor.whiteColor,
          itemsList: controller.userWalletList,
          fieldPadding: EdgeInsets.only(
            left: Dimensions.widthSize,
            right: Dimensions.widthSize,
          ),
          labelColor: CustomColor.whiteColor,
          subtitle: '',
          selectMethod:
              (controller.selectUserWallet.value?.currency.code ?? 'NGN').obs,
          inputBoxHeight: Dimensions.inputBoxHeight * 0.8,
          onChanged: (v) {
            if (v == null) return;
            controller.selectUserWallet.value = v;
            controller.selectedGatewayCurrencyCode.value = v.currency.code;
            controller.selectedCurrencyRate.value =
                double.tryParse(v.currency.rate) ?? 1.0;
            controller.getCharge();
          },
        ),
      ),
      inputFormatters: [
        DecimalTextInputFormatter(decimalRange: 2),
      ],
      onChanged: (v) {
        controller.getCharge();
      },
    );
  }

  _receiptWidget(BuildContext context) {
    return
        // !controller.isFormValid.value
        //     ? Container()
        //     :
        Padding(
      padding: EdgeInsets.only(
        top: Dimensions.verticalSize * 0.4,
      ),
      child: Stack(
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.horizontalSize * 0.55,
                vertical: Dimensions.verticalSize * 0.5,
              ),
              child: Column(
                children: [
                  _limitWidget(
                    label: Strings.exchangeRate,
                    text: controller.exchangeRateText.value,
                  ),
                  _limitWidget(
                    label: Strings.limit,
                    text: controller.limitText.value,
                  ),
                  _limitWidget(
                    showDotLine: false,
                    label: Strings.charge,
                    text: controller.chargeText.value,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _limitWidget({
    bool showDotLine = true,
    required String label,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: crossStart,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: Dimensions.verticalSize * 0.05,
          ),
          child: Column(
            mainAxisAlignment: mainStart,
            children: [
              CircleAvatar(
                backgroundColor:
                    CustomColor.disableColor.withValues(alpha: 0.2),
                radius: Dimensions.radius * 0.7,
                child: Icon(
                  Icons.remove_rounded,
                  size: Dimensions.iconSizeSmall,
                  color: CustomColor.typography.withValues(alpha: 0.7),
                ),
              ),
              if (showDotLine)
                Container(
                  height: Dimensions.heightSize * 1.3,
                  width: 1.8,
                  decoration: BoxDecoration(
                    border: RDottedLineBorder(
                      dottedLength: 4,
                      dottedSpace: 1.2,
                      left: BorderSide(
                        color: CustomColor.disableColor,
                        width: 1.8,
                      ),
                    ),
                  ),
                )
            ],
          ),
        ),
        Sizes.width.v10,
        Row(
          crossAxisAlignment: crossStart,
          mainAxisAlignment: mainStart,
          children: [
            TextWidget(
              label,
              typographyStyle: TypographyStyle.labelMedium,
              colorShade: ColorShade.lowThirty,
              fontWeight: FontWeight.w400,
            ),
            Sizes.width.v5,
            TextWidget(
              text,
              typographyStyle: TypographyStyle.labelMedium,
              fontWeight: FontWeight.w400,
            ),
          ],
        ),
      ],
    );
  }
}
