import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../../../base/api/endpoint/api_endpoint.dart';
import '../../../routes/routes.dart';
import '../../add_money/screen/deposit_checkout_screen.dart';

import '../../logs/model/transaction_history_model.dart';
import '../../dashboard/widget/home_skeleton.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  static const _yellow = Color(0xFFFFD000);
  static const _card = Color(0xFF1E1E22);
  final _search = TextEditingController();
  bool _searching = false;
  Future<List<Transaction>>? _payments;

  @override
  void initState() {
    super.initState();
    _payments = _loadPayments();
  }

  Future<List<Transaction>> _loadPayments() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to view payments.');
    final token = await user.getIdToken();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/firebase/user/payment/history'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200)
      throw StateError('Payment history is unavailable.');
    final rows =
        (jsonDecode(response.body) as Map<String, dynamic>)['payments'] as List;
    return rows.map((row) {
      final data = row as Map<String, dynamic>;
      final state = data['status']?.toString() ?? 'pending';
      return Transaction(
        type: data['kind']?.toString() ?? 'Payment',
        trxId: data['reference']?.toString() ?? '',
        gateway: data['method']?.toString(),
        requestAmount: data['amount'],
        requestCurrency: 'NGN',
        totalCharge: 0,
        status: state == 'success' || state == 'successful'
            ? 1
            : state == 'failed'
                ? 4
                : 2,
        createdAt: DateTime.tryParse(data['created_at']?.toString() ?? '') ??
            DateTime.now(),
        accountNumber: data['recipient']?.toString(),
        recipientLabel: data['recipient_label']?.toString(),
      );
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _title(Transaction item) {
    final remark = item.remark?.trim() ?? '';
    if (remark.isNotEmpty) return remark;
    final type = item.type.toLowerCase();
    if (type.contains('airtime')) return 'Airtime Recharge';
    if (type.contains('data')) return 'Data Bundle';
    if (type.contains('add-money')) return 'Deposit';
    if (type.contains('money-out')) return 'Withdrawal';
    return item.type.replaceAll('-', ' ');
  }

  num _amount(Transaction item) =>
      num.tryParse(item.requestAmount.toString()) ??
      item.totalPayable ??
      item.receiveAmount ??
      0;

  String _status(Transaction item) {
    if (item.status == 1 || item.status == '1') return 'Success';
    if (item.status == 2 || item.status == '2') return 'Pending';
    return 'Failed';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            SizedBox(
              height: 56,
              child: Row(children: [
                SizedBox(
                    width: 56,
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 19),
                    )),
                Expanded(
                    child: Text(
                        _searching ? 'Search History' : 'Payment History',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600))),
                SizedBox(
                    width: 80,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _searching = !_searching;
                        _search.clear();
                      }),
                      child: Text(_searching ? 'Cancel' : 'Search',
                          style:
                              const TextStyle(color: _yellow, fontSize: 14.5)),
                    )),
              ]),
            ),
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                child: TextField(
                  controller: _search,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search payments',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: _yellow),
                    filled: true,
                    fillColor: _card,
                    border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            Container(
              width: double.infinity,
              color: const Color(0xFF101010),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: const Row(children: [
                Expanded(
                    child: Text(
                        'View deposits, top-ups, withdrawals and service payments.',
                        style: TextStyle(
                            color: Color(0xFFB7B7B9),
                            fontSize: 13.5,
                            height: 1.35))),
                SizedBox(width: 14),
                CircleAvatar(
                    radius: 12,
                    backgroundColor: Color(0xFF69696B),
                    child: Text('!',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold))),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              const Expanded(
                  child: Divider(
                      color: Color(0xFF343438), indent: 16, endIndent: 14)),
              const Text('Payment Details',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600)),
              const Expanded(
                  child: Divider(
                      color: Color(0xFF343438), indent: 14, endIndent: 16)),
            ]),
            const SizedBox(height: 12),
            Expanded(
                child: FutureBuilder<List<Transaction>>(
                    future: _payments ??= _loadPayments(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData && !snapshot.hasError) {
                        return _paymentSkeleton();
                      }
                      if (snapshot.hasError)
                        return Center(
                            child: TextButton(
                                onPressed: () =>
                                    setState(() => _payments = _loadPayments()),
                                child: const Text(
                                    'Payment history unavailable. Tap to retry.',
                                    style: TextStyle(color: _yellow))));
                      final query = _search.text.trim().toLowerCase();
                      final records = (snapshot.data ?? <Transaction>[])
                          .where((item) =>
                              query.isEmpty ||
                              '${_title(item)} ${item.trxId} ${item.gateway ?? ''} ${item.accountNumber ?? ''}'
                                  .toLowerCase()
                                  .contains(query))
                          .toList()
                        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                      return RefreshIndicator(
                        color: _yellow,
                        onRefresh: () async {
                          final updated = _loadPayments();
                          setState(() => _payments = updated);
                          await updated;
                        },
                        child: records.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: const [
                                    SizedBox(height: 130),
                                    Center(
                                        child: Text('No payments found',
                                            style: TextStyle(
                                                color: Colors.white70)))
                                  ])
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 130),
                                itemCount: records.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, index) =>
                                    _cardFor(records[index]),
                              ),
                      );
                    })),
          ]),
        ),
      );

  Widget _paymentSkeleton() => ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 130),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: _card, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
              child: Row(children: const [
                Expanded(
                    child: HomeSkeleton(
                        width: double.infinity, height: 16, radius: 7)),
                SizedBox(width: 22),
                HomeSkeleton(width: 58, height: 21, radius: 11),
              ]),
            ),
            const Divider(height: 1, color: Color(0xFF343438)),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(children: const [
                Expanded(
                    child: HomeSkeleton(
                        width: double.infinity, height: 28, radius: 6)),
                SizedBox(width: 15),
                Expanded(
                    child: HomeSkeleton(
                        width: double.infinity, height: 28, radius: 6)),
                SizedBox(width: 15),
                Expanded(
                    child: HomeSkeleton(
                        width: double.infinity, height: 28, radius: 6)),
              ]),
            )),
            const Divider(height: 1, color: Color(0xFF343438)),
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 11, 14, 11),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: HomeSkeleton(width: 145, height: 15, radius: 7)),
            ),
          ]),
        ),
      );

  Widget _cardFor(Transaction item) {
    final status = _status(item);
    final date = DateFormat('dd/MM/yyyy').format(item.createdAt.toLocal());
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(color: _card, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
          child: Row(children: [
            Expanded(
                child: Text(
                    '${_title(item)} (₦ ${NumberFormat('#,##0.##').format(_amount(item))})',
                    softWrap: true,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
              decoration: BoxDecoration(
                  color: status == 'Failed'
                      ? const Color(0xFFE42E20)
                      : status == 'Success'
                          ? const Color(0xFF15905F)
                          : const Color(0xFFAA801A),
                  borderRadius: BorderRadius.circular(14)),
              child: Text(status,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
        const Divider(height: 1, color: Color(0xFF343438)),
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              _cell(
                  item.recipientLabel ?? 'Recipient',
                  (item.accountNumber?.isNotEmpty ?? false)
                      ? item.accountNumber!
                      : 'Not recorded'),
              Container(width: 1, height: 32, color: const Color(0xFF343438)),
              _cell('Date', date),
              Container(width: 1, height: 32, color: const Color(0xFF343438)),
              _cell(
                  'Payment Method',
                  (item.gateway?.isNotEmpty ?? false)
                      ? item.gateway!
                      : 'Not recorded'),
            ])),
        const Divider(height: 1, color: Color(0xFF343438)),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 9),
          child: Row(children: [
            Expanded(
                child: TextButton(
              onPressed: () => _showDetails(item),
              style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft, padding: EdgeInsets.zero),
              child: const Text('Transaction Information',
                  style: TextStyle(color: _yellow, fontSize: 13.5)),
            )),
            if (status == 'Failed')
              OutlinedButton(
                onPressed: () => _showDetails(item),
                style: OutlinedButton.styleFrom(
                    foregroundColor: _yellow,
                    side: const BorderSide(color: _yellow),
                    minimumSize: const Size(98, 32),
                    shape: const StadiumBorder()),
                child: const Text('Retry',
                    style:
                        TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _cell(String title, String value) => Expanded(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(title,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFADADB0), fontSize: 11)),
          const SizedBox(height: 6),
          Text(value,
              maxLines: 3,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 11.5)),
        ]),
      ));

  void _showDetails(Transaction item) {
    Get.to(() => _PaymentReceiptScreen(item: item));
  }
}

