part of '../screen/subscription_screen.dart';

class TabWidget extends GetView<SubscriptionController> {
  const TabWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: 200,
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: Dimensions.defaultHorizontalSize),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Obx(
            () => Container(
              decoration: BoxDecoration(
                color: CustomColor.whiteColor,
                borderRadius: BorderRadius.circular(Dimensions.radius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  )
                ],
              ),
              child: ToggleButtons(
                selectedColor: CustomColor.whiteColor,
                color: CustomColor.secondary,
                fillColor: CustomColor.primary,
                renderBorder: false,
                isSelected: [
                  controller.selectedToggleIndex.value == 0,
                  controller.selectedToggleIndex.value == 1,
                  controller.selectedToggleIndex.value == 2,
                ],
                borderRadius: BorderRadius.circular(Dimensions.radius),
                onPressed: (index) {
                  controller.selectedToggleIndex.value = index;
                },
                children: [
                  _buildTabItem(Strings.active, 0),
                  _buildTabItem(Strings.monthly, 1),
                  _buildTabItem(Strings.yearly, 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.horizontalSize * 1.5,
      ),
      child: TextWidget(
        title,
        color: controller.selectedToggleIndex.value == index
            ? CustomColor.whiteColor
            : CustomColor.secondary,
        typographyStyle: TypographyStyle.titleMedium,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
