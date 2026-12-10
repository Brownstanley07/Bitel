import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/divider.dart';
import '../../../base/widgets/double_side_text_widget.dart';
import '../../../base/widgets/input_formater.dart';
import '../controller/exchange_money_controller.dart';
import '../model/exchange_money_info_model.dart';

part '../widget/exchange_input.dart';
part '../widget/exchange_preview.dart';
part '../widget/exchange_summary.dart';
part 'exchange_money_mobile_screen.dart';
part 'exchange_money_tablet_screen.dart';

class ExchangeMoneyScreen extends GetView<ExchangeMoneyController> {
  const ExchangeMoneyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: ExchangeMoneyMobileScreen(),
      tablet: ExchangeMoneyTabletScreen(),
    );
  }
}
