import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/api/services/auth_services.dart';
import 'package:ibanking/routes/routes.dart';

import '../../../../base/utils/basic_import.dart';

class LogInController extends GetxController {
  final emailAddressController = TextEditingController();
  final forgotEmailController = TextEditingController();
  final passwordController = TextEditingController();

  RxInt currentStep = 0.obs; // 0: phone, 1: password
  RxBool isFormValid = false.obs;
  RxBool isRemember = false.obs;

  get onForgotPassword => Routes.otpVerificationScreen.toNamed;
  get onRegistration => Routes.registrationScreen.toNamed;
  get onLogInProcess => logInProcess();

  @override
  void onInit() {
    emailAddressController.addListener(_updateFormValidity);
    passwordController.addListener(_updateFormValidity);
    super.onInit();
  }

  void goToPasswordStep() {
    if (emailAddressController.text.trim().isNotEmpty) {
      currentStep.value = 1;
    }
  }

  void backToPhoneStep() {
    currentStep.value = 0;
  }

  void appendPinDigit(String digit) {
    if (passwordController.text.length < 6) {
      passwordController.text += digit;
      if (passwordController.text.length == 6) {
        // Auto trigger login or enable button
      }
    }
  }

  void removePinDigit() {
    if (passwordController.text.isNotEmpty) {
      passwordController.text = passwordController.text
          .substring(0, passwordController.text.length - 1);
    }
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  logInProcess() async {
    var credentials = emailAddressController.text.trim();
    final digitsOnly = credentials.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length >= 10 && digitsOnly.length <= 13) {
      credentials = digitsOnly;
      if (credentials.startsWith('234')) credentials = credentials.substring(3);
      if (credentials.startsWith('0')) credentials = credentials.substring(1);
    }
    final password = passwordController.text;
    final result = await AuthServices.logInService(
      credentials: credentials,
      password: password,
      isLoading: _isLoading,
    );
    if (result != null) {
      emailAddressController.clear();
      passwordController.clear();
    }
    return result;
  }

  logOutProcess() async {
    return AuthServices.logOutService(
      isLoading: _isLoading,
    );
  }

  deleteAccountProcess() async {
    return AuthServices.deleteAccountServices(
      isLoading: _isLoading,
    );
  }

  void _updateFormValidity() {
    isFormValid.value = emailAddressController.text.isNotEmpty &&
        passwordController.text.isNotEmpty;
  }

  @override
  void onClose() {
    emailAddressController.removeListener(_updateFormValidity);
    passwordController.removeListener(_updateFormValidity);
    super.onClose();
  }
}
