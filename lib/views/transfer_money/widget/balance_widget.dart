import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/api/services/basic_services.dart';
import 'package:ibanking/base/utils/basic_import.dart';
import '../controller/transfer_money_controller.dart';

class BalanceWidget extends StatelessWidget {
  BalanceWidget({super.key});
  final controller = Get.put(TransferMoneyController());
  @override
  Widget build(BuildContext context) {
    return _bodyWidget(context);
  }

  _bodyWidget(BuildContext context) {
    return Card(
      elevation: 0,
      margin:
          EdgeInsets.symmetric(horizontal: Dimensions.defaultHorizontalSize),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Dimensions.defaultHorizontalSize,
            vertical: Dimensions.verticalSize * 0.7),
        child: Obx(
          () => Column(
            crossAxisAlignment: crossStart,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: Dimensions.radius * 3,
                    backgroundColor: CustomColor.disableColor,
                    backgroundImage: NetworkImage(
                        "${controller.imagePath.value}${controller.selectFromWallet.value!.currency.flag}"),
                  ),
                  Sizes.width.v15,
                  Column(
                    crossAxisAlignment: crossStart,
                    children: [
                      TextWidget(
                        "${double.parse(controller.selectFromWallet.value!.balance).toStringAsFixed(2)} ${controller.selectFromWallet.value!.currency.code}",
                        color: CustomColor.primary,
                      ),
                      TextWidget(
                        Strings.availableBalance,
                        typographyStyle: TypographyStyle.labelMedium,
                      ),
                      TextWidget(
                        "1 ${BasicServices.baseCur.value!.code} - ${double.parse(controller.selectFromWallet.value!.currency.rate).toStringAsFixed(2)} ${controller.selectFromWallet.value!.currency.code}",
                        typographyStyle: TypographyStyle.labelSmall,
                        color: CustomColor.currencyColor,
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
