import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../base/utils/local_storage.dart';
import '../../../base/api/services/deposit_service.dart';
import '../../../base/api/services/earning_data_purchase_service.dart';
import 'earning_top_up_amount_screen.dart';
import '../../shared/bitel_success_screen.dart';

class MtnPaymentSummaryScreen extends StatefulWidget {
  const MtnPaymentSummaryScreen({
    super.key,
    required this.title,
    required this.price,
    required this.phone,
    this.validity = '',
    this.isBundle = true,
    this.planId,
    this.network = 'mtn',
  });

  final String title;
  final String price;
  final String phone;
  final String? validity;
  final bool? isBundle;
  final String? planId;
  final String network;

  @override
  State<MtnPaymentSummaryScreen> createState() => _MtnPaymentSummaryState();
}

class _MtnPaymentSummaryState extends State<MtnPaymentSummaryScreen> {
  static const yellow = Color(0xFFFCD402);
  bool expanded = true;
  late Future<double> earningsFuture;
  bool processing = false;
  String? pendingReference;

  @override
  void initState() {
    super.initState();
    earningsFuture = DepositService.earningBalance();
    DepositService.earningsRevision.addListener(_refreshEarnings);
  }

  void _refreshEarnings() {
    if (!mounted) return;
    setState(() => earningsFuture =
        DepositService.confirmedEarningsBalance != null
            ? Future.value(DepositService.confirmedEarningsBalance!)
            : DepositService.earningBalance());
  }

  @override
  void dispose() {
    DepositService.earningsRevision.removeListener(_refreshEarnings);
    super.dispose();
  }

