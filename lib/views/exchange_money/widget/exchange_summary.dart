part of '../screen/exchange_money_screen.dart';

class ExchangeSummary extends GetView<ExchangeMoneyController> {
  const ExchangeSummary({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Card(
        elevation: 0,
        margin: EdgeInsets.symmetric(
          vertical: Dimensions.verticalSize * 0.8,
          horizontal: Dimensions.defaultHorizontalSize,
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
                keys: Strings.fromWallet,
                value: Strings.toExchange,
              ),
              DoubleSideTextWidget(
                keys: controller.selectUserWallet.value!.currency.code,
                value: controller.selectReceiverCurrency.value!.code,
                keyStyle: TypographyStyle.bodyMedium,
                valueStyle: TypographyStyle.bodyMedium,
                fontWeight: FontWeight.w500,
              ),
              DividerWidget(),
              DoubleSideTextWidget(
                keys: Strings.amount,
                value: Strings.charge,
              ),
              DoubleSideTextWidget(
                keys:
                    "${controller.amount.value.toStringAsFixed(2)} ${controller.selectUserWalletFromCurrencyCode}",
                value:
                    "${controller.totalCharge.value.toStringAsFixed(2)} ${controller.selectUserWalletFromCurrencyCode}",
                keyStyle: TypographyStyle.bodyMedium,
                valueStyle: TypographyStyle.bodyMedium,
                fontWeight: FontWeight.w500,
              ),
              DividerWidget(),
              DoubleSideTextWidget(
                keys: Strings.willGet,
                value: Strings.totalPayable,
              ),
              DoubleSideTextWidget(
                keys:
                    "${controller.willGet.value.toStringAsFixed(2)} ${controller.selectReceiverCurrency.value!.code}",
                value:
                    "${controller.totalPayable.value.toStringAsFixed(2)} ${controller.selectUserWalletFromCurrencyCode}",
                keyStyle: TypographyStyle.bodyMedium,
                valueStyle: TypographyStyle.bodyMedium,
                fontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
      ).skeletonizer(enabled: controller.isPreviewLoading.obs),
    );
  }
}
