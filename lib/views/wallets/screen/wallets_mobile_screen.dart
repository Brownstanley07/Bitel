part of 'wallets_screen.dart';

class WalletsMobileScreen extends GetView<DashboardController> {
  const WalletsMobileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(Strings.wallets),
      body: _bodyWidget(context),
    );
  }

  _bodyWidget(BuildContext context) {
    return SafeArea(
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.defaultHorizontalSize,
        ),
        itemCount: controller.dashboardInfoModel.data.userWallets.length,
        itemBuilder: (BuildContext context, int index) {
          var userWallets =
              controller.dashboardInfoModel.data.userWallets[index];

          var data = controller.dashboardInfoModel.data.currencyImagePaths;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radius),
              color: CustomColor.whiteColor,
            ),
            padding: EdgeInsets.all(
              Dimensions.paddingSize * 0.5,
            ),
            margin: EdgeInsets.only(
              bottom: Dimensions.verticalSize * 0.35,
            ),
            child: Row(
              mainAxisAlignment: mainSpaceBet,
              crossAxisAlignment: crossEnd,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(
                        Dimensions.paddingSize,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Dimensions.radius),
                        image: DecorationImage(
                          image: NetworkImage(
                            userWallets.currency.flag != ''
                                ? "${data.baseUrl}${data.pathLocation}/${userWallets.currency.flag}"
                                : "${data.baseUrl}${data.defaultImage}",
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Sizes.width.v10,
                    Column(
                      crossAxisAlignment: crossStart,
                      children: [
                        TextWidget(
                          userWallets.currency.name,
                          typographyStyle: TypographyStyle.titleMedium,
                        ),
                        Sizes.height.v5,
                        Row(
                          mainAxisAlignment: mainSpaceBet,
                          children: [
                            TextWidget(
                              "${userWallets.balance.toStringAsFixed(2)} ${userWallets.currency.code}",
                              typographyStyle: TypographyStyle.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
