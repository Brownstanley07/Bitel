import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/dashboard/controller/dashboard_controller.dart';

import '../../../assets/assets.dart';
import '../../../base/utils/basic_import.dart';
import '../../../routes/routes.dart';
import '../../transaction_history/widget/transaction_history_widget.dart';

class LatestPayments extends GetView<DashboardController> {
  const LatestPayments({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.defaultHorizontalSize * 0.8,
          ),
          child: Column(
            crossAxisAlignment: crossStart,
            mainAxisSize: mainMin,
            children: [
              Row(
                mainAxisAlignment: mainSpaceBet,
                children: [
                  TextWidget(
                    Strings.transactions,
                    typographyStyle: TypographyStyle.titleMedium,
                    fontWeight: FontWeight.w600,
                  ),
                  TextWidget(
                    Strings.viewAll,
                    typographyStyle: TypographyStyle.labelMedium,
                    onTap: () {
                      Routes.transactionHistoryScreen.toNamed;
                    },
                  ),
                ],
              ),
              Sizes.height.btnInputTitleAndBox,
              controller.isLoading
                  ? Text('')
                  : Flexible(
                      child: controller.dashboardInfoModel.data
                              .recentTransactions.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      Dimensions.defaultHorizontalSize * 3,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      Assets.icons.empty,
                                      colorFilter: ColorFilter.mode(
                                          CustomColor.primary, BlendMode.srcIn),
                                    ),
                                    Sizes.height.v5,
                                    TextWidget(
                                      Strings.noDataFound,
                                      typographyStyle:
                                          TypographyStyle.labelSmall,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView(
                              padding: EdgeInsets.zero,
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              children: List.generate(
                                controller.dashboardInfoModel.data
                                            .recentTransactions.length >
                                        5
                                    ? 5
                                    : controller.dashboardInfoModel.data
                                        .recentTransactions.length,
                                (index) {
                                  var transaction = controller
                                      .dashboardInfoModel
                                      .data
                                      .recentTransactions;
                                  return InkWell(
                                    onTap: () {
                                      final selectedTrxId =
                                          transaction[index].trxId;
                                      controller.expandedTransactionId.value =
                                          controller.expandedTransactionId
                                                      .value ==
                                                  selectedTrxId
                                              ? ''
                                              : selectedTrxId;
                                    },
                                    child: TransactionHistoryWidget(
                                      transaction: transaction[index],
                                      isExpanded: controller
                                              .expandedTransactionId.value ==
                                          transaction[index].trxId,
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
              Sizes.height.v10,
            ],
          ),
        ),
      ),
    );
  }
}
