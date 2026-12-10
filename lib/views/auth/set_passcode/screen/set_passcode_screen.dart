import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/utils/responsive_layout.dart';
import 'package:ibanking/views/auth/login/widget/mtn_numeric_keypad.dart';
import 'package:ibanking/views/auth/registration/controller/registration_controller.dart';

part 'set_passcode_mobile_screen.dart';

class SetPasscodeScreen extends StatelessWidget {
  const SetPasscodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: SetPasscodeMobileScreen(),
    );
  }
}
