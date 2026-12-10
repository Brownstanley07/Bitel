import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/utils/basic_import.dart';

import '../../../../base/api/services/basic_services.dart';
import '../../../../base/widgets/country_drop_down.dart';
import '../controller/registration_controller.dart';

class RegInputWidget extends GetView<RegistrationController> {
  const RegInputWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: PrimaryInputWidget(
                  controller: controller.firstNameController,
                  label: Strings.firstName,
                  hintText: Strings.name,
                  textInputType: TextInputType.text,
                ),
              ),
              Sizes.width.v15,
              Expanded(
                child: PrimaryInputWidget(
                  controller: controller.lastNameController,
                  label: Strings.lastName,
                  hintText: Strings.name,
                  textInputType: TextInputType.text,
                ),
              ),
            ],
          ),
          Sizes.height.betweenInputBox,
          PrimaryInputWidget(
            controller: controller.emailAddressController,
            label: Strings.emailAddress,
            hintText: Strings.emailAddress,
            textInputType: TextInputType.emailAddress,
          ),
          Sizes.height.betweenInputBox,
          CountryDropDown(
            itemsList: BasicServices.countryList,
            label: Strings.country,
            selectMethod: controller.countrySelectMethod,
            onChanged: (v) {
              controller.countrySelectMethod.value = v!.name;
              controller.selectPhoneCode.value = v.mobileCode;
            },
          ),
          Sizes.height.betweenInputBox,
          PrimaryInputWidget(
            controller: controller.phoneNumberController,
            label: Strings.phone,
            hintText: Strings.phone,
            textInputType: TextInputType.text,
            prefixIcon: Row(
              mainAxisSize: mainMin,
              children: [
                Sizes.width.v15,
                TextWidget(controller.selectPhoneCode.value),
              ],
            ),
          ),
          Sizes.height.betweenInputBox,
          PrimaryInputWidget(
            controller: controller.passwordController,
            label: Strings.password,
            hintText: Strings.password,
            textInputType: TextInputType.text,
            isPasswordField: true,
          ),
        ],
      ),
    );
  }
}
