import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/basic_import.dart';
import '../../../routes/routes.dart';
import '../../menu_section/drawer_menu/widget/card_type_widget.dart';

class VerifySection extends StatelessWidget {
  const VerifySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.paddingSize),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Sizes.height.v20,
          TextWidget(
            Strings.protectYourAccount,
            typographyStyle: TypographyStyle.bodyMedium,
          ),
          Sizes.height.v15,
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Get.close(1);
                    Routes.kycInformationScreen.toNamed;
                  },
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.horizontalSize * 0.55,
                        vertical: Dimensions.verticalSize * 0.4,
                      ),
                      child: Column(
                        mainAxisSize: mainMin,
                        children: [
                          Container(
                            padding: EdgeInsets.all(
                              Dimensions.paddingSize * (0.4),
                            ),
                            decoration: BoxDecoration(
                              color: CustomColor.background,
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radius * 1.2),
                            ),
                            child: Icon(
                              Icons.admin_panel_settings,
                            ),
                          ),
                          Sizes.height.v5,
                          TextWidget(
                            Strings.kyc,
                            typographyStyle: TypographyStyle.bodyMedium,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Expanded(
              //   child: InkWell(
              //     onTap: () {
              //       Get.close(1);
              //       Routes.kycInformationScreen.toNamed;
              //     },
              //     child: Card(
              //       elevation: 0,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(Dimensions.radius),
              //       ),
              //       margin: EdgeInsets.symmetric(
              //         horizontal: Dimensions.horizontalSize * 0.4,
              //       ),
              //       child: Padding(
              //         padding: EdgeInsets.symmetric(
              //           horizontal: Dimensions.horizontalSize * 0.55,
              //           vertical: Dimensions.verticalSize * 0.4,
              //         ),
              //         child: Column(
              //           mainAxisSize: mainMin,
              //           children: [
              //             Container(
              //               padding: EdgeInsets.all(
              //                 Dimensions.paddingSize * (0.4),
              //               ),
              //               decoration: BoxDecoration(
              //                 color: CustomColor.background,
              //                 borderRadius: BorderRadius.circular(
              //                     Dimensions.radius * 1.2),
              //               ),
              //               child: Icon(
              //                 Icons.fingerprint_rounded,
              //               ),
              //             ),
              //             Sizes.height.v5,
              //             TextWidget(
              //               Strings.touchID,
              //               typographyStyle: TypographyStyle.bodyMedium,
              //               maxLines: 1,
              //             ),
              //           ],
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Get.close(1);
                    Routes.changePasswordScreen.toNamed;
                  },
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.horizontalSize * 0.55,
                        vertical: Dimensions.verticalSize * 0.4,
                      ),
                      child: Column(
                        mainAxisSize: mainMin,
                        children: [
                          Container(
                            padding: EdgeInsets.all(
                              Dimensions.paddingSize * (0.4),
                            ),
                            decoration: BoxDecoration(
                              color: CustomColor.background,
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radius * 1.2),
                            ),
                            child: Icon(
                              Icons.password_rounded,
                            ),
                          ),
                          Sizes.height.v5,
                          TextWidget(
                            Strings.pwd,
                            typographyStyle: TypographyStyle.bodyMedium,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          CardTypeWidget(
            title: Strings.twoFaSecurity,
            description: Strings.enable2faTo,
            icon: Icons.lock_rounded,
            descriptionPadding: EdgeInsets.symmetric(
              vertical: Dimensions.verticalSize * 0.1,
            ),
            onTap: () {
              Routes.twoFaScreen.toNamed;
            },
          ),
          Sizes.height.v10,
        ],
      ),
    );
  }
}
