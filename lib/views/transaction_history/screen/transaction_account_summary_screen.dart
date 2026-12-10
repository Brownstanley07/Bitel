import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../base/utils/local_storage.dart';
import '../../logs/model/transaction_history_model.dart';
import '../controller/transaction_history_controller.dart';

/// Independent account summary layout for the Transaction History entry.
class TransactionAccountSummaryScreen extends StatefulWidget {
  const TransactionAccountSummaryScreen({super.key});

  @override
  State<TransactionAccountSummaryScreen> createState() =>
      _TransactionAccountSummaryScreenState();
}

class _TransactionAccountSummaryScreenState
    extends State<TransactionAccountSummaryScreen> {
  static const _yellow = Color(0xFFFCD402);
  static const _tabs = [
    'All',
    'Deposits',
    'Withdrawals',
    'Purchases',
    'Earnings',
  ];
  final _history = Get.isRegistered<TransactionHistoryController>()
      ? Get.find<TransactionHistoryController>()
      : Get.put(TransactionHistoryController());
  int _selectedTab = 0;

  String _category(Transaction item) {
    final text = '${item.type} ${item.remark ?? ''}'.toLowerCase();
    if (text.contains('refund') || text.contains('reversal')) return 'Refunds';
    if (text.contains('referral') || text.contains('reward')) return 'Rewards';
    if (text.contains('deposit') ||
        text.contains('add-money') ||
        text.contains('top-up')) return 'Deposits';
    if (text.contains('liquidat') ||
        text.contains('withdraw') ||
        text.contains('money-out')) return 'Withdrawals';
    if (text.contains('purchase') ||
        text.contains('airtime') ||
        text.contains('data') ||
        text.contains('payment')) return 'Purchases';
    if (text.contains('earning') ||
        text.contains('bonus') ||
        text.contains('profit')) return 'Earnings';
    return 'Adjustments';
  }

  bool _matches(Transaction item) =>
      _selectedTab == 0 || _category(item) == _tabs[_selectedTab];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = LocalStorage.fullName.trim().isNotEmpty
        ? LocalStorage.fullName.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Bitel user');
    final phone = LocalStorage.phoneNumber.trim();
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C0C0C),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Transaction History'),
      ),
      body: user == null
          ? const Center(
              child: Text('Sign in to view your account.',
                  style: TextStyle(color: Colors.white70)))
          : RefreshIndicator(
              color: _yellow,
              onRefresh: () async {
                await _history.getTransactionHistory();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFF303030),
                          child: Text(name[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(
                              phone.isEmpty
                                  ? 'No WhatsApp number saved'
                                  : phone,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13)),
                        ],
                      )),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    height: 44,
                    color: const Color(0xFF1B1B1B),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                          children: List.generate(_tabs.length, (index) {
                        final selected = _selectedTab == index;
                        return InkWell(
                          onTap: () => setState(() => _selectedTab = index),
                          child: Container(
                            width: MediaQuery.sizeOf(context).width / 3,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(
                                        color: selected
                                            ? _yellow
                                            : Colors.transparent,
                                        width: 2))),
                            child: Text(_tabs[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white60,
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500)),
                          ),
                        );
                      })),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Obx(() {
                    if (_history.isLoading &&
                        _history.transactionsList.isEmpty) {
                      return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                              child:
                                  CircularProgressIndicator(color: _yellow)));
                    }
                    final records = _history.visibleTransactions
                        .where(_matches)
                        .toList()
                      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                    if (records.isEmpty) return _emptyState();
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                          children: records.map(_historyRecord).toList()),
                    );
                  }),
                ],
              ),
            ),
    );
  }

  Widget _emptyState() {
    final category = _tabs[_selectedTab];
    final subject = category == 'All'
        ? 'transaction'
        : category == 'Purchases'
            ? 'purchase'
            : category == 'Earnings'
                ? 'earning'
                : category.substring(0, category.length - 1).toLowerCase();
    return SizedBox(
      height: (MediaQuery.sizeOf(context).height - 310).clamp(360.0, 700.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 88),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SvgPicture.asset('assets/icons/transaction_history_empty.svg',
              width: 142, height: 133),
          const SizedBox(height: 12),
          Text('No $subject history Yet',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          SizedBox(
            width: 275,
            child: Text('You currently do not have any $subject history.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12, height: 1.35)),
          ),
        ]),
      ),
    );
  }

  String _transactionStatus(Transaction item) {
    final status = int.tryParse(item.status.toString());
    if (status == 1) return 'Successful';
    if (status == 4) return 'Failed';
    if (status == 3) return 'On hold';
    if (status == 5) return 'Waiting';
    return 'Pending';
  }

  Widget _historyRecord(Transaction item) {
    final amount = num.tryParse(item.requestAmount.toString()) ?? 0;
    final status = _transactionStatus(item);
    final category = _category(item);
    final channel = item.gateway?.trim().isNotEmpty == true
        ? item.gateway!.trim()
        : 'Not recorded';
    final title = item.remark?.trim().isNotEmpty == true
        ? item.remark!.trim()
        : category == 'All'
            ? 'Transaction'
            : category;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: const Color(0xFF1B1B1B),
          borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
          child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600))),
        ),
        const Divider(height: 1, color: Color(0xFF333333)),
        SizedBox(
            height: 60,
            child: Row(children: [
              _historyMetric(
                  'Amount', '₦ ${NumberFormat('#,##0.##').format(amount)}'),
              Container(width: 1, color: const Color(0xFF333333)),
              _historyMetric('Date',
                  DateFormat('d MMM yyyy').format(item.createdAt.toLocal())),
              Container(width: 1, color: const Color(0xFF333333)),
              _historyMetric('Channel', channel),
            ])),
        const Divider(height: 1, color: Color(0xFF333333)),
        SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(children: [
                const Expanded(
                    child: Text('Transaction Status',
                        style: TextStyle(color: Colors.white, fontSize: 13))),
                Text(status,
                    style: TextStyle(
                        color: status == 'Successful'
                            ? const Color(0xFF26B578)
                            : status == 'Failed'
                                ? const Color(0xFFE85C52)
                                : _yellow,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ]),
            )),
        const Divider(height: 1, color: Color(0xFF333333)),
        InkWell(
          onTap: () => _showTransactionDetails(item),
          child: const SizedBox(
              height: 40,
              child: Center(
                  child: Text('View Details',
                      style: TextStyle(
                          color: _yellow,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600)))),
        ),
      ]),
    );
  }

  Widget _historyMetric(String label, String value) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 11.5)),
            const SizedBox(height: 4),
            Text(value,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  void _showTransactionDetails(Transaction item) {
    final amount = num.tryParse(item.requestAmount.toString()) ?? 0;
    final category = _category(item);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1B1B1B),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$category Details',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          _detailLine('Amount', '₦ ${NumberFormat('#,##0.00').format(amount)}'),
          _detailLine(
              'Date & Time',
              DateFormat('d MMM yyyy, h:mm a')
                  .format(item.createdAt.toLocal())),
          if (category == 'Deposits' || category == 'Earnings')
            _detailLine('Recipient', 'Self')
          else if (item.recipientLabel?.trim().isNotEmpty == true)
            _detailLine('Recipient', item.recipientLabel!.trim())
          else if (item.accountHolderName?.trim().isNotEmpty == true)
            _detailLine('Recipient', item.accountHolderName!.trim()),
          _detailLine(
              'Payment Method',
              item.gateway?.trim().isNotEmpty == true
                  ? item.gateway!.trim()
                  : 'Not recorded'),
          _detailLine('Transaction ID', item.trxId),
          _detailLine('Status', _transactionStatus(item)),
        ]),
      )),
    );
  }

  Widget _detailLine(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(color: Colors.white60, fontSize: 13))),
          Expanded(
              child: SelectableText(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Colors.white, fontSize: 13))),
        ]),
      );
}
