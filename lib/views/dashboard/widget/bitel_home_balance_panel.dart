import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../base/api/services/deposit_service.dart';
import '../../../base/api/services/free_data_bonus_service.dart';
import '../../money_out/screen/bitel_bank_withdraw_screen.dart';
import '../../../routes/routes.dart';
import '../screen/bitel_account_summary_screen.dart';
import 'bitel_network_picker.dart';
import 'home_skeleton.dart';

class BitelHomeBalancePanel extends StatefulWidget {
  const BitelHomeBalancePanel({super.key});

  @override
  State<BitelHomeBalancePanel> createState() => _BitelHomeBalancePanelState();
}

class _BitelHomeBalancePanelState extends State<BitelHomeBalancePanel> {
  static const _yellow = Color(0xFFFCD402);
  Future<double>? _balanceFuture;
  Future<double>? _earningsFuture;
  Future<int>? _freeDataFuture;
  double? _lastBalance;
  double? _lastEarnings;
  DateTime _lastUpdated = DateTime.now();
  double _spinTurns = 0.0;
  bool _balancesVisible = true;

  String _displayAmount(double? amount) {
    if (!_balancesVisible) return '₦  *  *  *  *';
    return '₦${(amount ?? 0).toStringAsFixed(2)}';
  }

  Widget _visibilityButton() => IconButton(
        onPressed: () => setState(() => _balancesVisible = !_balancesVisible),
        visualDensity: VisualDensity.compact,
        tooltip: _balancesVisible ? 'Hide balances' : 'Show balances',
        icon: Icon(
          _balancesVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: Colors.white70,
          size: 18,
        ),
      );

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  void _manualRefresh() {
    setState(() {
      _spinTurns += 1.0;
      _lastUpdated = DateTime.now();
      _balanceFuture = DepositService.balance();
      _earningsFuture = DepositService.earningBalance();
      _freeDataFuture = FreeDataBonusService.remainingMegabytes();
    });
  }

  @override
  void initState() {
    super.initState();
    _balanceFuture = DepositService.balance();
    _earningsFuture = DepositService.earningBalance();
    _freeDataFuture = FreeDataBonusService.remainingMegabytes();
    DepositService.earningsRevision.addListener(_refreshEarnings);
    DepositService.balanceRevision.addListener(_refreshBalance);
  }

  void _refreshEarnings() {
    if (mounted)
      setState(() => _earningsFuture =
          DepositService.confirmedEarningsBalance != null
              ? Future.value(DepositService.confirmedEarningsBalance!)
              : DepositService.earningBalance());
  }

  void _refreshBalance() {
    if (mounted)
      setState(() {
        _balanceFuture = DepositService.confirmedAvailableBalance != null
            ? Future.value(DepositService.confirmedAvailableBalance!)
            : DepositService.balance();
        _freeDataFuture = FreeDataBonusService.remainingMegabytes();
      });
  }

  @override
  void dispose() {
    DepositService.earningsRevision.removeListener(_refreshEarnings);
    DepositService.balanceRevision.removeListener(_refreshBalance);
    super.dispose();
  }

