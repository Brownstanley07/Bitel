part of '../screen/subscription_screen.dart';

class PlanTabs extends GetView<SubscriptionController> {
  const PlanTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final sortedList = controller.currentSubscription.toList()
      ..sort((a, b) => a.status == 1 && b.status != 1
          ? -1
          : (a.status != 1 && b.status == 1 ? 1 : 0));
    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: Dimensions.widthSize),
          if (controller.selectedToggleIndex.value == 0)
            ...sortedList.asMap().entries.map((entry) {
              final index = entry.key;
              final pkg = entry.value;
              return Row(
                children: [
                  ActivePlanWidget(
                    pkg: pkg,
                    index: index,
                  ),
                  SizedBox(width: Dimensions.widthSize),
                ],
              );
            })
          else
            ...controller.filteredPackages.map(
              (pkg) => Row(
                children: [
                  PlanCard(
                    title: pkg.title,
                    pkg: pkg,
                    index: controller.selectedToggleIndex.value,
                  ),
                  SizedBox(width: Dimensions.widthSize),
                ],
              ),
            )
        ],
      ),
    );
  }
}
