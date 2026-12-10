part of 'add_money_screen.dart';

class AddMoneyMobileScreen extends StatefulWidget {
  const AddMoneyMobileScreen({super.key});

  @override
  State<AddMoneyMobileScreen> createState() => _AddMoneyMobileScreenState();
}

class _AddMoneyMobileScreenState extends State<AddMoneyMobileScreen> {
  static const Color _yellow = Color(0xFFFCD402);

  int _tabIndex = 1;
  String _depositCurrency = 'NGN';
  final bool _bonusPlanSelected = true;
  final TextEditingController _amountCtrl = TextEditingController();

  final List<int> _quickAmounts = const [5000, 10000, 25000, 50000, 100000];
  final List<(String, String, String, double)> _dataEarningRanges = const [
    (
      'Data Earning',
      '₦5,000 – ₦1,000,000',
      '50MB – 10GB data earning',
      5000,
    ),
    (
      'Data Distribution',
      '₦1,000,000 – ₦50,000,000',
      '10GB – 500GB data earning',
      1000000,
    ),
    (
      'Data Distribution',
      '₦50,000,000 – ₦150,000,000',
      '500GB – 1.5TB data earning',
      50000000,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map && args['mode'] == 'invest') {
      _tabIndex = 1;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  double get _parsedAmount {
    final cleaned = _amountCtrl.text.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  void _addPresetAmount(int add) {
    final next = (_parsedAmount + add).toInt();
    setState(() {
      _amountCtrl.text = _formatInt(next);
    });
  }

  String _formatInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      buf.write(s[i]);
      if (revIdx > 1 && revIdx % 3 == 1) {
        buf.write(',');
      }
    }
    return buf.toString();
  }

  void _proceed([double? overrideAmount]) {
    final amt = overrideAmount ?? _parsedAmount;
    final minimum = _tabIndex == 0 && _depositCurrency == 'USDT' ? 5 : 100;
    if (amt < minimum) {
      Get.snackbar(
        'Minimum Amount',
        _tabIndex == 0 && _depositCurrency == 'USDT'
            ? 'Please enter at least 5 USDT to continue'
            : 'Please enter at least ₦1,000 to continue',
        backgroundColor: const Color(0xFF1E1E1E),
        colorText: Colors.white,
      );
      return;
    }
    if (_tabIndex == 0) {
      Get.to(
          () => DepositCheckoutScreen(
                currency: _depositCurrency,
                amount: amt.toStringAsFixed(_depositCurrency == 'USDT' ? 6 : 2),
              ),
          transition: Transition.rightToLeft);
      return;
    }
    Get.to(
      () => DistributeCheckoutScreen(amount: amt),
      transition: Transition.rightToLeft,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── App Bar ──────────────────────────────────────────────────
                Container(
                  color: Colors.black,
                  padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      Expanded(
                        child: Text(
                          _tabIndex == 0 ? 'Deposit' : 'Distribute & Earn',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // ── Segmented Tab Bar ────────────────────────────────────────
                Container(
                  color: const Color(0xFF333333),
                  child: Row(
                    children: [
                      _topTab('Distribute & Earn', 1),
                    ],
                  ),
                ),

                // ── Scrollable Body ──────────────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 96),
                    children: [
                      if (_tabIndex == 0) _depositBody(),
                      if (_tabIndex != 0) ...[
                        // ── Amount Input Card ──────────────────────────────────
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141414),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Enter amount:',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    'Min : ₦1,000',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 7),
                                    width: 1,
                                    height: 13,
                                    color: Colors.white38,
                                  ),
                                  const Text(
                                    'Max : ₦10M',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 1,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    '₦ ',
                                    style: TextStyle(
                                      color: _parsedAmount > 0
                                          ? Colors.white
                                          : const Color(0xFF9E9E9E),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _amountCtrl,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: const [
                                        _ThousandsSeparatorInputFormatter(),
                                      ],
                                      onChanged: (_) => setState(() {}),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: '0.00',
                                        hintStyle: TextStyle(
                                          color: Color(0xFF8C8C8C),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        isDense: true,
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ── Preset Chips Row ───────────────────────────────────
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _quickAmounts
                                .map(
                                  (amt) => GestureDetector(
                                    onTap: () => _addPresetAmount(amt),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF141414),
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Text(
                                        '+₦$amt',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Welcome Bonus Note ─────────────────────────────────
                        Center(
                          child: RichText(
                            text: const TextSpan(
                              text: 'First deposit? ',
                              style: TextStyle(
                                color: Color(0xFFBDBDBD),
                                fontSize: 13,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Get 5% Welcome Bonus',
                                  style: TextStyle(
                                    color: _yellow,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Bitel Invest & Earn Card ───────────────────────────
                        GestureDetector(
                          onTap: null,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF2B2B2B),
                                  Color(0xFF141414),
                                ],
                              ),
                              border: Border.all(
                                color: _bonusPlanSelected
                                    ? _yellow
                                    : Colors.white.withValues(alpha: 0.28),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'BITEL 2% DAILY DISTRIBUTE & EARN',
                                      style: TextStyle(
                                        color: Color(0xFF9E9E9E),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _bonusPlanSelected
                                            ? _yellow
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: _bonusPlanSelected
                                              ? _yellow
                                              : Colors.white38,
                                          width: 1.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Earn 2% daily profit on your deposit plus free\nInternet data bonuses. Liquidate capital anytime.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ── Proceed Button (Yellow Pill) ───────────────────────
                        GestureDetector(
                          onTap: () => _proceed(),
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _yellow,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Center(
                              child: Text(
                                'Proceed',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Deposit Plans Header ───────────────────────────────
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Data Earning Ranges',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Data value increases with the deposited amount',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFFBDBDBD),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 14),

                        ..._dataEarningRanges.map(
                          (p) => Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF141B26),
                                  Color(0xFF241B12),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p.$1,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        p.$2,
                                        textAlign: TextAlign.right,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _yellow,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  p.$3,
                                  style: const TextStyle(
                                    color: Color(0xFFDADADA),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: () => _proceed(p.$4),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _yellow,
                                      foregroundColor: Colors.black,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: const Text(
                                      'Continue',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _depositBody() {
    const yellow = Color(0xFFFCD402);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Choose how to deposit',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Row(children: [
        for (final currency in ['NGN', 'USDT'])
          Expanded(
              child: Padding(
            padding: EdgeInsets.only(right: currency == 'NGN' ? 8 : 0),
            child: InkWell(
              onTap: () => setState(() {
                _depositCurrency = currency;
                _amountCtrl.clear();
              }),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF343434), Color(0xFF171717)]),
                  border: Border.all(
                      color: _depositCurrency == currency
                          ? yellow
                          : Colors.white24),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                          currency == 'NGN'
                              ? Icons.account_balance_rounded
                              : Icons.currency_exchange,
                          color: yellow,
                          size: 24),
                      const SizedBox(height: 10),
                      Text(currency == 'NGN' ? 'Naira' : 'USDT',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      Text(
                          currency == 'NGN'
                              ? 'Paystack'
                              : 'Bybit Pay setup pending',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 12)),
                    ]),
              ),
            ),
          )),
      ]),
      const SizedBox(height: 24),
      Text('Amount to deposit (${_depositCurrency == 'NGN' ? '₦' : 'USDT'})',
          style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 10),
      TextField(
        controller: _amountCtrl,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: const [_ThousandsSeparatorInputFormatter()],
        style: const TextStyle(color: Colors.white, fontSize: 19),
        decoration: InputDecoration(
          hintText:
              _depositCurrency == 'NGN' ? 'Minimum ₦1,000' : 'Minimum 5 USDT',
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF202020),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 18),
      SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _depositCurrency == 'USDT' ? null : () => _proceed(),
            style: ElevatedButton.styleFrom(
                backgroundColor: yellow,
                foregroundColor: Colors.black,
                shape: const StadiumBorder()),
            child: Text(_depositCurrency == 'NGN'
                ? 'Continue with Paystack'
                : 'Bybit Pay unavailable'),
          )),
      const SizedBox(height: 12),
      const Text('Your balance updates after payment is verified.',
          style: TextStyle(color: Colors.white54, fontSize: 12)),
    ]);
  }

  Widget _topTab(String label, int index) {
    final selected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.only(top: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _yellow : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFFBDBDBD),
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  const _ThousandsSeparatorInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = normalized.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
