part of '../screen/exchange_money_screen.dart';

class ExchangePreview extends GetView<ExchangeMoneyController> {
  ExchangePreview({Key? key}) : super(key: key);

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
    var data = controller.exchangeMoneyPreviewModel.data;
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
              keys:
                  "${controller.exchangeFromController.text} ${data.info.toCurrency}",
              value: "${data.info.totalCharge} ${data.info.toCurrency}",
              keyStyle: TypographyStyle.bodyMedium,
              valueStyle: TypographyStyle.bodyMedium,
              fontWeight: FontWeight.w500,
            ),
            DividerWidget(),
            DoubleSideTextWidget(
              keys: Strings.conversionAmount,
              value: "${data.info.willGet} ${data.info.toCurrency}",
              valueStyle: TypographyStyle.bodyMedium,
            ),
            DividerWidget(),
            DoubleSideTextWidget(
              keys: Strings.fromCurrency,
              value: Strings.toCurrency,
            ),
            DoubleSideTextWidget(
              keys: "${data.info.fromCurrency}",
              value: "${data.info.toCurrency}",
              keyStyle: TypographyStyle.bodyMedium,
              valueStyle: TypographyStyle.bodyMedium,
              fontWeight: FontWeight.w500,
            ),
            DividerWidget(),
            DoubleSideTextWidget(
              keys: Strings.totalPayableAmount,
              value:
                  "${data.info.amount} ${controller.selectUserWalletFromCurrencyCode}",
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
            isLoading: controller.isConfirmLoading,
            onPressed: () {
              controller.exchangeMoneyConfirm();
            },
          ),
        ],
      ),
    );
  }
}
