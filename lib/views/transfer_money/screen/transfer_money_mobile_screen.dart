part of 'transfer_money_screen.dart';

class TransferMoneyMobileScreen extends GetView<TransferMoneyController> {
  const TransferMoneyMobileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        Strings.moneyTransfer,
        showBackButton: false,
      ),
      body: Obx(
        () => controller.isLoading
            ? Loader()
            : controller.selectFromWallet.value == null ||
                    controller.selectToWallet.value == null
                ? _offlineState()
                : _bodyWidget(context),
      ),
    );
  }

  Widget _offlineState() => Center(
        child: Padding(
          padding: EdgeInsets.all(Dimensions.paddingSize),
          child: TextWidget(
            'Transfer options will appear when account data is available.',
            textAlign: TextAlign.center,
          ),
        ),
      );

  _buttonWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: Dimensions.defaultHorizontalSize,
        right: Dimensions.defaultHorizontalSize,
        bottom: Dimensions.verticalSize * 0.6,
        top: Dimensions.verticalSize * 0.2,
      ),
      child: Obx(
        () => PrimaryButton(
          title: Strings.moneyTransfer,
          disable: !controller.isFormValid.value,
          isLoading: controller.isConfirmLoading,
          onPressed: () {
            if (controller.isFormValid.value) {
              controller.transferMoneyConfirm();
            }
          },
        ),
      ),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: ListView(
        children: [
          AnimatedSection(delay: 250, child: AmountWithReceiverInfo()),
          AnimatedSection(delay: 300, child: PaymentChargeScreen()),
          AnimatedSection(delay: 350, child: _buttonWidget(context)),
        ],
      ),
    );
  }
}
