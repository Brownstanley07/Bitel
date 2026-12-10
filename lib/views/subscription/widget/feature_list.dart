part of '../screen/subscription_screen.dart';

class FeatureList extends GetView<SubscriptionController> {
  const FeatureList({super.key, required this.index, required this.pkg});
  final int index;
  final Package pkg;

  @override
  Widget build(BuildContext context) {
    var packages = pkg;
    return Obx(
      () => Column(
        crossAxisAlignment: crossStart,
        children: [
          _featureWidget(Strings.cardLimit, packages.cardLimit.toString(),
              isCur: false),
          _featureWidget(Strings.universalFee,
              packages.universalCardFee.toStringAsFixed(2)),
          _featureWidget(
              Strings.platinumFee, packages.platinumCardFee.toStringAsFixed(2)),
          _featureWidget(Strings.depositFee,
              "${packages.depositFee.toStringAsFixed(2)} ${controller.defaultCurrency.value!.symbol} + ${packages.depositPercentFee.toStringAsFixed(2)}%",
              isCur: false),
          _featureWidget(Strings.withdrawFee,
              "${packages.withdrawFee.toStringAsFixed(2)} ${controller.defaultCurrency.value!.symbol} + ${packages.withdrawPercentFee.toStringAsFixed(2)}%",
              isCur: false),
          _featureWidget(Strings.dailyTransactionLimit,
              packages.dailyLimit.toStringAsFixed(2)),
          _featureWidget(Strings.monthlyTransactionLimit,
              packages.monthlyLimit.toStringAsFixed(2)),
          if (packages.extraFeature.isNotEmpty) Sizes.height.v10,
          if (packages.extraFeature.isNotEmpty)
            GestureDetector(
              onTap: () {},
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: CustomColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: mainSpaceBet,
                  children: [
                    TextWidget(
                      Strings.extraFeatures,
                      typographyStyle: TypographyStyle.titleSmall,
                      fontWeight: FontWeight.bold,
                      color: CustomColor.primary,
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: CustomColor.primary,
                      size: 20,
                    )
                  ],
                ),
              ),
            ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: Column(
              children: [
                if (packages.extraFeature.isNotEmpty)
                  ...List.generate(packages.extraFeature.length, (index) {
                    return _featureWidget(packages.extraFeature[index], "",
                        isCur: false);
                  })
              ],
            ),
          ),
        ],
      ),
    );
  }

  _featureWidget(String title, String value, {bool isCur = true}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.paddingSize * 0.2,
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: CustomColor.secondary),
          Sizes.width.v10,
          Expanded(
            child: Row(
              children: [
                TextWidget(
                  title,
                  typographyStyle: TypographyStyle.labelSmall,
                ),
                FittedBox(
                  child: TextWidget(
                    isCur
                        ? ':' +
                            ' ' +
                            value +
                            " " +
                            controller.defaultCurrency.value!.symbol
                        : ':' + ' ' + value,
                    typographyStyle: TypographyStyle.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
