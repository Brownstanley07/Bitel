import 'package:flutter/material.dart';
import 'package:ibanking/base/utils/basic_import.dart';
import 'package:get/get.dart';
import '../../../routes/routes.dart';

import '../../logs/model/notification_model.dart';

class LogWidget extends StatelessWidget {
  const LogWidget({super.key, required this.notification});

  final UserNotification notification;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: InkWell(
          onTap: notification.type == 'support_reply'
              ? () => Get.toNamed(Routes.tawkChatScreen)
              : null,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.5),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(
                    Dimensions.paddingSize,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                    color: Colors.grey[100],
                    image: DecorationImage(
                      image: NetworkImage(notification.message.image),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.horizontalSize * 0.3,
                    ),
                    child: Column(
                      crossAxisAlignment: crossStart,
                      children: [
                        TextWidget(
                          notification.message.title,
                          typographyStyle: TypographyStyle.bodyLarge,
                          fontWeight: FontWeight.bold,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: Dimensions.verticalSize * 0.1,
                          ),
                          child: TextWidget(
                            notification.message.message,
                            typographyStyle: TypographyStyle.labelSmall,
                          ),
                        ),
                        if (notification.createdAtFormatted != '') ...[
                          TextWidget(
                            notification.createdAtFormatted,
                            typographyStyle: TypographyStyle.labelMedium,
                            fontWeight: FontWeight.w500,
                          )
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}
