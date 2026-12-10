part of '../screen/subscription_screen.dart';

class ActivePlanWidget extends GetView<SubscriptionController> {
  const ActivePlanWidget({Key? key, required this.pkg, required this.index})
      : super(key: key);
  final UserSubscription pkg;
  final int index;

  @override
  Widget build(BuildContext context) {
    var packages = pkg.package;
    var price = pkg.type == "monthly"
        ? pkg.package.monthlyPrice
        : pkg.type == "free"
            ? Strings.free
            : pkg.package.yearlyPrice;
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(Dimensions.paddingSize),
            width: MediaQuery.of(context).size.width * 0.85,
            height: MediaQuery.of(context).size.height * 0.65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radius * 2),
              color: CustomColor.whiteColor,
              border: Border.all(color: CustomColor.primary, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: CustomColor.primary.withValues(alpha: 0.15),
                  offset: const Offset(0, 8),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Obx(
              () => SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    Center(
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                            color: CustomColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20)),
                        child: TextWidget(
                          Strings.active.toUpperCase(),
                          typographyStyle: TypographyStyle.labelSmall,
                          fontWeight: FontWeight.bold,
                          color: CustomColor.primary,
                        ),
                      ),
                    ),
                    Sizes.height.v10,
                    Center(
                      child: TextWidget(
                        packages.title.toUpperCase(),
                        typographyStyle: TypographyStyle.titleMedium,
                        fontWeight: FontWeight.bold,
                        color: CustomColor.secondary,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Sizes.height.v10,
                    Center(
                      child: TextWidget(
                        pkg.type == "free"
                            ? pkg.type.capitalizeFirst!
                            : "${controller.defaultCurrency.value!.symbol} $price / ${pkg.type.capitalizeFirst}",
                        typographyStyle: TypographyStyle.titleLarge,
                        fontWeight: FontWeight.w800,
                        color: CustomColor.primary,
                      ),
                    ),
                    Divider(
                        color: CustomColor.secondary.withValues(alpha: 0.1),
                        height: 30),
                    Column(
                      children: [
                        _featureWidget(
                            Strings.type, pkg.type.capitalizeFirst ?? "",
                            isCur: false),
                        _featureWidget(
                            Strings.cardLimit, packages.cardLimit.toString(),
                            isCur: false),
                        _expandedWidget(packages),
                      ],
                    ),
                    if (pkg.expiryDate != null) Sizes.height.v10,
                    if (pkg.expiryDate != null)
                      CountdownWidget(targetDate: pkg.expiryDate!),
                    if (pkg.type != "free") Sizes.height.v15,
                    if (pkg.type != "free")
                      pkg.status == 1
                          ? PrimaryButton(
                              title: Strings.cancel,
                              isLoading: controller.isPackageCancelLoading,
                              buttonColor: Colors.red.withValues(alpha: 0.1),
                              buttonTextColor: Colors.red,
                              onPressed: () {
                                controller.subscriptionId.value =
                                    pkg.id.toString();
                                controller.cancelPackage();
                              })
                          : Obx(
                              () => PrimaryButton(
                                  title: Strings.renewPlan,
                                  isLoading: controller.isUpgradePlanLoading,
                                  onPressed: () {
                                    controller.subscriptionId.value =
                                        pkg.id.toString();
                                    controller.type.value = pkg.type;
                                    controller.upgradePlanProcess();
                                  }),
                            ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _expandedWidget(Package packages) {
    return AnimatedContainer(
        duration: Duration(milliseconds: 300),
        child: Column(
          children: [
            _featureWidget(Strings.universalFee,
                packages.universalCardFee.toStringAsFixed(2)),
            _featureWidget(Strings.platinumFee,
                packages.platinumCardFee.toStringAsFixed(2)),
            _featureWidget(Strings.depositFee,
                "${packages.depositFee.toStringAsFixed(2)} ${controller.defaultCurrency.value!.symbol} + ${packages.depositPercentFee.toStringAsFixed(2)}%",
                isCur: false),
            _featureWidget(Strings.withdrawFee,
                "${packages.withdrawFee.toStringAsFixed(2)} ${controller.defaultCurrency.value!.symbol} + ${packages.withdrawPercentFee.toStringAsFixed(2)}%",
                isCur: false),
            _featureWidget(Strings.transactionLimit,
                "${packages.minLimit.toStringAsFixed(2)} - ${packages.maxLimit.toStringAsFixed(2)}"),
            _featureWidget(Strings.dailyTransactionLimit,
                packages.dailyLimit.toStringAsFixed(2)),
            _featureWidget(Strings.monthlyTransactionLimit,
                packages.monthlyLimit.toStringAsFixed(2)),
          ],
        ));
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
                TextWidget(
                  isCur
                      ? ':' +
                          ' ' +
                          value +
                          " " +
                          controller.defaultCurrency.value!.symbol
                      : ':' + ' ' + value,
                  typographyStyle: TypographyStyle.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
