part of 'notification_screen.dart';

class NotificationMobileScreen extends GetView<NotificationController> {
  const NotificationMobileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(Strings.notifications),
      body: Obx(() => _bodyWidget(context)),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.only(
          left: Dimensions.defaultHorizontalSize * 0.8,
          right: Dimensions.defaultHorizontalSize * 0.8,
          top: Dimensions.verticalSize * 0.3,
        ),
        children: [
          if (PreviewActivity.enabled)
            Card(
              color: const Color(0xFF242424),
              child: const ListTile(
                leading: Icon(Icons.notifications_active_outlined,
                    color: Color(0xFFFCD402)),
                title: Text('PREVIEW Â· Bitel notification',
                    style: TextStyle(color: Colors.white)),
                subtitle: Text(
                    'This is a test notification. Three sample transactions are available in History; no money moved.',
                    style: TextStyle(color: Colors.white70)),
              ),
            ),
          ...?controller.notificationModel?.data.userNotifications.map(
            (notification) => LogWidget(notification: notification),
          ),
        ],
      ),
    );
  }
}
