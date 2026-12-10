import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../base/utils/local_storage.dart';
import '../../dashboard/widget/bitel_logout_sheet.dart';
import 'package:ibanking/base/widgets/shimmer_list_widget.dart';

import '../../../base/utils/basic_import.dart';
import '../controller/transaction_history_controller.dart';

part 'transaction_history_mobile_screen.dart';
part 'transaction_history_tablet_screen.dart';
part '../widget/filter_widget.dart';

class TransactionHistoryScreen extends GetView<TransactionHistoryController> {
  const TransactionHistoryScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: TransactionHistoryMobileScreen(),
      tablet: TransactionHistoryTabletScreen(),
    );
  }
}
