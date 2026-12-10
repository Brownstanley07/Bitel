import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../base/api/model/common_success_model.dart';
import '../../../../base/utils/basic_import.dart';
import '../../auth_model/two_fa_model.dart';

class TwoFaController extends GetxController {
  final qrSecretController = TextEditingController();

  /// 6-digit authenticator code required to enable/disable 2FA.
  /// Owned here (not by the OTP field) so the bottom sheet can be reopened.
  final codeController = TextEditingController();
  final codeFocusNode = FocusNode();
  final isCodeValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    codeController.addListener(_updateCodeValidity);
    getTwoFaInfoProcess();
  }

  @override
  void onClose() {
    codeController.removeListener(_updateCodeValidity);
    codeController.dispose();
    codeFocusNode.dispose();
    qrSecretController.dispose();
    super.onClose();
  }

  void _updateCodeValidity() {
    isCodeValid.value = RegExp(r'^\d{6}$').hasMatch(codeController.text);
  }

  /// Clears any previous code so each enable/disable needs a fresh one.
  void resetCode() => codeController.clear();

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late TwoFaModel _twoFaModel;
  TwoFaModel get twoFaModel => _twoFaModel;

  Future<TwoFaModel?> getTwoFaInfoProcess() async {
    return RequestProcess().request<TwoFaModel>(
      fromJson: TwoFaModel.fromJson,
      apiEndpoint: ApiEndpoint.twoFaInfo,
      isLoading: _isLoading,
      onSuccess: (value) {
        if (value == null) return;
        _twoFaModel = value;
        qrSecretController.text = _twoFaModel.data.qrSecret;
      },
    );
  }

  final _isUpdateLoading = false.obs;
  bool get isUpdateLoading => _isUpdateLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  /// Toggles 2FA. The backend requires the current authenticator code for
  /// both enabling and disabling.
  Future<CommonSuccessModel?> updateTwoFaStatus() async {
    if (!isCodeValid.value) return null;

    Map<String, dynamic> inputBody = {
      'status': _twoFaModel.data.status == 0 ? 1 : 0,
      'code': codeController.text,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.twoFaStatusUpdate,
      isLoading: _isUpdateLoading,
      method: HttpMethod.POST,
      body: inputBody,
      showSuccessMessage: true,
      onSuccess: (value) {
        // On an invalid code the API returns an error (shown as a snackbar)
        // and value is null; the sheet stays open so the user can retry.
        // On success the screen closes the sheet itself (see
        // TwoFaMobileScreen._openCodeSheet).
        if (value == null) return;
        _commonSuccessModel = value;
        resetCode();
        getTwoFaInfoProcess();
      },
    );
  }
}
