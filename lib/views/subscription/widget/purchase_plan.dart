part of '../screen/subscription_screen.dart';

class PurchasePlan extends GetView<SubscriptionController> {
  const PurchasePlan({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(Strings.purchasePlan),
      body: _bodyWidget(context),
    );
  }

  _bodyWidget(BuildContext context) {
    return Column(
      children: [
        _preview(context),
        _buttonWidget(context),
      ],
    );
  }

  _preview(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.defaultHorizontalSize,
      ),
      child: Card(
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
            mainAxisSize: mainMin,
            children: [
              DoubleSideTextWidget(
                keys: Strings.amount,
                value: Strings.wallet,
              ),
              DoubleSideTextWidget(
                keys:
                    "${controller.getPackageByIndex(controller.selectedToggleIndex.value)!.monthlyPrice} ${controller.defaultCurrency.value!.symbol}",
                value: "",
                keyStyle: TypographyStyle.bodyMedium,
                valueStyle: TypographyStyle.bodyMedium,
                fontWeight: FontWeight.w500,
                rightWidget: Container(
                  width: MediaQuery.of(context).size.width * 0.2,
                  child: CustomDropDown<UserWallet>(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                      border: Border.all(
                        width: 0.5,
                      ),
                    ),
                    // labelColor: Colors.white,
                    // dropdownIconColor: Colors.white,
                    itemsList: controller.userWalletList,
                    fieldPadding: EdgeInsets.zero,
                    subtitle: '',
                    selectMethod:
                        controller.selectUserWallet.value!.currency.code.obs,
                    inputBoxHeight: Dimensions.inputBoxHeight * 0.5,
                    onChanged: (v) {
                      controller.selectUserWallet.value = v;
                      controller.selectedCardCode.value = v!.currency.code;
                    },
                  ),
                ),
              ),
              DividerWidget(),
              Obx(
                () => DoubleSideTextWidget(
                  keys: Strings.totalPayableAmount,
                  value:
                      "${double.parse(controller.getPackageByIndex(controller.selectedToggleIndex.value)!.monthlyPrice.toString())} ${controller.selectedCardCode}",
                  valueStyle: TypographyStyle.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _buttonWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: Dimensions.defaultHorizontalSize,
        right: Dimensions.defaultHorizontalSize,
        bottom: Dimensions.verticalSize * 0.4,
        top: Dimensions.verticalSize * 0.2,
      ),
      child: Obx(
        () => PrimaryButton(
          title: Strings.purchasePlan,
          isLoading: controller.isPurchasePlanLoading,
          onPressed: () {
            controller.purchasePlanProcess();
          },
        ),
      ),
    );
  }
}
