import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/themes/token.dart';
import 'package:ibanking/routes/routes.dart';

class BitelBillsScreen extends StatelessWidget {
  const BitelBillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CustomColor.bitelYellow,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          "Pay Bills & Utilities",
          style: TextStyle(
            color: CustomColor.bitelNavy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        children: [
          // Banner Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: CustomColor.bitelYellowLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: CustomColor.bitelYellow,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: CustomColor.bitelYellow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.bolt_rounded,
                      color: CustomColor.bitelNavy,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Instant Recharge & Bills",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: CustomColor.bitelNavy,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        "Enjoy automated dispatch with instant cashback on every bill payment.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Telecom Section
          const Text(
            "Airtime & Internet",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: CustomColor.bitelNavy,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildBillTile(
                  icon: Icons.phone_in_talk_rounded,
                  title: "Airtime",
                  subtitle: "Instant Top-up",
                  badge: "2% Bonus",
                  onTap: () => Get.toNamed(Routes.airtimeScreen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBillTile(
                  icon: Icons.wifi_rounded,
                  title: "Data Bundles",
                  subtitle: "SME & Direct",
                  badge: "Best Rate",
                  onTap: () => Get.toNamed(Routes.dataScreen),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Utilities Section
          const Text(
            "Utilities & Subscriptions",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: CustomColor.bitelNavy,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildBillTile(
                  icon: Icons.lightbulb_outline_rounded,
                  title: "Electricity",
                  subtitle: "Prepaid / Postpaid",
                  onTap: () => Get.toNamed(Routes.subscriptionScreen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBillTile(
                  icon: Icons.tv_rounded,
                  title: "Cable TV",
                  subtitle: "DStv, GOtv, StarTimes",
                  onTap: () => Get.toNamed(Routes.subscriptionScreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildBillTile(
                  icon: Icons.sports_soccer_rounded,
                  title: "Betting Funding",
                  subtitle: "Top-up Wallet",
                  onTap: () => Get.toNamed(Routes.subscriptionScreen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBillTile(
                  icon: Icons.school_outlined,
                  title: "Exam PINs",
                  subtitle: "WAEC, JAMB, NECO",
                  onTap: () => Get.toNamed(Routes.subscriptionScreen),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillTile({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: CustomColor.bitelYellow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: CustomColor.bitelNavy,
                      size: 22,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: CustomColor.bitelBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: CustomColor.bitelBlueDark,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: CustomColor.bitelNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
