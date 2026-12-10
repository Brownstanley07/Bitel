import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/subscription/widget/count_down_widget.dart';

import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/animate_widget.dart';
import '../../../base/widgets/divider.dart';
import '../../../base/widgets/double_side_text_widget.dart';
import '../../../routes/routes.dart';
import '../../dashboard/screen/mtn_drawer_pages.dart';
import '../controller/subscription_controller.dart';
import '../model/subscription_info_model.dart';

part '../widget/feature_list.dart';
part '../widget/plan_card.dart';
part '../widget/plan_tabs.dart';
part '../widget/purchase_plan.dart';
part 'subscription_mobile_screen.dart';
part 'subscription_tablet_screen.dart';
part '../widget/active_plan_widget.dart';
part '../widget/tab_widget.dart';

class SubscriptionScreen extends GetView<SubscriptionController> {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: SubscriptionMobileScreen(),
      tablet: SubscriptionTabletScreen(),
    );
  }
}
