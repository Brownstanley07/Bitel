part of 'navigation_screen.dart';

class NavigationMobileScreen extends GetView<NavigationController> {
  const NavigationMobileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: Obx(
        () => Stack(
          children: [
            IndexedStack(
              index: controller.selectedIndex.value,
              children: controller.bodyPages,
            ),
            if (controller.isCenterMenuOpen.value)
              MtnCenterMenuOverlay(
                onClose: controller.closeCenterMenu,
              ),
          ],
        ),
      ),
      bottomNavigationBar: const NavigationBarWidget(),
    );
  }
}
