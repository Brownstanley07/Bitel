import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/routes.dart';
import '../screen/bitel_account_summary_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Balances Card (100% Exact match to Screenshots 12 & 13)
// ─────────────────────────────────────────────────────────────────────────────
class MtnBalancesCard extends StatefulWidget {
  const MtnBalancesCard({super.key});

  @override
  State<MtnBalancesCard> createState() => _MtnBalancesCardState();
}

class _MtnBalancesCardState extends State<MtnBalancesCard> {
  final PageController _pageCtrl = PageController();
  int _activePage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Balances Section Title & Refresh ──────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Balances',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // Refresh pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF141414),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: const [
                    Text(
                      'Refresh ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFFFCD402),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Balances Carousel (2 Pages) ───────────────────────────────────
        SizedBox(
          height: 214,
          child: PageView(
            controller: _pageCtrl,
            onPageChanged: (i) => setState(() => _activePage = i),
            children: [
              _buildPage1GoldCard(),
              _buildPage2ActionCards(),
            ],
          ),
        ),

        // ── Dot Indicators ────────────────────────────────────────────────
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _balanceDot(_activePage == 0),
            const SizedBox(width: 6),
            _balanceDot(_activePage == 1),
          ],
        ),

        // ── Timestamp ─────────────────────────────────────────────────────
        const SizedBox(height: 8),
        const Text(
          'Last Updated Balances',
          style: TextStyle(
            color: Color(0xFFFCD402),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Nov 24 2026; 4:48:13 PM',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ── Page 1: Gold Textured Balance Card ────────────────────────────────────
  Widget _buildPage1GoldCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Upper Gold Card
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE2B77B),
                  Color(0xFFCD9F63),
                  Color(0xFFB58448),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              children: [
                // Balances columns
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Column 1: Airtime Balance
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.account_balance_wallet_outlined,
                                  color: Colors.black87, size: 15),
                              SizedBox(width: 5),
                              Text(
                                'Available Balance',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '₦-4,580.81',
                            style: TextStyle(
                              color: Color(0xFFD60000),
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Deposit button
                          GestureDetector(
                            onTap: () => Get.toNamed(Routes.addMoneyScreen),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.arrow_downward_rounded,
                                      color: Color(0xFFFCD402), size: 13),
                                  SizedBox(width: 5),
                                  Text(
                                    'Deposit',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: 1,
                      height: 80,
                      color: Colors.black.withValues(alpha: 0.15),
                    ),
                    const SizedBox(width: 14),

                    // Column 2: Data Balance
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.trending_up_rounded,
                                  color: Colors.black87, size: 15),
                              SizedBox(width: 5),
                              Text(
                                'Earning Balance',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '₦0.00',
                            style: TextStyle(
                              color: Color(0xFFD60000),
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Withdraw button
                          GestureDetector(
                            onTap: () => Get.toNamed(Routes.moneyOutScreen),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.arrow_upward_rounded,
                                      color: Color(0xFFFCD402), size: 13),
                                  SizedBox(width: 5),
                                  Text(
                                    'Withdraw',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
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
              ],
            ),
          ),

          // View details bottom strip
          GestureDetector(
            onTap: () => Get.to(
                () => const BitelAccountSummaryScreen(initialTab: 0),
                transition: Transition.rightToLeft),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFD3A975),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: const Center(
                child: Text(
                  'View details',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          // Two-color Green & Yellow status banner
          GestureDetector(
            onTap: () => Get.toNamed(Routes.dataScreen),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFF157347),
                    Color(0xFFFCD402),
                  ],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'No active data. Buy a bundle to enable rollover',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page 2: 3 Action Cards (Add Number / Manage / Add FiberX) ────────────
  Widget _buildPage2ActionCards() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F242A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _actionSubCard(
              iconWidget: const Icon(Icons.add_circle,
                  color: Color(0xFFFCD402), size: 36),
              label: 'Add Number',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _actionSubCard(
              iconWidget: const Icon(Icons.layers_rounded,
                  color: Color(0xFFFCD402), size: 36),
              label: 'Manage Numbers',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _actionSubCard(
              iconWidget: const Icon(Icons.add_circle,
                  color: Color(0xFFFCD402), size: 36),
              label: 'Add FiberX\nAccount',
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionSubCard({
    required Widget iconWidget,
    required String label,
  }) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        color: const Color(0xFF2C323B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          iconWidget,
          const SizedBox(height: 14),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceDot(bool isSelected) {
    return Container(
      width: isSelected ? 8 : 7,
      height: isSelected ? 8 : 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? const Color(0xFFFCD402) : const Color(0xFF4A4A4A),
      ),
    );
  }
}
