import 'package:get/get.dart';

import '../views/auth/kyc_information/controller/kyc_information_controller.dart';
import '../views/dashboard/controller/dashboard_controller.dart';
import '../views/transaction_history/controller/transaction_history_controller.dart';
import '../views/menu_section/profile/controller/profile_controller.dart';
import '../views/navigation/controller/navigation_controller.dart';
import '../views/subscription/controller/subscription_controller.dart';

class NavigationBindings extends Bindings {
  @override
  void dependencies() {
    // This controller belongs to the navigation route. Registering it here
    // guarantees that GetView and the bottom bar can resolve it before their
    // first build, including after login routes are removed with offAllNamed.
    Get.lazyPut<NavigationController>(
      () => NavigationController(),
      fenix: true,
    );
    Get.lazyPut(() => ProfileController());
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => TransactionHistoryController());
    Get.lazyPut(() => KycInformationController());
    Get.lazyPut(() => SubscriptionController());
  }
}
