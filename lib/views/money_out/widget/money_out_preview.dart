import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/divider.dart';
import '../../../base/widgets/double_side_text_widget.dart';
import '../controller/money_out_controller.dart';

class MoneyOutPreview extends StatelessWidget {
  MoneyOutPreview({super.key});
  final controller = Get.put(MoneyOutController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(Strings.preview),
      body: _bodyWidget(context),
    );
  }

  _bodyWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.defaultHorizontalSize,
      ),
      child: Column(
        children: [
          _preview(),
          _buttonWidget(),
        ],
      ),
    );
  }

  _preview() {
    var data = controller.withdrawPreviewModel.data;
    return Card(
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
          children: [
            DoubleSideTextWidget(
              keys: Strings.amount,
              value: Strings.charge,
            ),
            DoubleSideTextWidget(
              keys: "${controller.amountController.text} ${data.userWallet}",
              value:
                  "${double.parse(data.totalCharge).toStringAsFixed(2)} ${data.userWallet}",
              keyStyle: TypographyStyle.bodyMedium,
              valueStyle: TypographyStyle.bodyMedium,
              fontWeight: FontWeight.w500,
            ),
            DividerWidget(),
            DoubleSideTextWidget(
              keys: Strings.gateway,
              value: Strings.willGet,
            ),
            DoubleSideTextWidget(
              keys: controller.selectPaymentGateway.value!.name,
              value: "${controller.amountController.text} ${data.userWallet}",
              keyStyle: TypographyStyle.bodyMedium,
              valueStyle: TypographyStyle.bodyMedium,
              fontWeight: FontWeight.w500,
            ),
            DividerWidget(),
            Column(
              children: List.generate(
                  controller.instructionModel.data.inputFields.length, (i) {
                final field = controller.instructionModel.data.inputFields[i];
                if (field.type == 'file') return const SizedBox();

                return Column(
                  children: [
                    DoubleSideTextWidget(
                      keys: field.label,
                      value: controller.inputFieldControllers[i].text,
                      valueStyle: TypographyStyle.bodyMedium,
                    ),
                    DividerWidget(),
                  ],
                );
              }),
            ),
            DoubleSideTextWidget(
              keys: Strings.totalPayableAmount,
              value:
                  "${double.parse(data.totalPayable).toStringAsFixed(2)} ${data.userWallet}",
              valueStyle: TypographyStyle.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  _buttonWidget() {
    return Obx(
      () => Column(
        children: [
          PrimaryButton(
            title: Strings.confirm,
            isLoading: controller.isMoneyOutLoading,
            onPressed: () {
              controller.withdrawConfirm();
            },
          ),
        ],
      ),
    );
  }
}
