import 'package:get/get.dart';
import '../views/exchange_money/controller/exchange_money_controller.dart';

class ExchangeMoneyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ExchangeMoneyController());
  }
}
