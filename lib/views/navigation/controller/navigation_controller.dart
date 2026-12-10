import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/dashboard/screen/dashboard_screen.dart';
import 'package:ibanking/views/dashboard/screen/mtn_help_screen.dart';
import 'package:ibanking/views/menu_section/drawer_menu/screen/mtn_more_screen.dart';
import '../../transaction_history/screen/transaction_account_summary_screen.dart';

class NavigationController extends GetxController {
  RxInt selectedIndex = 0.obs;
  RxBool isCenterMenuOpen = false.obs;

  List<Widget> get bodyPages => const [
        DashboardScreen(),
        TransactionAccountSummaryScreen(),
        MtnHelpScreen(),
        MtnMoreScreen(),
      ];

  void changePage(int index) {
    isCenterMenuOpen.value = false;
    selectedIndex.value = index;
  }

  void toggleCenterMenu() {
    isCenterMenuOpen.value = !isCenterMenuOpen.value;
  }

  void closeCenterMenu() {
    isCenterMenuOpen.value = false;
  }
}
