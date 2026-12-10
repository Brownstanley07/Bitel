import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/utils/basic_import.dart';
import 'package:intl/intl.dart';

import '../../../base/widgets/divider.dart';
import '../../../base/widgets/double_side_text_widget.dart';
import '../controller/transaction_history_controller.dart';

class TransactionHistoryWidget extends StatefulWidget {
  const TransactionHistoryWidget(
      {super.key, required this.transaction, required this.isExpanded});
  final dynamic transaction;
  final bool isExpanded;
  @override
  State<TransactionHistoryWidget> createState() =>
      _TransactionHistoryWidgetState();
}

class _TransactionHistoryWidgetState extends State<TransactionHistoryWidget> {
  final controller = Get.put(TransactionHistoryController());

  @override
  Widget build(BuildContext context) {
    var iconPath = widget.transaction.type == 'OTHER-BANK-TRANSFER'
        ? Icons.account_balance_wallet_rounded
        : widget.transaction.type == 'ADD-MONEY'
            ? Icons.call_received_rounded
            : widget.transaction.type == 'MONEY-OUT'
                ? Icons.north_east_rounded
                : Icons.payment_rounded;

    return Column(
      children: [
        Card(
          margin: EdgeInsets.only(
            bottom: Dimensions.verticalSize * 0.3,
          ),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.5)),
          elevation: 0,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.3),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Dimensions.paddingSize * 0.25),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radius * 3),
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  child: Icon(
                    iconPath,
                    color: CustomColor.disableColor,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.horizontalSize * 0.3,
                    ),
                    child: Column(
                      crossAxisAlignment: crossStart,
                      children: [
                        TextWidget(
                          widget.transaction.trxId
                                  .toString()
                                  .startsWith('PREVIEW-')
                              ? 'PREVIEW · ${widget.transaction.type}'
                              : widget.transaction.type,
                          typographyStyle: TypographyStyle.bodySmall,
                          fontWeight: FontWeight.bold,
                          maxLines: 1,
                        ),
                        Sizes.height.add(Dimensions.verticalSize * 0.1),
                        TextWidget(
                          widget.transaction.trxId,
                          typographyStyle: TypographyStyle.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: TextWidget(
                    widget.transaction.totalPayable.toStringAsFixed(2) +
                        ' ' +
                        widget.transaction.requestCurrency,
                    typographyStyle: TypographyStyle.bodySmall,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.isExpanded) _buildCard(context),
      ],
    );
  }

  Widget _buildCard(BuildContext context) {
    bool isSend = widget.transaction.type == 'Transfer Money';
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radius * 2),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: Dimensions.defaultHorizontalSize,
          right: Dimensions.defaultHorizontalSize,
          top: Dimensions.verticalSize * 0.7,
          bottom: Dimensions.verticalSize * 0.7,
        ),
        child: Column(
          children: [
            _virtualCardInfo(),
            if (widget.transaction.type != 'VIRTUAL-CARD') ...[
              _buildInfoRow(
                  Strings.date,
                  DateFormat('d MMM yyyy')
                      .format(widget.transaction.createdAt)),
              _buildDivider(),
              _buildInfoRow(Strings.transactionId, widget.transaction.trxId),
              _buildDivider(),
              _buildInfoRow(
                widget.transaction.type == 'Transfer Money'
                    ? isSend
                        ? Strings.transferAmount
                        : Strings.receiveAmount
                    : Strings.requestAmount,
                widget.transaction.requestAmount.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
              _buildInfoRow(
                Strings.charge,
                widget.transaction.totalCharge!.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
              _buildInfoRow(
                Strings.totalPayableAmount,
                widget.transaction.totalPayable.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
              _addMoneyInfo(),
              _buildInfoRowStatus(),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return DividerWidget(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.verticalSize * 0.2,
      ),
    );
  }

  Widget _buildInfoRow(String key, String value) {
    return DoubleSideTextWidget(
      keys: key,
      value: value,
      valueStyle: TypographyStyle.bodyMedium,
    );
  }

  _buildInfoRowStatus() {
    return widget.transaction.status == 1
        ? DoubleSideTextWidget(
            keys: Strings.status,
            value: Strings.success,
            valueStyle: TypographyStyle.bodyMedium,
            rightWidget: Row(
              mainAxisSize: mainMin,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: Dimensions.iconSizeDefault,
                ),
                Sizes.width.v5,
                TextWidget(
                  Strings.success,
                  typographyStyle: TypographyStyle.labelMedium,
                  color: Colors.green,
                ),
              ],
            ),
          )
        : widget.transaction.status == 2
            ? DoubleSideTextWidget(
                keys: Strings.status,
                value: Strings.success,
                valueStyle: TypographyStyle.bodyMedium,
                rightWidget: Row(
                  mainAxisSize: mainMin,
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      color: CustomColor.pending,
                      size: Dimensions.iconSizeDefault,
                    ),
                    Sizes.width.v5,
                    TextWidget(
                      Strings.pending,
                      typographyStyle: TypographyStyle.labelMedium,
                      color: CustomColor.pending,
                    ),
                  ],
                ),
              )
            : DoubleSideTextWidget(
                keys: Strings.status,
                value: Strings.success,
                valueStyle: TypographyStyle.bodyMedium,
                rightWidget: Row(
                  mainAxisSize: mainMin,
                  children: [
                    Icon(
                      Icons.block_outlined,
                      color: CustomColor.rejected,
                      size: Dimensions.iconSizeDefault,
                    ),
                    Sizes.width.v5,
                    TextWidget(
                      Strings.success,
                      typographyStyle: TypographyStyle.labelMedium,
                      color: CustomColor.rejected,
                    ),
                  ],
                ),
              );
  }

  _virtualCardInfo() {
    return widget.transaction.type == 'VIRTUAL-CARD'
        ? Column(
            crossAxisAlignment: crossStart,
            children: [
              _buildInfoRow(
                Strings.date,
                DateFormat('d MMM yyyy').format(widget.transaction.createdAt),
              ),
              _buildDivider(),
              _buildInfoRow(Strings.transactionId, widget.transaction.trxId),
              _buildDivider(),
              _buildInfoRow(
                Strings.requestAmount,
                widget.transaction.requestAmount.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
              _buildInfoRow(
                Strings.charge,
                widget.transaction.totalCharge!.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
              _buildInfoRowStatus(),
            ],
          )
        : SizedBox.shrink();
  }

  _addMoneyInfo() {
    return widget.transaction.type == 'ADD-MONEY'
        ? Column(
            crossAxisAlignment: crossStart,
            children: [
              _buildInfoRow(
                Strings.willGet,
                widget.transaction.requestAmount.toStringAsFixed(2) +
                    ' ' +
                    widget.transaction.requestCurrency,
              ),
              _buildDivider(),
            ],
          )
        : SizedBox.shrink();
  }
}
