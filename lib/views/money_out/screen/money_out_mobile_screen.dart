part of 'money_out_screen.dart';

class MoneyOutMobileScreen extends GetView<MoneyOutController> {
  const MoneyOutMobileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
          appBar: CustomAppBar(Strings.withdraw),
          body: controller.isLoading ? Loader() : _bodyWidget(context),
          bottomNavigationBar: _buttonWidget(context)),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: ListView(
        children: [
          MoneyOutAmountWidget(),
          MoneyOutPaymentGateway(),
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
      child: PrimaryButton(
        title: Strings.withdraw,
        disable: !controller.isFormValid.value,
        isLoading: controller.isInstructionsLoading,
        onPressed: () {
          if (controller.isFormValid.value) {
            controller.instructionsInfoProcess();
            // checkKycStatus(
            //   onSuccess: () {
            //     controller.onWithdraw;
            //   },
            // );
          }
        },
      ),
    );
  }
}
