import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/dashboard/controller/dashboard_controller.dart';

import '../../../base/utils/basic_import.dart';

part 'wallets_mobile_screen.dart';
part 'wallets_tablet_screen.dart';

class WalletsScreen extends GetView<DashboardController> {
  const WalletsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: WalletsMobileScreen(),
      tablet: WalletsTabletScreen(),
    );
  }
}
