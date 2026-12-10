import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/routes.dart';
import '../screen/mtn_drawer_pages.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Promo Carousel Banner (Lucky Number + Hot Deals) & Popup Modal
// ─────────────────────────────────────────────────────────────────────────────
class MtnPromoBanner extends StatefulWidget {
  final VoidCallback onTap;
  const MtnPromoBanner({super.key, required this.onTap});

  @override
  State<MtnPromoBanner> createState() => _MtnPromoBannerState();
}

class _MtnPromoBannerState extends State<MtnPromoBanner> {
  final PageController _pageCtrl = PageController(viewportFraction: 0.92);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 96,
          child: PageView(
            controller: _pageCtrl,
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              _buildRewardsCard(),
              _buildLuckyNumberCard(),
              _buildHotDealCard(
                text:
                    'Enjoy 750MB at N500. You get 500MB +\nEXTRA 250MB Bonus. Data is valid for\n7days.',
                onClaim: () => Get.toNamed(Routes.dataScreen),
              ),
              _buildHotDealCard(
                text: 'Get 25GB for N9,000. Valid for 30 days',
                onClaim: () => Get.toNamed(Routes.dataScreen),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final isSelected = _currentPage == i;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? const Color(0xFFFCD402)
                      : const Color(0xFF3A3A3A),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRewardsCard() {
    return GestureDetector(
      onTap: () => Get.to(() => const MtnOfferScreen()),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF1D58A7), Color(0xFF3433A5)],
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.monetization_on_outlined,
                color: Color(0xFFFCD402), size: 20),
            SizedBox(width: 17),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Explore Bitel rewards',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                  SizedBox(height: 4),
                  Text('See available offers',
                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildLuckyNumberCard() {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFCD402),
              Color(0xFFFFC400),
            ],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9A700),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text(
                      'LUCKY NUMBER',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'N200,000,000 up for grabs in\nLucky Number Jackpot . Season 2.',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Click Here - Cost N150/day.',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 96,
              height: 76,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Positioned(
                    right: 40,
                    bottom: 0,
                    child: _promoPersonChip('assets/bitel/onboard_bonuses.jpg'),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _promoPersonChip('assets/bitel/onboard_airtime.jpg'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _promoPersonChip(String assetPath) {
    return Container(
      width: 50,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        border: Border.all(
          color: const Color(0xFFFCD402),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 6,
            offset: const Offset(-1, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(23.5)),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
    );
  }

  Widget _buildHotDealCard({
    required String text,
    required VoidCallback onClaim,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF3B8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Red Flame HOT DEAL badge
          SizedBox(
            width: 34,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: const [
                    Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFE51A1A),
                      size: 34,
                    ),
                    Positioned(
                      bottom: 4,
                      child: Text(
                        'HOT\nDEAL',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 6.5,
                          fontWeight: FontWeight.w900,
                          height: 0.95,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12.2,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onClaim,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFCD402),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Claim',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Welcome Bonus Popup Dialog (5% Deposit Bonus)
// ─────────────────────────────────────────────────────────────────────────────
class LuckyNumberPopupDialog extends StatelessWidget {
  const LuckyNumberPopupDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (_) => const LuckyNumberPopupDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
      child: Container(
        height: 360,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFEE140),
              Color(0xFFFCD402),
              Color(0xFFE8BC00),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Left Column: Concise Copy, Date & CTA ──────────────────
                  Expanded(
                    flex: 11,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 12, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'WELCOME BONUS',
                              style: TextStyle(
                                color: Color(0xFFFCD402),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Get 5%\nWelcome\nBonus',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 27,
                              fontWeight: FontWeight.w900,
                              height: 1.06,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'On your first deposit',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    color: Colors.black, size: 11.5),
                                SizedBox(width: 5),
                                Text(
                                  'Nov 25 – Dec 31',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              Get.toNamed(Routes.addMoneyScreen);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF141414),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Deposit Now',
                                    style: TextStyle(
                                      color: Color(0xFFFCD402),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Color(0xFFFCD402),
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Right Column: Large Full-Height Human Portrait ─────────
                  Expanded(
                    flex: 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/bitel/onboard_invest.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                        // Subtle left edge blend into the yellow card
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                const Color(0xFFFCD402).withValues(alpha: 0.35),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.25],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Top Right Close Button
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
