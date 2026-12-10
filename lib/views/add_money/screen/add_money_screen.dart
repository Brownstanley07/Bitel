import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/utils/basic_import.dart';
import '../../dashboard/screen/mtn_drawer_pages.dart';
import 'deposit_checkout_screen.dart';
import 'distribute_checkout_screen.dart';
import '../controller/add_money_controller.dart';

part 'add_money_mobile_screen.dart';
part 'add_money_tablet_screen.dart';

class AddMoneyScreen extends GetView<AddMoneyController> {
  const AddMoneyScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: AddMoneyMobileScreen(),
      tablet: AddMoneyTabletScreen(),
    );
  }
}
