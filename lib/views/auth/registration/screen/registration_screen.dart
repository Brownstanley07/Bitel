import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/routes.dart';
import '../../../../base/utils/basic_import.dart';
import '../controller/registration_controller.dart';

part 'registration_mobile_screen.dart';
part 'registration_tablet_screen.dart';

class RegistrationScreen extends GetView<RegistrationController> {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: RegistrationMobileScreen(),
      tablet: const RegistrationTabletScreen(),
    );
  }
}
