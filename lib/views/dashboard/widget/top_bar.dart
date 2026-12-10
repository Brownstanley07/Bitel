import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/utils/basic_import.dart';

import '../controller/dashboard_controller.dart';

class TopBarWidget extends GetView<DashboardController> {
  TopBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: mainMin,
      children: [
        _actionWidget(context),
      ],
    );
  }

  _actionWidget(BuildContext context) {
    var userInfo = controller.dashboardInfoModel.data.userInfo;
    var profileImagePaths =
        controller.dashboardInfoModel.data.profileImagePaths;
    return Padding(
      padding: EdgeInsets.only(
        top: Dimensions.verticalSize * 0.2,
        bottom: Dimensions.verticalSize * 0.6,
        left: Dimensions.horizontalSize * 0.8,
        right: Dimensions.horizontalSize * 0.3,
      ),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: CustomColor.primary),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(userInfo.image != ''
                      ? "${profileImagePaths.baseUrl}${profileImagePaths.pathLocation}/${userInfo.image}"
                      : "${profileImagePaths.baseUrl}${profileImagePaths.defaultImage}"),
                ),
              ),
              Sizes.width.add(Dimensions.widthSize * 0.6),
              Column(
                crossAxisAlignment: crossStart,
                children: [
                  TextWidget(
                    userInfo.fullname,
                    typographyStyle: TypographyStyle.titleMedium,
                  ),
                  TextWidget(
                    userInfo.email,
                    typographyStyle: TypographyStyle.labelSmall,
                  ),
                ],
              )
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  controller.onNotificationHistory;
                },
                child: CircleAvatar(
                  radius: Dimensions.radius * 1.6,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.notifications_outlined,
                    color: Colors.black,
                  ),
                ),
              ),
              Sizes.width.add(Dimensions.widthSize * 0.7),
            ],
          ),
        ],
      ),
    );
  }
}
