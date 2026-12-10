part of 'subscription_screen.dart';

class SubscriptionMobileScreen extends StatefulWidget {
  const SubscriptionMobileScreen({super.key});

  @override
  State<SubscriptionMobileScreen> createState() =>
      _SubscriptionMobileScreenState();
}

class _SubscriptionMobileScreenState extends State<SubscriptionMobileScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  int _tabIndex = 0; // 0 = Data/Airtime Subscriptions, 1 = Other Subscriptions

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
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'My Distributions',
                          textAlign: TextAlign.center,
                          style: TextStyle(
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

                // ── User Profile Row ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF232323),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Brown Stanley',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              '2348166832641',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Segmented Tab Bar ────────────────────────────────────────
                Container(
                  color: const Color(0xFF181818),
                  child: Row(
                    children: [
                      _subTab('Active Plans', 0),
                      _subTab('Completed', 1),
                    ],
                  ),
                ),

                // ── Empty State Center ───────────────────────────────────────
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 150,
                          height: 120,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _tabIndex == 0
                              ? 'No active distributions yet'
                              : 'No completed distributions yet',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Get.toNamed(Routes.addMoneyScreen),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _yellow,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Start Distributing',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Bottom Quick Actions ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                  child: Column(
                    children: [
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
                              'Quick Actions',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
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
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _quickActionTile(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: _yellow,
                            label: 'Deposit',
                            onTap: () => Get.toNamed(Routes.addMoneyScreen),
                          ),
                          _quickActionTile(
                            icon: Icons.wifi_rounded,
                            iconColor: Colors.white,
                            label: 'Buy Data',
                            onTap: () => Get.toNamed(Routes.dataScreen),
                          ),
                          _quickActionTile(
                            icon: Icons.local_offer_outlined,
                            iconColor: Colors.white,
                            label: 'Offers',
                            onTap: () => Get.to(() => const MtnOfferScreen(),
                                transition: Transition.rightToLeft),
                          ),
                        ],
                      ),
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

  Widget _subTab(String label, int index) {
    final selected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _yellow : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFFBDBDBD),
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniProfileCard({
    required double width,
    required double height,
    required double opacity,
  }) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF475060).withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            color: const Color(0xFF8D98AA).withValues(alpha: opacity),
            size: width * 0.42,
          ),
          const SizedBox(height: 4),
          Container(
            height: 3,
            width: width * 0.55,
            color: const Color(0xFF8D98AA).withValues(alpha: opacity),
          ),
          const SizedBox(height: 3),
          Container(
            height: 3,
            width: width * 0.38,
            color: const Color(0xFF8D98AA).withValues(alpha: opacity),
          ),
        ],
      ),
    );
  }

  Widget _quickActionTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFF141414),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
