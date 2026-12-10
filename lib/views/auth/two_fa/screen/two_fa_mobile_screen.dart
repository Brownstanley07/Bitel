part of 'two_fa_screen.dart';

class TwoFaMobileScreen extends GetView<TwoFaController> {
  const TwoFaMobileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(Strings.twoFaSecurity),
      body: Obx(
        () => controller.isLoading ? Loader() : _bodyWidget(context),
      ),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.defaultHorizontalSize,
        ),
        child: Column(
          children: [
            _qrcode(),
            _qrSecret(),
            _notes(),
            _buttonWidget(context),
          ],
        ),
      ),
    );
  }

  _qrcode() {
    final qrCode = controller.twoFaModel.data.qrCode.trim();
    // The API may return the QR as inline SVG markup or as an image URL.
    final isSvgMarkup = qrCode.startsWith('<');
    final qrSize = Dimensions.paddingSize * 6;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.horizontalSize * 1.6,
        vertical: Dimensions.verticalSize * 0.6,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.horizontalSize * 1.2,
        vertical: Dimensions.verticalSize * 0.8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radius),
        color: CustomColor.whiteColor,
      ),
      child: SizedBox.square(
        dimension: qrSize,
        child: isSvgMarkup
            ? SvgPicture.string(qrCode, fit: BoxFit.fill)
            : Image.network(qrCode, fit: BoxFit.fill),
      ),
    );
  }

  _notes() {
    return TextWidget(
      controller.twoFaModel.data.message,
      textAlign: TextAlign.center,
      typographyStyle: TypographyStyle.bodyMedium,
    );
  }

  _buttonWidget(BuildContext context) {
    return Obx(
      () => Padding(
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.verticalSize,
        ),
        child: PrimaryButton(
          title: controller.twoFaModel.data.status == 0
              ? Strings.enable
              : Strings.disable,
          isLoading: controller.isUpdateLoading,
          onPressed: () => _openCodeSheet(context),
        ),
      ),
    );
  }

  /// Every enable/disable must be confirmed with the current authenticator code.
  void _openCodeSheet(BuildContext context) {
    controller.resetCode();
    final isEnabling = controller.twoFaModel.data.status == 0;

    Get.bottomSheet(
      Builder(
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.defaultHorizontalSize,
              vertical: Dimensions.verticalSize,
            ),
            decoration: BoxDecoration(
              color: CustomColor.background,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Dimensions.radius * 2),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextWidget(
                    Strings.twoFactorAuthorization,
                    textAlign: TextAlign.center,
                    typographyStyle: TypographyStyle.titleSmall,
                  ),
                  Sizes.height.v10,
                  TextWidget(
                    Strings.pleaseEnterYourAuthorizationCode,
                    textAlign: TextAlign.center,
                    typographyStyle: TypographyStyle.bodySmall,
                  ),
                  Sizes.height.v20,
                  OtpInputField(
                    controller: controller.codeController,
                    focusNode: controller.codeFocusNode,
                    autoDisposeControllers: false,
                  ),
                  Sizes.height.v10,
                  Obx(
                    () => PrimaryButton(
                      title: isEnabling ? Strings.enable : Strings.disable,
                      isLoading: controller.isUpdateLoading,
                      disable: !controller.isCodeValid.value,
                      onPressed: () async {
                        final result = await controller.updateTwoFaStatus();
                        if (result != null) _closeSheet(sheetContext);
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () => _closeSheet(sheetContext),
                    child: TextWidget(
                      Strings.cancel,
                      typographyStyle: TypographyStyle.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Pops the code sheet through its own navigator. `Get.back()` can't be used
  /// here: while a snackbar is showing (e.g. the success/error message) GetX 4
  /// dismisses the snackbar instead of popping the route, leaving the sheet up.
  void _closeSheet(BuildContext sheetContext) {
    if (!sheetContext.mounted) return;
    final route = ModalRoute.of(sheetContext);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(sheetContext);
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  _qrSecret() {
    return Column(
      children: [
        PrimaryInputWidget(
          controller: controller.qrSecretController,
          hintText: '',
          label: Strings.address,
          suffixIconPadding: EdgeInsets.zero,
          readOnly: true,
          suffixIcon: InkWell(
            onTap: () {
              Clipboard.setData(
                      ClipboardData(text: controller.qrSecretController.text))
                  .then((_) {
                CustomSnackBar.success(
                  message: Strings.copiedToClipboard,
                  title: Strings.copy,
                );
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: Dimensions.paddingSize * 0.8,
                horizontal: Dimensions.paddingSize * 0.8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(Dimensions.radius * 1.2),
                  bottomRight: Radius.circular(Dimensions.radius * 1.2),
                ),
                color: CustomColor.primary,
              ),
              child: Icon(
                Icons.copy,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Sizes.height.v20,
      ],
    );
  }
}
