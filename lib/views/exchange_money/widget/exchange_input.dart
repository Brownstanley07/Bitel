part of '../screen/exchange_money_screen.dart';

class ExchangeInput extends GetView<ExchangeMoneyController> {
  const ExchangeInput({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.defaultHorizontalSize,
      ),
      child: Column(
        children: [
          _exchangeFromWidget(),
          _exchangeToWidget(),
        ],
      ),
    );
  }

  _exchangeFromWidget() {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.verticalSize * 0.5,
      ),
      child: PrimaryInputWidget(
        controller: controller.exchangeFromController,
        label: Strings.exchangeFrom,
        hintText: '0.00',
        skipEnterText: true,
        textInputType: TextInputType.number,
        showBorderSide: true,
        suffixIconPadding: EdgeInsets.zero,
        suffixIcon: Container(
          width: Dimensions.widthSize * 9,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(Dimensions.radius * 1.2),
              bottomRight: Radius.circular(Dimensions.radius * 1.2),
            ),
            color: CustomColor.primary,
          ),
          child: CustomDropDown<UserWallet>(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(Dimensions.radius * 1.2),
                bottomRight: Radius.circular(Dimensions.radius * 1.2),
              ),
              color: CustomColor.primary,
            ),
            methodTypo: TypographyStyle.bodyMedium,
            labelColor: Colors.white,
            dropdownIconColor: Colors.white,
            itemsList: controller.userWalletList,
            fieldPadding: EdgeInsets.only(left: 10, right: 10),
            subtitle: '',
            selectMethod: controller.selectUserWallet.value!.currency.code.obs,
            inputBoxHeight: Dimensions.inputBoxHeight * 0.8,
            onChanged: (v) {
              controller.selectUserWallet.value = v;
              controller.selectUserWalletFromCurrenctyRate.value =
                  double.parse(v!.currency.rate);

              controller.exchangeMoneyPreview();
              controller.getCharge();
            },
          ),
        ),
        inputFormatters: [
          DecimalTextInputFormatter(decimalRange: 2),
        ],
        onChanged: (v) {
          if (v.isNotEmpty) controller.exchangeMoneyPreview();
          controller.getCharge();
        },
      ),
    );
  }

  _exchangeToWidget() {
    return PrimaryInputWidget(
      controller: controller.exchangeToController,
      label: Strings.exchangeTo,
      hintText: '0.00',
      skipEnterText: true,
      textInputType: TextInputType.number,
      showBorderSide: true,
      readOnly: true,
      suffixIconPadding: EdgeInsets.zero,
      suffixIcon: Container(
        width: Dimensions.widthSize * 9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(Dimensions.radius * 1.2),
            bottomRight: Radius.circular(Dimensions.radius * 1.2),
          ),
          color: CustomColor.primary,
        ),
        child: CustomDropDown<Currency>(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(Dimensions.radius * 1.2),
              bottomRight: Radius.circular(Dimensions.radius * 1.2),
            ),
            color: CustomColor.primary,
          ),
          methodTypo: TypographyStyle.bodyMedium,
          labelColor: Colors.white,
          dropdownIconColor: Colors.white,
          itemsList: controller.receiverCurrencyList,
          fieldPadding: EdgeInsets.only(left: 10, right: 10),
          subtitle: '',
          selectMethod: controller.selectReceiverCurrency.value!.code.obs,
          inputBoxHeight: Dimensions.inputBoxHeight * 0.8,
          // leading: CircleAvatar(
          //   radius: Dimensions.radius * 1.2,
          //   backgroundImage: NetworkImage(''),
          // ),
          onChanged: (v) {
            controller.selectReceiverCurrency.value = v;
            controller.selectUserWalletToCurrenctyRate.value =
                double.parse(v!.rate);
            controller.exchangeMoneyPreview();
            controller.getCharge();
          },
        ),
      ),
      inputFormatters: [
        DecimalTextInputFormatter(decimalRange: 2),
      ],
      onChanged: (v) {
        controller.exchangeMoneyPreview();
        controller.getCharge();
      },
    );
  }
}
