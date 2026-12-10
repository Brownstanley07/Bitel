import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/api/services/auth_services.dart';
import 'package:ibanking/base/api/services/basic_services.dart';
import 'package:ibanking/base/utils/basic_import.dart';
import 'package:ibanking/routes/routes.dart';

class RegistrationController extends GetxController {
  final fullNameController = TextEditingController();
  final emailAddressController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final referralIdController = TextEditingController();
  RxBool agree = false.obs;
  RxString countrySelectMethod = ''.obs;
  RxString selectPhoneCode = ''.obs;

  // Routing
  get onRegistration => registrationProcess();
  get onLogIn => Routes.loginScreen.toNamed;
  get onPrivacyPolicy => '';
  RxBool isFormValid = false.obs;

  @override
  void onInit() {
    phoneNumberController.addListener(_updateFormValidity);
    emailAddressController.addListener(_updateFormValidity);
    passwordController.addListener(_updateFormValidity);
    firstNameController.addListener(_updateFormValidity);
    lastNameController.addListener(_updateFormValidity);
    BasicServices.getBasicSettingsInfo();
    super.onInit();
  }

  void _updateFormValidity() {
    isFormValid.value = emailAddressController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        firstNameController.text.isNotEmpty &&
        phoneNumberController.text.isNotEmpty &&
        lastNameController.text.isNotEmpty;
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  registrationProcess() async {
    return AuthServices.registrationProcess(
      firstName: firstNameController.text,
      lastName: lastNameController.text,
      email: emailAddressController.text,
      password: passwordController.text,
      phoneNumber: phoneNumberController.text,
      isLoading: _isLoading,
      phoneCode: selectPhoneCode.value,
    );
  }

  bool prepareRegistration({required bool acceptedTerms}) {
    final fullName =
        fullNameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final email = emailAddressController.text.trim().toLowerCase();
    var phone = phoneNumberController.text.replaceAll(RegExp(r'\D'), '');

    if (fullName.split(' ').length < 2) {
      CustomSnackBar.error('Enter your first and last name.');
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      CustomSnackBar.error('Enter a valid email address.');
      return false;
    }
    if (phone.startsWith('234')) phone = phone.substring(3);
    if (phone.startsWith('0')) phone = phone.substring(1);
    if (phone.length != 10) {
      CustomSnackBar.error('Enter a valid Nigerian phone number.');
      return false;
    }
    if (!acceptedTerms) {
      CustomSnackBar.error('Accept the Terms & Conditions to continue.');
      return false;
    }

    final names = fullName.split(' ');
    firstNameController.text = names.first;
    lastNameController.text = names.skip(1).join(' ');
    emailAddressController.text = email;
    phoneNumberController.text = phone;
    selectPhoneCode.value = '+234';
    agree.value = true;
    return true;
  }

  Future<bool> completeRegistration(String passcode) async {
    if (!RegExp(r'^\d{6}$').hasMatch(passcode)) {
      CustomSnackBar.error('Your passcode must contain exactly 6 digits.');
      return false;
    }
    passwordController.text = passcode;
    final result = await registrationProcess();
    return result != null;
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailAddressController.dispose();
    passwordController.dispose();
    phoneNumberController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    referralIdController.dispose();
    super.onClose();
  }
}
