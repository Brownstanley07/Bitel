import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:ibanking/assets/assets.dart';
import 'package:ibanking/base/utils/local_storage.dart';
import 'package:ibanking/routes/routes.dart';
import 'package:ibanking/views/auth/login/controller/login_controller.dart';

import '../../../../base/fingerprint/fingerprint_controller.dart';
import '../../../../base/utils/basic_import.dart';

class InputWidget extends StatelessWidget {
  const InputWidget({
    super.key,
    required this.controller,
  });
  final LogInController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryInputWidget(
          controller: controller.emailAddressController,
          label: Strings.emailAddress,
          hintText: Strings.emailAddress,
          textInputType: TextInputType.emailAddress,
          showBorderSide: true,
        ),
        Sizes.height.betweenInputBox,
        PrimaryInputWidget(
          controller: controller.passwordController,
          label: Strings.password,
          hintText: Strings.password,
          isPasswordField: true,
          textInputType: TextInputType.text,
          suffixIcon: LocalStorage.isLoggedIn
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.horizontalSize * 0.2,
                    vertical: Dimensions.verticalSize * 0.3,
                  ),
                  child: InkWell(
                    onTap: () async {
                      bool isAuthenticated =
                          await Authentication.authenticateWithBiometrics();
                      if (isAuthenticated) {
                        Get.offAllNamed(Routes.navigation);
                      } else {
                        debugPrint('isAuthenticated : false');
                      }
                    },
                    child: SvgPicture.asset(
                      Assets.icons.finger,
                      colorFilter: ColorFilter.mode(
                          CustomColor.primary, BlendMode.srcIn),
                      height: Dimensions.heightSize * 0.3,
                      width: Dimensions.widthSize * 0.3,
                    ),
                  ),
                )
              : null,
        ),
        _isRememberMeWidget(context),
        Sizes.height.v30,
      ],
    );
  }

  _isRememberMeWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize * 0.66),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [],
          ),
          InkWell(
            onTap: () {
              Get.toNamed(Routes.forgotPasswordScreen);
            },
            child: TextWidget(
              Strings.forgotPassword,
              fontWeight: FontWeight.w400,
              color: CustomColor.primary,
              typographyStyle: TypographyStyle.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
