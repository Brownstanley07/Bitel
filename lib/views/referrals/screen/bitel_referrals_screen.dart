import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ibanking/base/themes/token.dart';
import 'package:ibanking/base/widgets/custom_snackbar.dart';

class BitelReferralsScreen extends StatelessWidget {
  const BitelReferralsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const referralCode = "BITEL889";
    const referralLink = "https://bitel.app/join/BITEL889";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CustomColor.bitelYellow,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          "Refer & Earn",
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
          // Hero Reward Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [CustomColor.bitelYellow, Color(0xFFFFB800)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CustomColor.bitelYellow.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: CustomColor.bitelNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "AFFILIATE PROGRAM",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.celebration_rounded,
                      color: CustomColor.bitelNavy,
                      size: 26,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "Earn ₦1,000 + 5% ROI Commission",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: CustomColor.bitelNavy,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Invite friends to Bitel and earn instant cash rewards plus commissions on their daily distribution bonuses forever.",
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF1E293B),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Referral Stats Summary
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  label: "Total Invited",
                  value: "0",
                  icon: Icons.people_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  label: "Total Earned",
                  value: "₦0.00",
                  icon: Icons.account_balance_wallet_outlined,
                  highlight: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Share Code Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Your Unique Referral Code",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: CustomColor.bitelYellowLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: CustomColor.bitelYellow,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        referralCode,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: CustomColor.bitelNavy,
                          letterSpacing: 1.2,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(const ClipboardData(text: referralCode));
                          CustomSnackBar.success(
                            title: "Copied!",
                            message: "Referral code copied to clipboard",
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: CustomColor.bitelNavy,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "Copy Code",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: referralLink));
                    CustomSnackBar.success(
                      title: "Link Copied!",
                      message: "Referral link copied to clipboard",
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 18, color: Colors.white),
                  label: const Text(
                    "Share Referral Link",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CustomColor.bitelNavy,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // How It Works
          const Text(
            "How It Works",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: CustomColor.bitelNavy,
            ),
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            number: "1",
            title: "Share your invite link or code",
            subtitle: "Send your code or link to friends, family, or social media.",
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            number: "2",
            title: "Friends register & deposit",
            subtitle: "When they sign up and fund their wallet with at least ₦1,000.",
          ),
          const SizedBox(height: 12),
          _buildStepRow(
            number: "3",
            title: "Instant cashback & continuous commission",
            subtitle: "Get credited directly to your Bitel wallet instantly.",
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? CustomColor.bitelYellowLight : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? CustomColor.bitelYellow : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: highlight ? CustomColor.bitelNavy : const Color(0xFF64748B),
            size: 22,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: CustomColor.bitelNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: CustomColor.bitelYellow,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: CustomColor.bitelNavy,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: CustomColor.bitelNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