  double get amount =>
      double.tryParse(widget.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

  bool get hasPendingPurchase {
    if (pendingReference != null) return true;
    if (widget.planId == null || widget.planId!.isEmpty) return false;
    try {
      return EarningDataPurchaseService.hasPendingRequest(
          widget.planId!, widget.phone);
    } catch (_) {
      return false;
    }
  }

  void _showSuccess(String reference) {
    Get.off(() => BitelSuccessScreen(
          message: widget.isBundle == false
              ? 'Your airtime purchase was successful'
              : 'Your data purchase was successful',
          destination: widget.phone,
          transactionId: reference,
          paymentMethod: 'Earning Balance',
          amount: amount,
        ));
  }

  Future<void> topUpEarnings() async {
    double balance;
    try {
      balance = await earningsFuture;
    } catch (_) {
      if (mounted) {
        Get.snackbar('Balance unavailable', 'Try loading your balance again.',
            backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      }
      return;
    }
    if (balance + .001 >= amount) return;
    final shortfall = amount - balance;
    if (!mounted) return;
    final credited = await Get.to<bool>(() => EarningTopUpAmountScreen(
          suggestedAmount: shortfall,
        ));
    if (mounted &&
        credited == true &&
        DepositService.confirmedEarningsBalance == null) {
      setState(() => earningsFuture = DepositService.earningBalance());
    }
  }

  Future<void> payFromEarnings() async {
    if (processing) return;
    if (!bundle && widget.planId == null) {
      setState(() => processing = true);
      try {
        final result = await EarningDataPurchaseService.purchaseAirtime(
          network: widget.network,
          phone: widget.phone,
          amount: widget.price,
        );
        if (result.status == 'successful') {
          DepositService.notifyEarningsChanged();
          _showSuccess(result.reference);
        } else {
          Get.snackbar('Purchase pending', 'Airtime delivery is processing.');
        }
      } catch (error) {
        Get.snackbar('Purchase failed',
            error.toString().replaceFirst('Bad state: ', ''));
      } finally {
        if (mounted) setState(() => processing = false);
      }
      return;
    }
    if (widget.planId == null || widget.planId!.isEmpty) return;
    if (!RegExp(r'^0[789][01]\d{8}$').hasMatch(widget.phone)) {
      Get.snackbar('Check phone number', 'Enter a valid Nigerian phone number.',
          backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      return;
    }
    setState(() => processing = true);
    try {
      if (pendingReference != null) {
        final state = await EarningDataPurchaseService.status(
          reference: pendingReference!,
          planId: widget.planId!,
          phone: widget.phone,
        );
        if (!mounted) return;
        if (state == 'successful') {
          final reference = pendingReference!;
          pendingReference = null;
          DepositService.notifyEarningsChanged();
          _showSuccess(reference);
        } else if (state == 'failed') {
          pendingReference = null;
          DepositService.notifyEarningsChanged();
          setState(() => earningsFuture = DepositService.earningBalance());
          Get.snackbar('Purchase failed',
              'The provider did not deliver the data. Your earning balance was refunded.',
              backgroundColor: const Color(0xFF242424),
              colorText: Colors.white);
        } else {
          Get.snackbar('Purchase pending',
              'Delivery is still processing. Tap Check status again shortly.',
              backgroundColor: const Color(0xFF242424),
              colorText: Colors.white);
        }
        return;
      }
      final balance = await DepositService.earningBalance();
      if (!mounted) return;
      setState(() => earningsFuture = Future.value(balance));
      if (balance + .001 < amount &&
          !EarningDataPurchaseService.hasPendingRequest(
              widget.planId!, widget.phone)) {
        Get.snackbar('Earning balance too low',
            'Top up your earnings to complete this purchase.',
            backgroundColor: const Color(0xFF242424), colorText: Colors.white);
        return;
      }
      final result = await EarningDataPurchaseService.purchase(
        planId: widget.planId!,
        phone: widget.phone,
        expectedPrice: amount.toStringAsFixed(2),
      );
      if (!mounted) return;
      setState(() => earningsFuture = DepositService.earningBalance());
      DepositService.notifyEarningsChanged();
      if (result.status == 'successful') {
        _showSuccess(result.reference);
      } else if (result.status == 'failed') {
        Get.snackbar('Purchase failed',
            'The provider did not deliver the data. Your earning balance was refunded.',
            backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      } else {
        setState(() => pendingReference = result.reference);
        Get.snackbar('Purchase pending',
            'The provider is processing this bundle. Tap Check status shortly.',
            backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      }
    } catch (error) {
      if (mounted) {
        Get.snackbar('Purchase could not complete',
            error.toString().replaceFirst('Bad state: ', ''),
            backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      }
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  bool get bundle => widget.isBundle ?? widget.title != 'Airtime Top Up';

  String get formattedPrice {
    final amount = num.tryParse(
      widget.price.replaceAll(RegExp(r'[^0-9.]'), ''),
    );
    return amount == null
        ? widget.price
        : '₦ ${NumberFormat('#,##0.00').format(amount)}';
  }

  String get planValidity {
    final validity = widget.validity?.trim() ?? '';
    if (validity.isNotEmpty) return validity;
    final match = RegExp(
      r'\b\d+\s*(?:days?|weeks?|months?|hours?)\b|\b(?:daily|weekly|monthly)\b',
      caseSensitive: false,
    ).firstMatch(widget.title);
    return match?.group(0) ?? 'Not specified';
  }

  bool get forSelf {
    final saved = LocalStorage.phoneNumber.replaceAll(RegExp(r'\D'), '');
    final entered = widget.phone.replaceAll(RegExp(r'\D'), '');
    return saved.isNotEmpty && saved == entered;
  }

  Widget sectionHeading(String title) => Row(children: [
        const Expanded(child: Divider(color: Color(0xFF353535), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              )),
        ),
        const Expanded(child: Divider(color: Color(0xFF353535), thickness: 1)),
      ]);

  Widget detail(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 17),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: Colors.white38, size: 15),
            const SizedBox(width: 7),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ]),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800)),
        ]),
      );

  Widget planCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(17, 18, 17, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF151F29), Color(0xFF17212A), Color(0xFF312520)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: .06)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(widget.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: yellow.withValues(alpha: .2)),
              ),
              child: Text(bundle ? 'Data' : 'Airtime',
                  style: const TextStyle(
                      color: yellow,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ),
            IconButton(
              onPressed: () => setState(() => expanded = !expanded),
              icon: Icon(
                  expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: 22),
              constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
              padding: EdgeInsets.zero,
            ),
          ]),
          if (expanded) ...[
            if (bundle)
              detail(Icons.access_time_outlined, 'Validity', planValidity),
            detail(Icons.payment_outlined, 'Price', formattedPrice),
            detail(
                Icons.phone_android_outlined,
                forSelf ? 'Purchase for self' : 'Purchase for',
                widget.phone.isEmpty
                    ? 'No phone number entered'
                    : widget.phone),
          ],
        ]),
      );

  Widget earningBalanceCard(AsyncSnapshot<double> snapshot) {
    final balance = snapshot.data;
    final canPay = balance != null && balance + .001 >= amount;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: canPay ? const Color(0xFF18232F) : const Color(0xFF1B1B1B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canPay ? yellow.withValues(alpha: .55) : Colors.white12,
        ),
      ),
      child: Row(children: [
        Icon(Icons.account_balance_wallet_outlined,
            color: canPay ? yellow : Colors.white38, size: 25),
        const SizedBox(width: 15),
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pay with Earning Balance',
                style: TextStyle(
                    color: canPay ? Colors.white : Colors.white54,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            const SizedBox(height: 5),
            Text(
                balance == null
                    ? snapshot.hasError
                        ? 'Balance unavailable'
                        : 'Loading balance?'
                    : 'Available: ?${NumberFormat('#,##0.00').format(balance)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            if (balance != null && !canPay)
              const Text('Top up to cover this plan',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        )),
        Icon(canPay ? Icons.check_circle : Icons.lock_outline,
            color: canPay ? yellow : Colors.white38, size: 22),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 22, 20),
              child: Row(children: [
                IconButton(
                  onPressed: Get.back,
                  icon: const Icon(Icons.arrow_back_ios_new,
                      color: Colors.white, size: 20),
                ),
                const Expanded(
                  child: Text('Payment Summary',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 42),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(19, 25, 19, 25),
                children: [
                  sectionHeading(
                      bundle ? 'Bundle you chose' : 'Top up you chose'),
                  const SizedBox(height: 17),
                  planCard(),
                  const SizedBox(height: 23),
                  sectionHeading('Payment'),
                  const SizedBox(height: 25),
                  FutureBuilder<double>(
                    future: earningsFuture,
                    builder: (context, snapshot) {
                      final needsTopUp = snapshot.hasData &&
                          snapshot.data! + .001 < amount &&
                          !hasPendingPurchase;
                      return Column(children: [
                        earningBalanceCard(snapshot),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: needsTopUp ? topUpEarnings : null,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Top up my earnings to purchase'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: yellow,
                              disabledForegroundColor: Colors.white38,
                              side: BorderSide(
                                  color: needsTopUp ? yellow : Colors.white24),
                              minimumSize: const Size.fromHeight(50),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                        if (snapshot.hasError)
                          TextButton(
                            onPressed: () => setState(() => earningsFuture =
                                DepositService.earningBalance()),
                            child: const Text('Retry balance',
                                style: TextStyle(color: yellow)),
                          ),
                      ]);
                    },
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(19, 14, 19, 18),
              decoration: const BoxDecoration(color: Color(0xFF1A1A1A)),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FutureBuilder<double>(
                  future: earningsFuture,
                  builder: (context, snapshot) {
                    final canPay =
                        snapshot.hasData && snapshot.data! + .001 >= amount;
                    final enabled =
                        !processing && (canPay || hasPendingPurchase);
                    return ElevatedButton(
                      onPressed: enabled ? payFromEarnings : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: yellow,
                        disabledBackgroundColor: const Color(0xFF484848),
                        foregroundColor: Colors.black,
                        disabledForegroundColor: Colors.white54,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                          processing
                              ? 'Processing…'
                              : hasPendingPurchase
                                  ? 'Check status'
                                  : 'Pay ($formattedPrice)',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                    );
                  },
                ),
              ),
            ),
          ]),
        ),
      );
}
