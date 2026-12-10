import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:ibanking/assets/assets.dart';
import 'package:ibanking/base/fingerprint/fingerprint_controller.dart';
import 'package:ibanking/base/themes/token.dart';

import '../../../../base/utils/dimensions.dart';
import '../../../../base/utils/local_storage.dart';
import '../../../../routes/routes.dart';

class FingerPrint extends StatelessWidget {
  const FingerPrint({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: Get.find<FingerprintController>().supportState ==
              SupportState.supported &&
          LocalStorage.isLoggedIn,
      child: GestureDetector(
        onTap: () async {
          bool isAuthenticated =
              await Authentication.authenticateWithBiometrics();

          if (isAuthenticated) {
            Get.offAndToNamed(Routes.navigation);
          } else {
            debugPrint('isAuthenticated : false');
          }
        },
        child: Container(
          margin: EdgeInsets.only(
              bottom: Dimensions.verticalSize, top: Dimensions.verticalSize),
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.4),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: BoxBorder.all(color: CustomColor.primary)),
          child: SvgPicture.asset(
            Assets.icons.finger,
            height: Dimensions.heightSize * 2.5,
          ),
        ),
      ),
    );
  }
}