class _PaymentReceiptScreen extends StatelessWidget {
  const _PaymentReceiptScreen({required this.item});

  final Transaction item;
  static const _yellow = Color(0xFFFFD000);

  String get _status => item.status == 1 || item.status == '1'
      ? 'Success'
      : item.status == 2 || item.status == '2'
          ? 'Pending'
          : 'Failed';

  String get _title => item.type.trim().isEmpty ? 'Payment' : item.type;

  void _retry() {
    final title = _title.toLowerCase();
    if (title == 'deposit' || title == 'earnings top-up') {
      final amount = num.tryParse(item.requestAmount.toString()) ?? 0;
      if (amount < 100) return;
      Get.to(() => DepositCheckoutScreen(
            currency: 'NGN',
            amount: amount.toStringAsFixed(2),
            destination: title == 'earnings top-up' ? 'earnings' : 'available',
          ));
      return;
    }
    if (title.contains('airtime')) {
      Get.toNamed(Routes.airtimeScreen);
    } else if (title.contains('data') || title.contains('bundle')) {
      Get.toNamed(Routes.dataScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = num.tryParse(item.requestAmount.toString()) ?? 0;
    final retryable = _status == 'Failed' &&
        (_title.toLowerCase() == 'deposit' ||
            _title.toLowerCase() == 'earnings top-up' ||
            _title.toLowerCase().contains('airtime') ||
            _title.toLowerCase().contains('data') ||
            _title.toLowerCase().contains('bundle'));
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
            top: 0,
            bottom: null,
            child: Container(height: 290, color: _yellow)),
        SafeArea(
            child: Column(children: [
          SizedBox(
              height: 86,
              child: Row(children: [
                IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.black)),
                Expanded(
                    child: Text(_title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        softWrap: true,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 19,
                            fontWeight: FontWeight.w600))),
                const SizedBox(width: 48),
              ])),
          Expanded(
              child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: ClipPath(
              clipper: _ReceiptEdgeClipper(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 52),
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(26))),
                child: Column(children: [
                  Container(
                      height: 55,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: const Color(0xFFF5F6FA),
                          borderRadius: BorderRadius.circular(11)),
                      child: const Text('BITEL',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2))),
                  _row('Amount:',
                      '₦ ${NumberFormat('#,##0.##').format(amount)}'),
                  _row(
                      'Transaction Details:',
                      _status == 'Failed'
                          ? 'Payment issue, please retry'
                          : _status == 'Pending'
                              ? 'Payment is processing'
                              : item.remark?.isNotEmpty == true
                                  ? item.remark!
                                  : _title),
                  _row(
                      'Date of Transaction:',
                      DateFormat('d MMM yyyy h.mm a')
                          .format(item.createdAt.toLocal())),
                  _row('Transaction ID:', item.trxId),
                  _row(
                      'Payment Method:',
                      item.gateway?.isNotEmpty == true
                          ? item.gateway!
                          : 'Not recorded'),
                  _row(
                      '${item.recipientLabel ?? 'Recipient'}:',
                      item.accountNumber?.isNotEmpty == true
                          ? item.accountNumber!
                          : 'Not recorded'),
                  _row('Transaction Status:', _status, status: true),
                ]),
              ),
            ),
          )),
          if (retryable)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 42),
              child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                      onPressed: _retry,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _yellow,
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder()),
                      child: const Text('Retry Transaction',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)))),
            ),
        ])),
      ]),
    );
  }

  Widget _row(String label, String value, {bool status = false}) =>
      Column(children: [
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 21),
            child: Row(children: [
              Expanded(
                  flex: 4,
                  child: Text(label,
                      style: const TextStyle(
                          color: Color(0xFF737789), fontSize: 14))),
              Expanded(
                  flex: 5,
                  child: status
                      ? Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 17, vertical: 5),
                              decoration: BoxDecoration(
                                  color: _status == 'Failed'
                                      ? const Color(0xFFE42E20)
                                      : _status == 'Success'
                                          ? const Color(0xFF15905F)
                                          : const Color(0xFFAA801A),
                                  borderRadius: BorderRadius.circular(18)),
                              child: Text(value,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700))))
                      : SelectableText(value,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              color: Colors.black, fontSize: 14))),
            ])),
        const Divider(height: 1, color: Color(0xFFE2E3E7)),
      ]);
}

class _ReceiptEdgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 26)
      ..quadraticBezierTo(0, 0, 26, 0)
      ..lineTo(size.width - 26, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 26)
      ..lineTo(size.width, size.height - 7);
    for (double x = size.width; x > 0; x -= 16) {
      path.quadraticBezierTo(x - 8, size.height + 7,
          (x - 16).clamp(0, size.width).toDouble(), size.height - 7);
    }
    return path
      ..lineTo(0, 26)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
