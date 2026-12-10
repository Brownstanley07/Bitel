import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import '../../../base/utils/env_config.dart';
import '../../../base/utils/local_storage.dart' as app_storage;

// ─────────────────────────────────────────────────────────────────────────────
// MTN Help Tab Screen (100% Exact match to Screenshots 2 & 12)
// ─────────────────────────────────────────────────────────────────────────────
class MtnHelpScreen extends StatelessWidget {
  const MtnHelpScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Column(
            children: [
              // ── Yellow Top Banner ───────────────────────────────────────
              Container(
                width: double.infinity,
                color: _yellow,
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.of(context).padding.top + 16,
                  20,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 36),
                    const SizedBox(height: 14),
                    Builder(
                      builder: (context) {
                        final savedName =
                            app_storage.LocalStorage.fullName.trim();
                        final authName = FirebaseAuth
                                .instance.currentUser?.displayName
                                ?.trim() ??
                            '';
                        final displayName = savedName.isNotEmpty
                            ? savedName
                            : (authName.isNotEmpty ? authName : 'there');
                        return Text(
                          'Hey $displayName,',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'How may we help You?',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // ── 3 Help Menu Items ───────────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
                  children: [
                    _helpRow(
                      icon: Icons.call_outlined,
                      title: 'Contact us',
                      subtitle: 'Get in touch with us',
                      onTap: () => Get.to(
                        () => const MtnContactUsScreen(),
                        transition: Transition.rightToLeft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Floating Zigi Chat Mascot ───────────────────────────────────
        ],
      ),
    );
  }

  Widget _helpRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF141414),
              ),
              child: Icon(icon, color: _yellow, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF8C8C8C),
                      fontSize: 13.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white70,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact Us Sub-Screen (100% Exact match to Screenshot 13)
// ─────────────────────────────────────────────────────────────────────────────
class MtnContactUsScreen extends StatelessWidget {
  const MtnContactUsScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  Future<void> _launchEnvUrl(String envKey, {String prefix = ''}) async {
    final value = await EnvConfig.get(envKey);
    if (value.isEmpty) {
      Get.snackbar(
          'Contact unavailable', 'This contact link has not been configured.',
          backgroundColor: const Color(0xFF242424), colorText: Colors.white);
      return;
    }
    final target = prefix.isNotEmpty && !value.startsWith(prefix)
        ? '$prefix$value'
        : value;
    await InAppBrowser.openWithSystemBrowser(url: WebUri(target));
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
              // ── Yellow Header ───────────────────────────────────────────
              Container(
                width: double.infinity,
                color: _yellow,
                padding: EdgeInsets.fromLTRB(
                  24,
                  18,
                  24,
                  26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.black, size: 20),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Contact Us',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Get in touch with us',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Image.asset('assets/logo/bitel_icon.png',
                            width: 52, height: 52, fit: BoxFit.contain),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Body ────────────────────────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
                  children: [
                    _sectionDivider('Chat with Team'),
                    const SizedBox(height: 20),

                    // Chat with Zigi Card (linked to .env)
                    _tripleRowCard(
                      items: [
                        _ContactIconItem(
                          'telegram',
                          'Telegram',
                          onTap: () => _launchEnvUrl('TELEGRAM_URL'),
                        ),
                        _ContactIconItem(
                          'whatsapp',
                          'WhatsApp',
                          onTap: () => _launchEnvUrl('WHATSAPP_URL'),
                        ),
                        _ContactIconItem(
                          'messenger',
                          'FB Messenger',
                          onTap: () => _launchEnvUrl('FB_MESSENGER_URL'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),
                    _sectionDivider('Corporate Address'),
                    const SizedBox(height: 22),

                    FutureBuilder<String>(
                      future: EnvConfig.get('CORPORATE_ADDRESS'),
                      builder: (_, snapshot) => Text(
                        snapshot.data ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 17, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => _launchEnvUrl('DIRECTIONS_URL'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Get Direction ',
                            style: TextStyle(
                              color: _yellow,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(Icons.location_on_outlined,
                              color: _yellow, size: 17),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    _sectionDivider('Contact us on'),
                    const SizedBox(height: 20),

                    // Social accounts use configured links; missing links show a clear message.
                    _tripleRowCard(
                      items: [
                        _ContactIconItem(
                          'facebook',
                          'Facebook',
                          onTap: () => _launchEnvUrl('FACEBOOK_URL'),
                        ),
                        _ContactIconItem(
                          'x',
                          'Twitter(X)',
                          onTap: () => _launchEnvUrl('TWITTER_URL'),
                        ),
                        _ContactIconItem(
                          'instagram',
                          'Instagram',
                          onTap: () => _launchEnvUrl('INSTAGRAM_URL'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),
                    _sectionDivider('Contact us on'),
                    const SizedBox(height: 20),

                    // Write to us / Call us (linked to .env)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D1D1D),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _launchEnvUrl(
                                'SUPPORT_EMAIL',
                                prefix: 'mailto:',
                              ),
                              child: Column(
                                children: const [
                                  Icon(Icons.mail_outline_rounded,
                                      color: _yellow, size: 22),
                                  SizedBox(height: 8),
                                  Text(
                                    'Write to us',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => _launchEnvUrl(
                                'SUPPORT_PHONE',
                                prefix: 'tel:',
                              ),
                              child: Column(
                                children: const [
                                  Icon(Icons.call_outlined,
                                      color: _yellow, size: 22),
                                  SizedBox(height: 8),
                                  Text(
                                    'Call us',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _sectionDivider(String title) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 0.8,
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 0.8,
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
      ],
    );
  }

  Widget _tripleRowCard({required List<_ContactIconItem> items}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1D1D),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: items[i].onTap,
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/contact_${items[i].icon}.svg',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          items[i].label,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < items.length - 1)
                  Container(
                    width: 1,
                    height: 36,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ContactIconItem {
  final String icon;
  final String label;
  final VoidCallback? onTap;
  const _ContactIconItem(this.icon, this.label, {this.onTap});
}

class _ContactMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFF3F4F2));
    final minor = Paint()
      ..color = Colors.white
      ..strokeWidth = 8;
    final major = Paint()
      ..color = const Color(0xFFDCE1DF)
      ..strokeWidth = 2;
    for (final fraction in [.12, .30, .52, .74, .91]) {
      final x = size.width * fraction;
      canvas.drawLine(Offset(x, 0), Offset(x - 24, size.height), minor);
      canvas.drawLine(Offset(x, 0), Offset(x - 24, size.height), major);
    }
    for (final fraction in [.19, .51, .82]) {
      final y = size.height * fraction;
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 10), minor);
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 10), major);
    }
    final pin = Paint()..color = const Color(0xFF188955);
    for (final point in [
      Offset(size.width * .11, size.height * .48),
      Offset(size.width * .28, size.height * .25),
      Offset(size.width * .70, size.height * .67),
      Offset(size.width * .83, size.height * .28),
    ]) {
      canvas.drawCircle(point, 9, pin);
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Frequently Asked Questions Sub-Screen (100% Exact match to Screenshot 14)
// ─────────────────────────────────────────────────────────────────────────────
class MtnFaqScreen extends StatefulWidget {
  const MtnFaqScreen({super.key});

  @override
  State<MtnFaqScreen> createState() => _MtnFaqScreenState();
}

class _MtnFaqScreenState extends State<MtnFaqScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  int _selectedCategory = 0;
  int? _expandedIndex;
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _categories = const [
    'Deposit',
    'Withdrawal',
    'Liquidate Capital',
    'Airtime',
    'Data',
  ];

  final Map<String, List<(String, String)>> _faqMap = const {
    'Deposit': [
      (
        'How do I deposit funds into my Bitel account?',
        'Tap Deposit on your dashboard, enter the amount you wish to fund, choose your preferred payment method (bank transfer, card, or wallet), and follow the on-screen confirmation steps. Your balance updates immediately once payment is confirmed.',
      ),
      (
        'What is the minimum and maximum deposit amount?',
        'The minimum deposit is ₦1,000, while maximum single-transaction limits depend on your account verification tier. You can make multiple deposits anytime.',
      ),
      (
        'How does the 2% daily profit on deposits work?',
        'Every active deposit earns 2% daily profit through Bitel’s internet data business. Profits accrue every 24 hours from the time your deposit is confirmed and can be viewed in your dashboard.',
      ),
      (
        'Do I get free data bonuses when I deposit?',
        'Yes! Every qualifying deposit unlocks free internet data bonuses automatically. You can redeem and use your bonus data directly on your line or share it with loved ones.',
      ),
      (
        'My deposit was debited from my bank but has not reflected. What should I do?',
        'Most bank transfers reflect within 1–3 minutes. If it has been longer than 15 minutes, tap Refresh on your dashboard or contact our support team via Contact Us with your transaction reference.',
      ),
    ],
    'Withdrawal': [
      (
        'How do I withdraw my earnings or wallet balance?',
        'Go to Withdraw from your dashboard, select or add your bank account, enter the amount to withdraw, and confirm with your PIN or transaction authentication.',
      ),
      (
        'How long do withdrawals take to arrive in my bank account?',
        'Withdrawals are processed promptly and typically arrive in your Nigerian bank account within 5 to 30 minutes, depending on bank network availability.',
      ),
      (
        'Are there any withdrawal fees?',
        'Standard bank transfer processing charges may apply and are always displayed clearly on the confirmation screen before you submit your withdrawal.',
      ),
      (
        'Can I withdraw my daily 2% profit without touching my capital?',
        'Yes. Your accrued daily profits are credited to your withdrawable balance and can be withdrawn anytime while your active capital continues earning.',
      ),
      (
        'Why was my withdrawal declined or reversed?',
        'Withdrawals can be reversed if your bank account details are incorrect, if your bank is experiencing downtime, or if transaction verification failed. Reversed funds are returned to your Bitel wallet automatically.',
      ),
    ],
    'Liquidate Capital': [
      (
        'What does it mean to liquidate my capital?',
        'Liquidating capital allows you to close an active distribution deposit and move your principal capital back into your withdrawable wallet balance.',
      ),
      (
        'When can I liquidate my capital?',
        'You can request capital liquidation once your deposit meets the minimum holding period stated on your plan, or via early liquidation if enabled on your account.',
      ),
      (
        'Are there any penalties for early capital liquidation?',
        'If you liquidate before the full cycle completes, a small early-exit fee may be deducted from accrued returns. The exact payout amount is shown to you before you confirm.',
      ),
      (
        'How long does it take for liquidated capital to reflect?',
        'Once your liquidation request is confirmed, the principal amount is credited to your main wallet balance and can be withdrawn directly to your bank account.',
      ),
      (
        'Will I keep earning 2% daily profit after liquidating?',
        'No. Once a deposit is liquidated, daily 2% profit accrual stops for that liquidated capital. You can make a new deposit anytime to resume earning.',
      ),
    ],
    'Airtime': [
      (
        'How do I buy airtime on Bitel?',
        'Tap Buy Airtime from the dashboard or the center quick menu, enter the recipient phone number, choose an amount (or type a custom amount), and tap Proceed.',
      ),
      (
        'Are Bitel airtime rates really cheaper?',
        'Yes! Bitel offers instant airtime top-ups across all major networks (MTN, Airtel, Glo, 9mobile) at discounted, cheaper rates compared to standard recharge channels.',
      ),
      (
        'Can I buy airtime for someone else?',
        'Yes. Simply enter the recipient’s mobile number or select a saved contact/beneficiary when purchasing airtime.',
      ),
      (
        'What happens if an airtime purchase fails after debit?',
        'If the network fails to deliver the airtime, the transaction is automatically reversed and the amount is refunded back to your wallet balance.',
      ),
    ],
    'Data': [
      (
        'Which networks are supported for data purchases?',
        'You can buy affordable internet data bundles across all major Nigerian networks including MTN, Airtel, Glo, and 9mobile at cheaper rates.',
      ),
      (
        'How do I redeem or share my free data bonus?',
        'Open your Data Balance or Rewards section to redeem your earned data bonus to your own number, or use the Share option to gift data to friends and family.',
      ),
      (
        'How fast is data delivery after payment?',
        'Data bundles are delivered instantly within seconds of confirming your purchase.',
      ),
      (
        'Can I have multiple active data bundles at the same time?',
        'Yes, you can purchase multiple bundles. Shorter-validity bundles (daily/weekly) are typically consumed before longer monthly bundles.',
      ),
      (
        'How do I check my remaining data balance?',
        'Your current data balance and bonus data are displayed live on the Home dashboard card and under View Details → Data.',
      ),
    ],
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<(String, String)> get _filteredFaqs {
    final category = _categories[_selectedCategory];
    final items = _faqMap[category] ?? const [];
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items
        .where((item) =>
            item.$1.toLowerCase().contains(query) ||
            item.$2.toLowerCase().contains(query))
        .toList();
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
                // ── Top Bar ───────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Frequently Asked Questions',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 36),
                    ],
                  ),
                ),

                // ── Search Box ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0A0A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) =>
                                setState(() => _expandedIndex = null),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                  color: Colors.white60, fontSize: 14.5),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 14),
                            ),
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2B2B2B),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(9),
                              bottomRight: Radius.circular(9),
                            ),
                          ),
                          child: const Icon(Icons.search_rounded,
                              color: Colors.white70, size: 22),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Horizontal Category Tabs ──────────────────────────────
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (ctx, i) {
                      final bool active = i == _selectedCategory;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedCategory = i;
                          _expandedIndex = null;
                        }),
                        child: Container(
                          margin: const EdgeInsets.only(right: 28),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: active ? _yellow : Colors.transparent,
                                width: 2.2,
                              ),
                            ),
                          ),
                          child: Text(
                            _categories[i],
                            style: TextStyle(
                              color: active ? Colors.white : Colors.white70,
                              fontSize: 14,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── FAQ Accordion Card ────────────────────────────────────
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(14, 10, 14, 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0A0A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: _filteredFaqs.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching questions found.',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 13.5,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            itemCount: _filteredFaqs.length,
                            separatorBuilder: (_, __) => Divider(
                              color: Colors.white.withValues(alpha: 0.12),
                              height: 1,
                            ),
                            itemBuilder: (ctx, i) {
                              final item = _filteredFaqs[i];
                              final isExpanded = _expandedIndex == i;
                              return InkWell(
                                onTap: () => setState(() {
                                  _expandedIndex = isExpanded ? null : i;
                                }),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.$1,
                                              style: const TextStyle(
                                                color: Color(0xFFB5B5B5),
                                                fontSize: 13.5,
                                                height: 1.35,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Icon(
                                            isExpanded
                                                ? Icons
                                                    .keyboard_arrow_up_rounded
                                                : Icons
                                                    .keyboard_arrow_down_rounded,
                                            color: _yellow,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                      if (isExpanded) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          item.$2,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12.5,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared Zigi Mascots & Map Painter ─────────────────────────────────────────
