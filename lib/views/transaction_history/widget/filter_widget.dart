part of '../screen/transaction_history_screen.dart';

class FilterWidget extends GetView<TransactionHistoryController> {
  const FilterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Dimensions.defaultHorizontalSize,
          vertical: Dimensions.verticalSize),
      height: MediaQuery.sizeOf(context).height * 0.33,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: crossStart,
          children: [
            Row(
              mainAxisAlignment: mainSpaceBet,
              children: [
                Row(
                  children: [
                    Icon(Icons.filter_alt_outlined),
                    Sizes.width.v5,
                    TextWidget(Strings.filter)
                  ],
                ),
                GestureDetector(
                    onTap: () {
                      Get.close(0);
                    },
                    child: Icon(
                      Icons.close,
                      color: CustomColor.rejected,
                    ))
              ],
            ),
            Sizes.height.v15,
            TextWidget(Strings.filterTypes),
            Sizes.height.v10,
            Obx(() {
              var isSelected = controller.selectedFilter.value.isEmpty;
              return GestureDetector(
                onTap: () {
                  controller.selectedFilter.value = "";
                  controller.getTransactionHistory();
                  Get.close(0);
                },
                child: Container(
                    padding: EdgeInsets.symmetric(
                        vertical: Dimensions.heightSize * 0.3,
                        horizontal: Dimensions.widthSize),
                    decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radius * 0.8),
                        border: Border.all(width: 0.5),
                        color: isSelected
                            ? CustomColor.currencyColor
                            : Colors.transparent),
                    child: TextWidget(Strings.all,
                        typographyStyle: TypographyStyle.labelMedium,
                        color: isSelected ? CustomColor.whiteColor : null)),
              );
            }),
            Sizes.height.v10,
            Wrap(
              alignment: WrapAlignment.start,
              spacing: Dimensions.widthSize * 0.5, // horizontal space
              runSpacing: Dimensions.heightSize * 0.8,
              children: List.generate(controller.transactionFilterList.length,
                  (index) {
                var data = controller.transactionFilterList[index];
                return Obx(
                  () {
                    var isSelected = controller.selectedFilter.value == data;
                    return GestureDetector(
                      onTap: () {
                        controller.selectedFilter.value = data;
                        controller.getTransactionHistory();
                        Get.close(0);
                      },
                      child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: Dimensions.heightSize * 0.3,
                              horizontal: Dimensions.widthSize),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radius * 0.8),
                              border: Border.all(width: 0.5),
                              color: isSelected
                                  ? CustomColor.currencyColor
                                  : Colors.transparent),
                          child: TextWidget(
                              data.replaceAll("-", " ").capitalizeFirst!,
                              typographyStyle: TypographyStyle.labelMedium,
                              color:
                                  isSelected ? CustomColor.whiteColor : null)),
                    );
                  },
                );
              }),
            )
          ],
        ),
      ),
    );
  }
}
