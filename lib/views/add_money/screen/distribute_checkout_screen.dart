import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'deposit_checkout_screen.dart';

/// Checkout for a naira-denominated Distribute & Earn deposit.
class DistributeCheckoutScreen extends StatefulWidget {
  const DistributeCheckoutScreen({super.key, required this.amount});

  final double amount;

  @override
  State<DistributeCheckoutScreen> createState() =>
      _DistributeCheckoutScreenState();
}

class _DistributeCheckoutScreenState extends State<DistributeCheckoutScreen> {
  static const _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    final amount = widget.amount.toStringAsFixed(2);
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 22, 8),
              child: Row(children: [
                IconButton(onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20)),
                const Expanded(child: Text('Payment Summary', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 18,
                        fontWeight: FontWeight.w800))),
                const SizedBox(width: 42),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(19, 18, 19, 24),
                children: [
                  _sectionHeading('Deposit you chose'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [
                        Color(0xFF202833),
                        Color(0xFF29221F),
                      ], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Amount to deposit',
                            style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text('₦$amount',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  _sectionHeading('Payment'),
                  const SizedBox(height: 22),
                  const Text('How would you like to pay?',
                      style: TextStyle(color: Colors.white, fontSize: 17)),
                  const SizedBox(height: 15),
                  _method(
                    icon: Icons.account_balance_rounded,
                    title: 'Bank transfer',
                    subtitle: 'Secure payment through Paystack',
                    selected: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 14, 19, 18),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Get.to(() => DepositCheckoutScreen(
                            currency: 'NGN',
                            amount: amount,
                          )),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _yellow,
                    disabledBackgroundColor: const Color(0xFF4A4A4A),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Continue with Paystack'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(String label) => Row(children: [
        const Expanded(child: Divider(color: Colors.white30)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: const TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        const Expanded(child: Divider(color: Colors.white30)),
      ]);

  Widget _method({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF303030), Color(0xFF191919)]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _yellow : Colors.white24),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? _yellow : Colors.white70),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          Icon(selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? _yellow : Colors.white54),
        ]),
      ),
    );
  }
}
