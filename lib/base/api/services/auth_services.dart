import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../routes/routes.dart';
import '../../../views/auth/auth_model/forgot_password_and_verify_model.dart';
import '../../../views/auth/auth_model/register_model.dart';
import '../../../views/auth/login/model/sign_in_model.dart';
import '../../utils/basic_import.dart';
import '../../utils/local_storage.dart';
import '../../utils/notification_store.dart';
import '../model/common_success_model.dart';

class AuthServices {
  static late LogInModel _logInModel;
  LogInModel get logInModel => _logInModel;

  static late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  static late ForgotPasswordAndVerifyModel _forgotPasswordAndVerifyModel;
  ForgotPasswordAndVerifyModel get forgotPasswordAndVerifyModel =>
      _forgotPasswordAndVerifyModel;

  static late RegisterModel _registerModel;
  RegisterModel get registerModel => _registerModel;

  static Future<LogInModel?> logInService({
    required String credentials,
    required String password,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {
      'credentials': credentials,
      'password': password,
    };
    return RequestProcess().request<LogInModel>(
      fromJson: LogInModel.fromJson,
      apiEndpoint: ApiEndpoint.login,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      isBasic: true,
      onSuccess: (value) {
        _logInModel = value!;
        var data = _logInModel.data;
        LocalStorage.save(
          token: data.token,
          temporaryToken: data.authorization.token,
          isLoggedIn: true,
          isEmailVerified: true,
          isKycVerified: true,
          email: data.userInfo.email,
          kycStatus: 1,
        );
        if (data.userInfo.twoFactorStatus == 1 &&
            data.userInfo.twoFactorVerified == 0) {
          Get.toNamed(Routes.twoFaVerificationScreenScreen);
        } else {
          // Show the post-login intro (Coins / Earn / Redeem) → then dashboard
          Get.offAllNamed(Routes.navigation);
        }
      },
    );
  }

  static Future<ForgotPasswordAndVerifyModel?> forgotPasswordProcess({
    required String credentials,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {'credentials': credentials};
    return RequestProcess().request<ForgotPasswordAndVerifyModel>(
      fromJson: ForgotPasswordAndVerifyModel.fromJson,
      apiEndpoint: ApiEndpoint.forgotPassword,
      isLoading: isLoading,
      method: HttpMethod.POST,
      isBasic: true,
      body: inputBody,
      onSuccess: (value) {
        _forgotPasswordAndVerifyModel = value!;
        var data = _forgotPasswordAndVerifyModel.data;
        LocalStorage.save(
          temporaryToken: data.token,
        );
        Get.toNamed(Routes.otpVerificationScreen);
      },
    );
  }

  static Future<CommonSuccessModel?> resendForgotOtpCode({
    required RxBool isResendLoading,
  }) async {
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.resendForgotOtpCode,
      queryParams: {'token': LocalStorage.temporaryToken},
      isLoading: isResendLoading,
      onSuccess: (value) {
        _commonSuccessModel = value!;
      },
    );
  }

  static Future<ForgotPasswordAndVerifyModel?> otpVerifyProcess({
    required String code,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {
      'token': LocalStorage.temporaryToken,
      'code': code,
    };

    return RequestProcess().request<ForgotPasswordAndVerifyModel>(
      fromJson: ForgotPasswordAndVerifyModel.fromJson,
      apiEndpoint: ApiEndpoint.forgotPasswordVerifyCode,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _forgotPasswordAndVerifyModel = value!;
        Routes.resetPasswordScreen.toNamed;
      },
    );
  }

  static Future<CommonSuccessModel?> resetPasswordProcess({
    required RxBool isLoading,
    required String password,
    required String confirmPassword,
  }) async {
    Map<String, dynamic> inputBody = {
      'token': LocalStorage.temporaryToken,
      'password': password,
      'password_confirmation': confirmPassword,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.resetPassword,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      showSuccessMessage: true,
      onSuccess: (value) {
        Get.offNamed(Routes.loginScreen);
      },
    );
  }

  // Register
  static Future<RegisterModel?> registrationProcess({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String phoneCode,
    required String email,
    required String password,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {
      'firstname': firstName,
      'lastname': lastName,
      'email': email,
      'password': password,
      'phone_code': phoneCode,
      'phone': phoneNumber,
      'agree': 'on',
    };
    return RequestProcess().request<RegisterModel>(
      fromJson: RegisterModel.fromJson,
      apiEndpoint: ApiEndpoint.register,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      isBasic: true,
      onSuccess: (value) {
        _registerModel = value!;
        var data = _registerModel.data;
        LocalStorage.save(
          token: data.token,
          temporaryToken: data.authorization.token,
          isLoggedIn: true,
          isKycVerified: true,
          isEmailVerified: true,
          kycStatus: 1,
          email: data.userInfo.email,
        );
        NotificationStore.addNotification(
          title: 'Welcome to Bitel',
          message: 'Your Bitel account was created successfully. You are ready to get started.',
          type: 'account_created',
        );
        Routes.navigation.offAllNamed;
      },
    );
  }

  static Future<CommonSuccessModel?> emailVerifyProcess({
    required String code,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {
      'token': LocalStorage.temporaryToken,
      'code': code,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.emailOtpVerify,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;

        if (LocalStorage.kycStatus == 0) {
          Routes.kycInformationScreen.toNamed;
        } else {
          Routes.navigation.offAllNamed;
          LocalStorage.save(
            isLoggedIn: true,
          );
        }
      },
    );
  }

  static Future<CommonSuccessModel?> resendEmailOtpCode({
    required RxBool isResendLoading,
  }) async {
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.resendEmailOtp,
      queryParams: {'token': LocalStorage.temporaryToken},
      isLoading: isResendLoading,
      onSuccess: (value) {
        _commonSuccessModel = value!;
      },
    );
  }

  // Two Fa Otp Verification Process
  static Future<CommonSuccessModel?> twoFaOtpVerifyProcess({
    required String otp,
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {
      'code': otp,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.twoFaOtpVerify,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        Routes.navigation.offAllNamed;
      },
    );
  }

  // Log Out
  static Future<CommonSuccessModel?> logOutService({
    required RxBool isLoading,
  }) async {
    Map<String, dynamic> inputBody = {};
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.logOut,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        Get.offAllNamed(Routes.onboardScreen);
        LocalStorage.clear();
      },
    );
  }

  static Future<CommonSuccessModel?> deleteAccountServices({
    required RxBool isLoading,
  }) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      isLoading.value = true;
      try {
        final response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/account/delete'),
          headers: {
            'Authorization': 'Bearer ${await firebaseUser.getIdToken(true)}',
            'Accept': 'application/json',
          },
        ).timeout(const Duration(seconds: 20));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('Account deletion failed (${response.statusCode}).');
        }
        await firebaseUser.delete();
        await FirebaseAuth.instance.signOut();
        await LocalStorage.clear();
        Get.offAllNamed(Routes.onboardScreen);
        return CommonSuccessModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      } catch (error) {
        CustomSnackBar.error('Account deletion could not be completed. Please try again.');
        return null;
      } finally {
        isLoading.value = false;
      }
    }
    Map<String, dynamic> inputBody = {};
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.deleteAccount,
      isLoading: isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
        Get.offAllNamed(Routes.onboardScreen);
        LocalStorage.clear();
      },
    );
  }
}
