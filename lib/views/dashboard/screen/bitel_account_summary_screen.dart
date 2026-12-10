import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../base/api/services/bitel_wallet_cycle_service.dart';
import '../../../base/utils/local_storage.dart';
import '../../../routes/routes.dart';
import '../widget/home_skeleton.dart';
import 'mtn_refer_earn_screen.dart';

class BitelAccountSummaryScreen extends StatefulWidget {
  const BitelAccountSummaryScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<BitelAccountSummaryScreen> createState() =>
      _BitelAccountSummaryScreenState();
}

class _BitelAccountSummaryScreenState extends State<BitelAccountSummaryScreen> {
  static const _yellow = Color(0xFFFCD402);
  static const _card = Color(0xFF1B1B1B);
  static const _tabs = ['Deposits', 'Earnings', 'Liquidating', 'Referrals'];
  late int _selectedTab;
  final ScrollController _tabScroll = ScrollController();

  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
    BitelWalletCycleService.processPendingCycles();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _selectedTab == 3 && _tabScroll.hasClients) {
        _tabScroll.jumpTo(_tabScroll.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _tabScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C0C0C),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Account Summary'),
      ),
      body: user == null
          ? const Center(
              child: Text('Sign in to view your account.',
                  style: TextStyle(color: Colors.white70)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _userHeader(user),
                ),
                const SizedBox(height: 18),
                _tabBar(),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: [
                    if (_selectedTab == 0) _depositHistory(user.uid),
                    if (_selectedTab == 1)
                      _ledgerHistory(user.uid, const {'earning', 'bonus'}),
                    if (_selectedTab == 2)
                      _ledgerHistory(user.uid,
                          const {'liquidating', 'liquidation', 'withdrawal'}),
                    if (_selectedTab == 3) _referralHistory(user.uid),
                  ]),
                ),
              ],
            ),
    );
  }

  Widget _userHeader(User user) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        key: ValueKey('account-profile-${user.uid}'),
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData && !snapshot.hasError) {
            return const Row(children: [
              HomeSkeleton(width: 48, height: 48, radius: 24),
              SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                HomeSkeleton(width: 142, height: 15, radius: 6),
                SizedBox(height: 7),
                HomeSkeleton(width: 108, height: 12, radius: 5),
              ]),
            ]);
          }
          final profile = snapshot.data?.data();
          final name =
              (profile?['fullName']?.toString().trim().isNotEmpty == true)
                  ? profile!['fullName'].toString().trim()
                  : (user.displayName?.trim().isNotEmpty == true
                      ? user.displayName!.trim()
                      : LocalStorage.fullName.trim());
          final phone = (profile?['whatsappNumber']?.toString() ??
                  LocalStorage.phoneNumber)
              .trim();
          final shownName = name.isEmpty ? 'Bitel user' : name;
          return Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF303030),
                child: Text(shownName[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shownName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(phone.isEmpty ? 'No WhatsApp number saved' : phone,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
            ],
          );
        },
      );

  Widget _tabBar() => Container(
        height: 44,
        color: const Color(0xFF1B1B1B),
        child: SingleChildScrollView(
          controller: _tabScroll,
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
                            color: selected ? _yellow : Colors.transparent,
                            width: 2))),
                child: Text(_tabs[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: selected ? Colors.white : Colors.white60,
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500)),
              ),
            );
          })),
        ),
      );

  Widget _depositHistory(String uid) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey('account-deposits-$uid'),
        stream: FirebaseFirestore.instance
            .collection('deposits')
            .where('uid', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _errorState('deposits');
          if (!snapshot.hasData) return _loadingState();
          final records = snapshot.data!.docs.toList()
            ..sort((a, b) => _dateOf(b.data()).compareTo(_dateOf(a.data())));
          return _history(
            summary: _summaryCard(
              uid: uid,
              leftLabel: 'Available Balance',
              leftWalletKey: 'ngnKobo',
              rightLabel: 'Total Deposited',
              rightValue: records.fold<double>(
                0,
                (total, doc) => doc.data()['status'] == 'paid'
                    ? total + _units(doc.data())
                    : total,
              ),
              buttonLabel: 'Deposit',
              onPressed: () => Get.toNamed(Routes.addMoneyScreen),
            ),
            records
                .map((doc) => _record(
                      id: doc.id,
                      type: 'Deposit',
                      amount: _units(doc.data()),
                      status: doc.data()['status']?.toString() ?? 'pending',
                      date: _dateOf(doc.data()),
                      channel: _channelOf(doc.data()),
                    ))
                .toList(),
          );
        },
      );

  Widget _referralHistory(String uid) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey('account-referrals-$uid'),
        stream: FirebaseFirestore.instance
            .collection('walletLedger')
            .where('uid', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _errorState('referrals');
          if (!snapshot.hasData) return _loadingState();
          const types = {'referral', 'referral_bonus'};
          final records = snapshot.data!.docs
              .where((doc) => types
                  .contains(doc.data()['type']?.toString().toLowerCase() ?? ''))
              .toList()
            ..sort((a, b) => _dateOf(b.data()).compareTo(_dateOf(a.data())));
          return _history(
            summary: _summaryCard(
              uid: uid,
              leftLabel: 'Earning Balance',
              leftWalletKey: 'earningKobo',
              rightLabel: 'Referral Bonus',
              rightValue: records.fold<double>(
                  0, (total, doc) => total + _units(doc.data())),
              buttonLabel: 'Invite Friends',
              onPressed: () => Get.to(() => const MtnReferAndEarnScreen()),
            ),
            records
                .map((doc) => _record(
                      id: doc.id,
                      type: 'Referral Bonus',
                      amount: _units(doc.data()),
                      status: doc.data()['status']?.toString() ?? 'completed',
                      date: _dateOf(doc.data()),
                      channel: _channelOf(doc.data()),
                    ))
                .toList(),
          );
        },
      );

  Future<void> _confirmLiquidateCapital() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Liquidate Capital',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text(
          'Do you consent to liquidate your capital? After 71 hours, all funds in your Available Balance will move down to your Available Earnings.',
          style: TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _yellow,
              foregroundColor: Colors.black,
            ),
            child: const Text('Consent & Liquidate',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await BitelWalletCycleService.requestCapitalLiquidation();
      Get.snackbar(
        'Liquidation Requested',
        'Your Available Balance will move to Available Earnings after 71 hours.',
        backgroundColor: const Color(0xFF1A1A1A),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Liquidation',
        e.toString().replaceFirst('Bad state: ', ''),
        backgroundColor: const Color(0xFF1A1A1A),
        colorText: Colors.white,
      );
    }
  }

  Widget _ledgerHistory(String uid, Set<String> types) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey('account-ledger-${_selectedTab}-$uid'),
        stream: FirebaseFirestore.instance
            .collection('walletLedger')
            .where('uid', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _errorState(_tabs[_selectedTab]);
          if (!snapshot.hasData) return _loadingState();
          final records = snapshot.data!.docs
              .where((doc) => types
                  .contains(doc.data()['type']?.toString().toLowerCase() ?? ''))
              .toList()
            ..sort((a, b) => _dateOf(b.data()).compareTo(_dateOf(a.data())));
          return _history(
            summary: _summaryCard(
              uid: uid,
              leftLabel:
                  _selectedTab == 1 ? 'Earning Balance' : 'Available Balance',
              leftWalletKey: _selectedTab == 1 ? 'earningKobo' : 'ngnKobo',
              rightLabel:
                  _selectedTab == 1 ? 'Total Earned' : 'Total Liquidated',
              rightValue: records.fold<double>(
                  0, (total, doc) => total + _units(doc.data())),
              buttonLabel: _selectedTab == 1 ? 'Withdraw' : 'Liquidate',
              onPressed: _selectedTab == 1
                  ? () => Get.toNamed(Routes.moneyOutScreen)
                  : _confirmLiquidateCapital,
            ),
            records
                .map((doc) => _record(
                      id: doc.id,
                      type:
                          doc.data()['type']?.toString() ?? _tabs[_selectedTab],
                      amount: _units(doc.data()),
                      status: doc.data()['status']?.toString() ?? 'completed',
                      date: _dateOf(doc.data()),
                      channel: _channelOf(doc.data()),
                    ))
                .toList(),
          );
        },
      );

  Widget _history(List<Widget> records, {required Widget summary}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty) _emptyState() else ...records,
        ],
      );

  Widget _summaryCard({
    required String uid,
    required String leftLabel,
    required String leftWalletKey,
    required String rightLabel,
    required double rightValue,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('wallets')
            .doc(uid)
            .snapshots(),
        builder: (context, snapshot) {
          final walletValue =
              ((snapshot.data?.data()?[leftWalletKey] as num?) ?? 0) / 100;
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                  colors: [Color(0xFFFFD84D), Color(0xFFFFC107)]),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _summaryValue(leftLabel, _naira(walletValue), false),
                    _summaryValue(rightLabel, _naira(rightValue), true),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A0A0A),
                      foregroundColor: _yellow,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(buttonLabel,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _summaryValue(String label, String value, bool alignRight) => Column(
        crossAxisAlignment:
            alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w900)),
        ],
      );

  Widget _record({
    required String id,
    required String type,
    required double amount,
    required String status,
    required DateTime date,
    required String channel,
  }) {
    final state = status.toLowerCase();
    final success =
        state == 'paid' || state == 'completed' || state == 'success';
    final failed = state == 'failed' || state == 'rejected';
    final statusLabel = success
        ? 'Successful'
        : failed
            ? 'Failed'
            : 'Pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(color: _card, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
          child: Align(
              alignment: Alignment.centerLeft,
              child: Text(type,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600))),
        ),
        const Divider(height: 1, color: Color(0xFF333333)),
        SizedBox(
            height: 60,
            child: Row(children: [
              _recordCell('Amount', _naira(amount)),
              Container(width: 1, color: const Color(0xFF333333)),
              _recordCell('Date', DateFormat('d MMM yyyy').format(date)),
              Container(width: 1, color: const Color(0xFF333333)),
              _recordCell('Channel', channel),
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
                Text(statusLabel,
                    style: TextStyle(
                        color: success
                            ? const Color(0xFF26B578)
                            : failed
                                ? const Color(0xFFE85C52)
                                : _yellow,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ]),
            )),
        const Divider(height: 1, color: Color(0xFF333333)),
        InkWell(
          onTap: () => _showRecordDetails(
              id: id,
              type: type,
              amount: amount,
              status: statusLabel,
              date: date),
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

  Widget _recordCell(String label, String value) => Expanded(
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

  void _showRecordDetails(
      {required String id,
      required String type,
      required double amount,
      required String status,
      required DateTime date}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Transaction Information',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          _detailLine('Type', type),
          _detailLine('Amount', _naira(amount)),
          _detailLine('Date & Time', _formatDate(date)),
          _detailLine('Transaction ID', id),
          _detailLine('Status', status),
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

  Widget _emptyState() {
    final subject = _tabs[_selectedTab] == 'Earnings'
        ? 'earning'
        : _tabs[_selectedTab] == 'Liquidating'
            ? 'liquidation'
            : _tabs[_selectedTab]
                .substring(0, _tabs[_selectedTab].length - 1)
                .toLowerCase();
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
              child: Text(
                  'You currently do not have any '
                  '$subject history.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 12, height: 1.35))),
        ]),
      ),
    );
  }

  Widget _errorState(String section) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
            'The $section records could not be loaded. Please try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70)),
      );

  Widget _loadingState() => Column(
        children: List.generate(
            3,
            (_) => Container(
                  height: 182,
                  margin: const EdgeInsets.only(bottom: 10),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      color: _card, borderRadius: BorderRadius.circular(18)),
                  child: Column(children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(14, 13, 14, 12),
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child:
                              HomeSkeleton(width: 128, height: 16, radius: 7)),
                    ),
                    const Divider(height: 1, color: Color(0xFF333333)),
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      child: Row(children: const [
                        Expanded(
                            child: HomeSkeleton(
                                width: double.infinity, height: 30, radius: 6)),
                        SizedBox(width: 13),
                        Expanded(
                            child: HomeSkeleton(
                                width: double.infinity, height: 30, radius: 6)),
                        SizedBox(width: 13),
                        Expanded(
                            child: HomeSkeleton(
                                width: double.infinity, height: 30, radius: 6)),
                      ]),
                    )),
                    const Divider(height: 1, color: Color(0xFF333333)),
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      child: Row(children: [
                        HomeSkeleton(width: 132, height: 13, radius: 6),
                        Spacer(),
                        HomeSkeleton(width: 64, height: 13, radius: 6),
                      ]),
                    ),
                    const Divider(height: 1, color: Color(0xFF333333)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 11),
                      child: HomeSkeleton(width: 92, height: 14, radius: 6),
                    ),
                  ]),
                )),
      );

  DateTime _dateOf(Map<String, dynamic> data) {
    final value = data['createdAt'] ?? data['paidAt'];
    return value is Timestamp
        ? value.toDate()
        : DateTime.fromMillisecondsSinceEpoch(0);
  }

  double _units(Map<String, dynamic> data) =>
      ((data['amountUnits'] as num?) ?? 0) / 100;

  String _channelOf(Map<String, dynamic> data) {
    for (final key in ['paymentMethod', 'channel', 'gateway', 'method']) {
      final value = data[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return 'Not recorded';
  }

  String _naira(double amount) => '₦${NumberFormat('#,##0.00').format(amount)}';

  String _formatDate(DateTime date) {
    if (date.millisecondsSinceEpoch == 0) return 'Date unavailable';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} $hour:$minute';
  }
}
