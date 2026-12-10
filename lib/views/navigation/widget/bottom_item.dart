import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/navigation/controller/navigation_controller.dart';

import '../../../base/utils/basic_import.dart';

class BottomItem extends StatelessWidget {
  BottomItem(
      {super.key,
      this.icon,
      required this.label,
      this.index,
      this.onTap,
      this.svgIcon = ""});
  final IconData? icon;
  final String label;
  final String? svgIcon;
  final int? index;
  final VoidCallback? onTap;
  final controller = Get.find<NavigationController>();
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
          () {
            controller.selectedIndex.value = index!;
          },
      child: Obx(
        () => SizedBox(
          width: Dimensions.widthSize * 5.8,
          child: Column(
            mainAxisAlignment: mainCenter,
            children: [
              svgIcon!.isEmpty
                  ? Icon(
                      icon,
                      color: controller.selectedIndex.value == index
                          ? CustomColor.blackColor
                          : CustomColor.disableColor,
                    )
                  : SvgPicture.asset(
                      svgIcon!,
                      colorFilter: ColorFilter.mode(
                          controller.selectedIndex.value == index
                              ? CustomColor.blackColor
                              : CustomColor.disableColor,
                          BlendMode.srcIn),
                      height: 18,
                    ),
              TextWidget(
                label,
                style: TextStyle(
                  fontSize: Dimensions.labelSmall * 0.9,
                  fontWeight: FontWeight.w500,
                ),
                color: controller.selectedIndex.value == index
                    ? CustomColor.blackColor
                    : CustomColor.disableColor,
              ),
              Sizes.height.v5,
            ],
          ),
        ),
      ),
    );
  }
}
