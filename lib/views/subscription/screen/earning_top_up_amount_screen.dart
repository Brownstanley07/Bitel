import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../add_money/screen/deposit_checkout_screen.dart';

class EarningTopUpAmountScreen extends StatefulWidget {
  const EarningTopUpAmountScreen({super.key, required this.suggestedAmount});

  final double suggestedAmount;

  @override
  State<EarningTopUpAmountScreen> createState() =>
      _EarningTopUpAmountScreenState();
}

class _EarningTopUpAmountScreenState extends State<EarningTopUpAmountScreen> {
  static const yellow = Color(0xFFFCD402);
  late final TextEditingController amountController;
  String? error;

  @override
  void initState() {
    super.initState();
    final suggested =
        widget.suggestedAmount < 100 ? 100 : widget.suggestedAmount;
    amountController = TextEditingController(
      text: NumberFormat('#,##0.00').format(suggested),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  double get amount =>
      double.tryParse(amountController.text.replaceAll(',', '')) ?? 0;

  Future<void> proceed() async {
    if (amount < 100 || amount > 150000000) {
      setState(() => error = 'Enter an amount from ₦100 to ₦150,000,000.');
      return;
    }
    final credited = await Get.to<bool>(() => DepositCheckoutScreen(
          currency: 'NGN',
          amount: amount.toStringAsFixed(2),
          destination: 'earnings',
        ));
    if (mounted && credited == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        appBar: AppBar(
          title: const Text('Top up Earning Balance'),
          backgroundColor: const Color(0xFF151515),
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('How much would you like to add?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                  'The confirmed bank transfer will go directly to your Earning Balance.',
                  style: TextStyle(color: Colors.white60, height: 1.4)),
              const SizedBox(height: 28),
              TextField(
                controller: amountController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final raw = newValue.text.replaceAll(',', '');
                    if (raw.isEmpty) return newValue;
                    if (!RegExp(r'^\d{1,9}(?:\.\d{0,2})?$').hasMatch(raw)) {
                      return oldValue;
                    }
                    final parts = raw.split('.');
                    final whole =
                        NumberFormat('#,##0').format(int.parse(parts.first));
                    final formatted =
                        parts.length == 2 ? '$whole.${parts.last}' : whole;
                    return TextEditingValue(
                      text: formatted,
                      selection:
                          TextSelection.collapsed(offset: formatted.length),
                    );
                  }),
                ],
                onChanged: (_) {
                  if (error != null) setState(() => error = null);
                },
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  prefixText: '₦  ',
                  prefixStyle: const TextStyle(color: yellow, fontSize: 26),
                  filled: true,
                  fillColor: const Color(0xFF1D1D1D),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF444444)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: yellow),
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: proceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: yellow,
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Continue to bank transfer',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ),
        ),
      );
}