  Future<void> _openDeposit() async {
    await Get.toNamed(Routes.addMoneyScreen, arguments: {'mode': 'invest'});
    if (mounted)
      setState(() {
        _balanceFuture = DepositService.balance();
        _earningsFuture = DepositService.earningBalance();
        _freeDataFuture = FreeDataBonusService.remainingMegabytes();
      });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(15, 17, 15, 0),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF343434), Color(0xFF202020), Color(0xFF181818)],
              stops: [0, .52, 1],
            ),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFF414141), width: .6),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 18,
                  offset: Offset(0, 7)),
            ],
          ),
          child: Column(
            children: [
              _walletBalanceTile(),
              const SizedBox(height: 11),
              FutureBuilder<double>(
                future: _earningsFuture ??= DepositService.earningBalance(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) _lastEarnings = snapshot.data;
                  final value = snapshot.data ?? _lastEarnings;
                  return _balanceTile(
                    title: 'Available earnings',
                    value: _displayAmount(value),
                    isLoading: value == null && !snapshot.hasError,
                    bonus: snapshot.hasError && value == null
                        ? 'Earning balance temporarily unavailable'
                        : 'Verified earnings and top-ups appear here',
                    button: 'Withdraw',
                    icon: Icons.account_balance_outlined,
                    onTap: () => Get.toNamed(Routes.moneyOutScreen),
                  );
                },
              ),
              FutureBuilder<int>(
                future: _freeDataFuture ??=
                    FreeDataBonusService.remainingMegabytes(),
                builder: (context, snapshot) {
                  final mb = snapshot.data ?? 0;
                  final hasFreeData = mb > 0;
                  return GestureDetector(
                    onTap: () {
                      if (hasFreeData) {
                        showBitelNetworkPicker(
                            context, BitelNetworkAction.freeData);
                      } else {
                        _openDeposit();
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: const BoxDecoration(
                        color: Color(0xFF991B1B),
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(10)),
                      ),
                      child: Text(
                        hasFreeData
                            ? '${mb}MB free data available • Choose your network and plan'
                            : (_lastBalance ?? 0) > 0
                                ? 'No free data available yet • Deposit to earn more'
                                : 'Deposit ₦5,000 or more to unlock free data',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hasFreeData
                              ? const Color(0xFF4ADE80)
                              : _yellow,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 39,
                child: ElevatedButton(
                  onPressed: () =>
                      Get.to(() => const BitelAccountSummaryScreen()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _yellow,
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Withdraw Capital',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Balance last updated at ${_formatTime(_lastUpdated)}',
              style: const TextStyle(color: Colors.white60, fontSize: 12.5),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _manualRefresh,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _yellow.withValues(alpha: 0.7),
                    width: 1.2,
                  ),
                ),
                child: AnimatedRotation(
                  turns: _spinTurns,
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: _yellow,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _walletBalanceTile() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null)
      return _balanceTile(
        title: 'Available balance',
        value: _displayAmount(0),
        bonus: 'Sign in to view your balance',
        button: 'Deposit',
        icon: Icons.account_balance_wallet_outlined,
        onTap: _openDeposit,
        trailing: _visibilityButton(),
      );
    return FutureBuilder<double>(
      future: _balanceFuture ??= DepositService.balance(),
      builder: (context, snapshot) {
        if (snapshot.hasData) _lastBalance = snapshot.data;
        final ngn = snapshot.data ?? _lastBalance;
        return _balanceTile(
          title: 'Available balance',
          value: _displayAmount(ngn),
          isLoading: ngn == null && !snapshot.hasError,
          bonus: snapshot.hasError && ngn == null
              ? 'Balance temporarily unavailable'
              : 'Verified deposits appear here',
          button: 'Deposit',
          icon: Icons.account_balance_wallet_outlined,
          onTap: _openDeposit,
          trailing: _visibilityButton(),
        );
      },
    );
  }

  Widget _balanceTile({
    required String title,
    required String value,
    required String bonus,
    required String button,
    required IconData icon,
    required VoidCallback onTap,
    Widget? trailing,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B3A38), Color(0xFF252525), Color(0xFF191919)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF444444), width: .55),
        boxShadow: const [
          BoxShadow(
              color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              if (trailing != null) trailing,
              OutlinedButton.icon(
                onPressed: onTap,
                icon: Icon(icon, size: 13),
                label: Text(button, style: const TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF777777), width: .7),
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 20,
            child: AnimatedSwitcher(
              duration: MediaQuery.maybeOf(context)?.disableAnimations == true
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: isLoading
                  ? const HomeSkeleton(
                      key: ValueKey('balance-skeleton'), width: 118, height: 19)
                  : Text(value,
                      key: const ValueKey('balance-value'),
                      style: const TextStyle(
                          color: _yellow,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          letterSpacing: .35)),
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 13,
            child: AnimatedSwitcher(
              duration: MediaQuery.maybeOf(context)?.disableAnimations == true
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: isLoading
                  ? const HomeSkeleton(
                      key: ValueKey('caption-skeleton'), width: 178, height: 11)
                  : Text(bonus,
                      key: const ValueKey('caption-value'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 10)),
            ),
          ),
        ],
      ),
    );
  }
}
