import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

import '../../../base/api/services/deposit_service.dart';
import '../../../base/api/endpoint/api_endpoint.dart';
import '../../shared/bitel_success_screen.dart';
import '../../../base/utils/notification_store.dart';

class DepositCheckoutScreen extends StatefulWidget {
  const DepositCheckoutScreen(
      {super.key,
      required this.currency,
      required this.amount,
      this.destination = 'available'});
  final String currency;
  final String amount;
  final String? destination;

  @override
  State<DepositCheckoutScreen> createState() => _DepositCheckoutScreenState();
}

class _DepositCheckoutScreenState extends State<DepositCheckoutScreen>
    with WidgetsBindingObserver {
  static const _yellow = Color(0xFFFCD402);
  Future<({String id, Uri checkoutUrl})>? _checkout;
  ({String id, Uri checkoutUrl})? _intent;
  bool _checking = false;
  bool _pageLoading = true;
  String? _message;
  String? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCheckout();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _intent != null &&
        _status != 'paid') {
      _check(_intent!.id);
    }
  }

  void _startCheckout() {
    setState(() {
      _message = null;
      _status = null;
      _pageLoading = true;
      _checkout = DepositService.create(
          currency: widget.currency,
          amount: widget.amount,
          destination: widget.destination ?? 'available');
    });
  }

  bool _isReturnUrl(Uri? url, String id) =>
      url?.scheme == 'https' &&
      url?.host == Uri.parse(ApiConfig.mainDomain).host &&
      url?.path == '/api/paystack/return' &&
      url?.queryParameters['reference'] == id;

  Future<void> _check(String id) async {
    if (_checking || _status == 'paid') return;
    setState(() => _checking = true);
    try {
      final status = await DepositService.confirm(id);
      if (!mounted) return;
      if (status == 'paid') {
        setState(() {
          _status = 'paid';
          _message = 'Payment verified and credited.';
        });
        NotificationStore.addNotification(
          title: widget.destination == 'earnings'
              ? 'Earnings top-up successful'
              : 'Deposit successful',
          message:
              '₦${widget.amount} has been credited to your ${widget.destination == 'earnings' ? 'earning' : 'available'} balance.',
          type: 'deposit',
        );
        final receipt = BitelSuccessScreen(
          message: widget.destination == 'earnings'
              ? 'Your earnings top-up was successful'
              : 'Your deposit was successful',
          destination: 'Self',
          transactionId: id,
          paymentMethod: 'Paystack Bank Transfer',
          amount: num.tryParse(widget.amount.replaceAll(',', '')) ?? 0,
        );
        if (widget.destination == 'earnings') {
          await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => BitelSuccessScreen(
              message: receipt.message,
              destination: receipt.destination,
              transactionId: receipt.transactionId,
              paymentMethod: receipt.paymentMethod,
              amount: receipt.amount,
              actionLabel: 'Continue',
              onContinue: () => Navigator.of(context).pop(),
            ),
          ));
          if (!mounted) return;
          Navigator.of(context).pop(true);
          return;
        }
        Get.offAll(() => receipt);
        return;
      }
      setState(() {
        _status = status;
        _message = status == 'paid'
            ? 'Payment verified. Your Naira balance has been credited.'
            : status == 'failed'
                ? 'This checkout did not complete. Your balance was not credited.'
                : 'Payment is pending. Your balance updates after verification.';
      });
    } catch (_) {
      if (mounted)
        setState(() => _message =
            'Payment could not be verified yet. Check again shortly.');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
          title: const Text('Paystack bank transfer'),
          backgroundColor: const Color(0xFF1F1F1F),
          foregroundColor: Colors.white),
      body: FutureBuilder<({String id, Uri checkoutUrl})>(
        future: _checkout,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _centerState(
                Icons.wifi_off_rounded,
                'Checkout could not open',
                '${snapshot.error.toString().replaceFirst('Bad state: ', '')} No payment has been taken.',
                action: 'Try again',
                onPressed: _startCheckout);
          if (!snapshot.hasData)
            return _centerState(
                Icons.lock_outline_rounded,
                'Preparing secure checkout',
                'Creating your Paystack payment for ₦${widget.amount}.',
                busy: true);
          final intent = snapshot.data!;
          _intent = intent;
          if (_status == 'paid')
            return _centerState(
                Icons.check_circle_rounded, 'Deposit confirmed', _message!,
                action: 'Done',
                onPressed: () => Navigator.of(context).pop(true));
          return Column(children: [
            Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFF303030), Color(0xFF191919)])),
                child: Row(children: [
                  const Icon(Icons.lock_outline, color: _yellow, size: 19),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('Secure payment • ₦${widget.amount}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600))),
                ])),
            Expanded(
                child: Stack(children: [
              InAppWebView(
                initialUrlRequest:
                    URLRequest(url: WebUri(intent.checkoutUrl.toString())),
                initialSettings:
                    InAppWebViewSettings(useShouldOverrideUrlLoading: true),
                shouldOverrideUrlLoading: (_, navigation) async {
                  final uri =
                      Uri.tryParse(navigation.request.url?.toString() ?? '');
                  if (_isReturnUrl(uri, intent.id)) {
                    _check(intent.id);
                    return NavigationActionPolicy.CANCEL;
                  }
                  return NavigationActionPolicy.ALLOW;
                },
                onLoadStart: (_, url) {
                  if (mounted) setState(() => _pageLoading = true);
                  if (_isReturnUrl(
                      Uri.tryParse(url?.toString() ?? ''), intent.id))
                    _check(intent.id);
                },
                onLoadStop: (_, url) {
                  if (mounted) setState(() => _pageLoading = false);
                },
                onReceivedError: (_, request, error) {
                  if (request.isForMainFrame == true && mounted) {
                    setState(() {
                      _pageLoading = false;
                      _message =
                          'Checkout page could not load. Check your connection or payment status.';
                    });
                  }
                },
              ),
              if (_pageLoading)
                const LinearProgressIndicator(
                    color: _yellow, backgroundColor: Colors.transparent),
            ])),
            if (_message != null)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(_message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13))),
            SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _checking ? null : () => _check(intent.id),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: _yellow,
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder()),
                        child: Text(_checking
                            ? 'Verifying payment…'
                            : 'Check payment status'),
                      )),
                )),
          ]);
        },
      ),
    );
  }

  Widget _centerState(IconData icon, String title, String detail,
      {String? action, VoidCallback? onPressed, bool busy = false}) {
    return Center(
        child: Padding(
      padding: const EdgeInsets.all(26),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF272727),
                border: Border.all(color: _yellow.withValues(alpha: .45))),
            child: Icon(icon, color: _yellow, size: 34)),
        const SizedBox(height: 20),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 9),
        Text(detail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60, height: 1.4)),
        if (busy) ...[
          const SizedBox(height: 22),
          const CircularProgressIndicator(color: _yellow)
        ],
        if (action != null) ...[
          const SizedBox(height: 25),
          SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                    backgroundColor: _yellow,
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder()),
                child: Text(action),
              )),
        ],
      ]),
    ));
  }
}
