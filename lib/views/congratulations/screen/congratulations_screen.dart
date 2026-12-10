import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/basic_import.dart';
import '../../../routes/routes.dart';
import '../../shared/bitel_success_screen.dart';
import '../model/congratulations_model.dart';
import '../widget/congratulations_button.dart';
import '../widget/congratulations_image.dart';

part 'congratulations_mobile_screen.dart';
part 'congratulations_tablet_screen.dart';

class CongratulationsScreen extends StatelessWidget {
  CongratulationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = Get.arguments as Congratulation;
    return BitelSuccessScreen(
      message: result.details,
      destination: result.type == Strings.deposit ? 'Self' : null,
      amount: result.amount,
      onContinue: () => Get.offAllNamed(result.route),
    );
  }
}
