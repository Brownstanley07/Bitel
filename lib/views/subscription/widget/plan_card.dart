part of '../screen/subscription_screen.dart';

class PlanCard extends GetView<SubscriptionController> {
  final String title;
  final int index;
  final Package pkg;

  const PlanCard({
    super.key,
    required this.title,
    required this.index,
    required this.pkg,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Obx(
          () => AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(Dimensions.paddingSize),
            width: MediaQuery.of(context).size.width * 0.85,
            height: MediaQuery.of(context).size.height * 0.65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radius * 2),
              color: CustomColor.whiteColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  offset: const Offset(0, 8),
                  blurRadius: 20,
                )
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: crossStart,
                children: [
                  Center(
                    child: TextWidget(
                      title.toUpperCase(),
                      typographyStyle: TypographyStyle.titleMedium,
                      fontWeight: FontWeight.bold,
                      color: CustomColor.secondary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Divider(color: CustomColor.primary.withValues(alpha: 0.1)),
                  Sizes.height.v10,
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TextWidget(
                          controller.defaultCurrency.value!.symbol,
                          typographyStyle: TypographyStyle.titleLarge,
                          fontWeight: FontWeight.bold,
                          color: CustomColor.primary,
                        ),
                        TextWidget(
                          index == 1
                              ? pkg.monthlyPrice.toStringAsFixed(0)
                              : pkg.yearlyPrice.toStringAsFixed(0),
                          typographyStyle: TypographyStyle.displayLarge,
                          fontWeight: FontWeight.w800,
                          color: CustomColor.primary,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: TextWidget(
                            index == 1 ? '/mo' : '/yr',
                            typographyStyle: TypographyStyle.bodyMedium,
                            fontWeight: FontWeight.w600,
                            color: CustomColor.secondary.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Sizes.height.v20,
                  FeatureList(
                    index: index,
                    pkg: pkg,
                  ),
                  Sizes.height.v20,
                  controller.isPurchached(pkg.id)
                      ? PrimaryButton(
                          title: Strings.alreadyPurchased,
                          onPressed: () {
                            controller.selectedToggleIndex.value = 0;
                          },
                          fontWeight: FontWeight.bold,
                          buttonColor:
                              CustomColor.secondary.withValues(alpha: 0.1),
                          buttonTextColor: CustomColor.secondary,
                        )
                      : PrimaryButton(
                          title: Strings.purchasePlan,
                          onPressed: () {
                            controller.selectedPlanId.value = pkg.id.toString();
                            Get.toNamed(Routes.purchasePlan);
                          },
                          fontWeight: FontWeight.bold,
                        ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
