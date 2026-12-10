part of 'exchange_money_screen.dart';

class ExchangeMoneyMobileScreen extends GetView<ExchangeMoneyController> {
  const ExchangeMoneyMobileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: const CustomAppBar(Strings.exchangeMoney),
        body: controller.isInfoLoading ? Loader() : _bodyWidget(context),
        bottomNavigationBar: controller.isConfirmLoading
            ? Container(
                height: Dimensions.heightSize * 3,
                margin: EdgeInsets.symmetric(
                  vertical: Dimensions.verticalSize,
                ),
                child: Loader(),
              )
            : (controller.isInfoLoading ? null : _buttonWidget(context)),
      ),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          ExchangeInput(),
          if (controller.isPreviewShow.value) ...[
            ExchangeSummary(),
          ],
        ],
      ),
    );
  }

  _buttonWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: Dimensions.defaultHorizontalSize,
        right: Dimensions.defaultHorizontalSize,
        bottom: Dimensions.verticalSize,
        top: Dimensions.verticalSize * 0.2,
      ),
      child: controller.isConfirmLoading
          ? Loader()
          : PrimaryButton(
              title: Strings.exchangeMoney,
              disable: !controller.isFormValid.value,
              onPressed: () {
                if (controller.isFormValid.value) {
                  controller.exchangeMoneyConfirm();
                }
              },
            ),
    );
  }
}
