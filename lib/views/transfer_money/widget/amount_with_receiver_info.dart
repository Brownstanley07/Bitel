import 'package:dynamic_languages/dynamic_languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../base/utils/basic_import.dart';
import '../../../../base/widgets/input_formater.dart';
import '../../../base/api/services/basic_services.dart';
import '../controller/transfer_money_controller.dart';
import '../model/transfer_money_charge_info_model.dart';

class AmountWithReceiverInfo extends StatelessWidget {
  AmountWithReceiverInfo({super.key});
  final controller = Get.put(TransferMoneyController());
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.defaultHorizontalSize,
      ),
      child: Column(
        children: [
          _transferFromWidget(context),
          _amountField(),
          _receiverInputField(),
        ],
      ),
    );
  }

  _amountField() {
    return PrimaryInputWidget(
      controller: controller.amountController,
      label: Strings.amount,
      hintText: '0.00',
      textInputType: TextInputType.number,
      showBorderSide: true,
      skipEnterText: true,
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
        child: Obx(
          () => CustomDropDown<Currency>(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(Dimensions.radius * 1.2),
                bottomRight: Radius.circular(Dimensions.radius * 1.2),
              ),
              color: CustomColor.primary,
            ),
            labelColor: Colors.white,
            dropdownIconColor: Colors.white,
            itemsList: controller.toWalletList,
            fieldPadding: EdgeInsets.only(left: 5, right: 10),
            subtitle: '',
            selectMethod: controller.selectToWallet.value!.code.obs,
            inputBoxHeight: Dimensions.inputBoxHeight * 0.8,
            onChanged: (v) {
              controller.selectToWallet.value = v;
              controller.selectUserWalletRate.value = double.parse(v!.rate);

              controller.getFee();
            },
          ),
        ),
      ),
      inputFormatters: [
        SafeDecimalInputFormatter(decimalRange: 5),
      ],
      onChanged: (v) {
        controller.getFee();
        controller.amount.value = double.parse(v.isEmpty ? '0.0' : v);
      },
    );
  }

  _transferFromWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: Dimensions.verticalSize * 0.4,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Obx(
            () => CustomDropDown<UserWallet>(
              inputBoxHeight: Dimensions.inputBoxHeight * 1.5,
              fieldPadding: EdgeInsets.symmetric(
                horizontal: Dimensions.horizontalSize * 0.7,
                vertical: Dimensions.verticalSize * 0.4,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
                color: CustomColor.whiteColor,
              ),
              isBottomSheet: true,
              leading: CircleAvatar(
                radius: Dimensions.radius * 3,
                backgroundColor: CustomColor.disableColor,
                backgroundImage: NetworkImage(
                    "${controller.imagePath.value}${controller.selectFromWallet.value!.currency.flag}"),
              ),
              itemsList: controller.fromWalletList,
              // label: Strings.fromWallet,
              labelColor: CustomColor.primary,
              subtitle:
                  "${double.parse(controller.selectFromWallet.value!.balance).toStringAsFixed(2)} ${controller.selectFromWallet.value!.currency.code}",
              secondarySubtitle:
                  "1 ${BasicServices.baseCur.value!.code} - ${double.parse(controller.selectFromWallet.value!.currency.rate).toStringAsFixed(2)} ${controller.selectFromWallet.value!.currency.code}",
              subtitleStyle: TypographyStyle.labelMedium,
              selectMethod:
                  controller.selectFromWallet.value!.currency.name.obs,
              onChanged: (v) {
                controller.selectFromWallet.value = v;

                controller.selectPaymentGateway.value =
                    double.parse(v!.currency.rate);

                print("Checkk : ${controller.selectPaymentGateway.value}");

                controller.getFee();
              },
            ),
          ),
        ],
      ),
    );
  }

  _receiverInputField() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.only(
          top: Dimensions.verticalSize * 0.5,
        ),
        child: Column(
          children: [
            PrimaryInputWidget(
              controller: controller.receiverEmailController,
              label: Strings.receiverEmail,
              hintText: Strings.receiverEmail,
              textInputType: TextInputType.emailAddress,
              showBorderSide: true,
              onChanged: (v) {
                controller.receiverEmail.value = v;
                Future.delayed(
                    Duration(seconds: 2), () => controller.checkReceiver());
              },
              inputFormatters: emailInputFormatters,
              suffixIcon: Row(
                mainAxisSize: mainMin,
                children: [
                  if (controller.availableReceiverStatus.value != (-1))
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: child,
                        );
                      },
                      child: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.all(
                          Dimensions.paddingSize * 0.06,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.availableReceiverStatus.value == 1
                              ? Colors.green
                              : Colors.red,
                        ),
                        child: Icon(
                          controller.availableReceiverStatus.value == 1
                              ? Icons.check_rounded
                              : Icons.close_rounded,
                          color: Colors.white,
                          size: Dimensions.iconSizeDefault * 0.8,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Sizes.height.betweenInputBox,
            PrimaryInputWidget(
              controller: controller.remarkController,
              label: Strings.remarks,
              hintText: Strings.writeHere,
              optionalText: '(Optional)',
              textInputType: TextInputType.emailAddress,
              showBorderSide: true,
              skipEnterText: true,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  final List<TextInputFormatter> emailInputFormatters = [
    FilteringTextInputFormatter.deny(RegExp(r'\s')), // no spaces
  ];
}
