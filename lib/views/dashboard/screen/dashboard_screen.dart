import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../base/utils/basic_import.dart';
import '../../../base/api/services/bitel_wallet_cycle_service.dart';
import '../../../base/api/services/support_push_service.dart';
import '../../../base/api/services/user_profile_service.dart';
import '../../../base/api/services/daily_data_notification_service.dart';
import '../../auth/complete_profile/screen/complete_profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controller/dashboard_controller.dart';
import '../widget/bitel_home_header.dart';
import '../widget/bitel_reference_drawer.dart';
import '../widget/bitel_home_balance_panel.dart';
import '../widget/bitel_live_activity_strip.dart';
import '../widget/mtn_quick_actions.dart';
import '../widget/mtn_marketplace.dart';
import '../widget/home_skeleton.dart';

part 'dashboard_mobile_screen.dart';
part 'dashboard_tablet_screen.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: DashboardMobileScreen(),
      tablet: DashboardTabletScreen(),
    );
  }
}
