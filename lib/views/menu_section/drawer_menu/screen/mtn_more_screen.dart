import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../../base/api/services/user_profile_service.dart';
import '../../../../base/api/services/daily_data_notification_service.dart';
import '../../../../base/api/services/vtuagent_service.dart';
import '../../../../base/widgets/vtu_network_logo.dart';
import '../../../../base/utils/local_storage.dart';
import '../../../../routes/routes.dart';
import '../../../dashboard/screen/mtn_drawer_pages.dart';
import '../../../dashboard/widget/bitel_logout_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN More Tab Screen (100% Exact match to Screenshots 1, 3-11)
// ─────────────────────────────────────────────────────────────────────────────
class MtnMoreScreen extends StatefulWidget {
  const MtnMoreScreen({super.key});

  @override
  State<MtnMoreScreen> createState() => _MtnMoreScreenState();
}

class _MtnMoreScreenState extends State<MtnMoreScreen> {
  static const Color _yellow = Color(0xFFFCD402);

  int _selectedSubTab = 0; // 0 = My Account, 1 = Share, 2 = Borrow
  bool _dailyDataNotif = DailyDataNotificationService.enabled;
  String _fullName = '';
  String _email = '';
  String _phoneNumber = '';
  bool _isVerified = false;

  final List<String> _subTabs = ['My Account', 'Share', 'Borrow'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    var fullName = LocalStorage.fullName.trim();
    var email = LocalStorage.email.trim();
    var phoneNumber = LocalStorage.phoneNumber.trim();
    var isVerified = LocalStorage.isEmailVerified;

    if (user != null) {
      email =
          user.email?.trim().isNotEmpty == true ? user.email!.trim() : email;
      isVerified = user.emailVerified || isVerified;
      if (fullName.isEmpty) fullName = user.displayName?.trim() ?? '';
      try {
        final profile = await UserProfileService.getProfile(user);
        final remoteName = profile?['fullName']?.toString().trim() ?? '';
        final remotePhone = profile?['whatsappNumber']?.toString().trim() ?? '';
        if (remoteName.isNotEmpty) fullName = remoteName;
        if (remotePhone.isNotEmpty) phoneNumber = remotePhone;
        await LocalStorage.save(
          email: email,
          fullName: fullName,
          phoneNumber: phoneNumber,
          isEmailVerified: isVerified,
          profileUid: user.uid,
        );
      } catch (_) {
        // Keep the locally cached profile when Firestore is unavailable.
      }
    }

    if (fullName.isEmpty && email.isNotEmpty) {
      fullName = email.split('@').first;
    }
    if (!mounted) return;
    setState(() {
      _fullName = fullName;
      _email = email;
      _phoneNumber = phoneNumber;
      _isVerified = isVerified;
    });
  }

  String get _initials {
    final parts = _fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showNetworkPicker({
    required bool airtime,
    bool sharing = false,
    bool borrowing = false,
  }) {
    Get.bottomSheet(
      ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
            decoration: BoxDecoration(
              color: const Color(0xFF050505),
              border: Border.all(color: const Color(0xFF424242), width: .7),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(37)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0xA6000000),
                    blurRadius: 30,
                    offset: Offset(0, -9)),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 18),
                  Text(
                      airtime
                          ? 'Choose airtime network'
                          : 'Choose data network',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0E10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFF28282C), width: 0.8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: VtuAgentService.supportedNetworks
                          .map(
                            (network) => ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 7),
                              leading:
                                  VtuNetworkLogo(network: network, size: 48),
                              title: Text(network.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                              onTap: () {
                                Get.back();
                                if (borrowing) {
                                  // Use the same recipient, amount and payment
                                  // flow as regular airtime/data purchases. The
                                  // payment summary then handles topping up the
                                  // earning balance when the user needs funds.
                                  Get.toNamed(
                                    airtime
                                        ? Routes.airtimeScreen
                                        : Routes.dataScreen,
                                    arguments: {
                                      'network': network.id,
                                      'service': airtime ? 'borrow_airtime' : 'borrow_data',
                                      'borrow': true,
                                    },
                                  );
                                } else if (sharing) {
                                  Get.toNamed(
                                      airtime
                                          ? Routes.airtimeScreen
                                          : Routes.dataScreen,
                                      arguments: {
                                        'network': network.id,
                                        'service': airtime ? 'airtime' : 'data',
                                      });
                                } else {
                                  Get.toNamed(
                                      airtime
                                          ? Routes.airtimeScreen
                                          : Routes.dataScreen,
                                      arguments: {'network': network.id});
                                }
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 12),

                // ── Profile Avatar & Info ─────────────────────────────────
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF2D2D2D),
                  ),
                  child: Center(
                    child: Text(
                      _initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  style: const TextStyle(
                    color: Color(0xFF9A9A9A),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_phoneNumber.isNotEmpty) ...[
                      Text(
                        _phoneNumber,
                        style: const TextStyle(
                          color: Color(0xFF9A9A9A),
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (_isVerified) ...[
                      const Icon(Icons.verified_rounded,
                          color: Color(0xFF25B84B), size: 16),
                      const SizedBox(width: 4),
                      const Text('Verified',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),

                const SizedBox(height: 18),

                // ── Horizontal Swipeable Yellow Promo Banners ─────────────
                SizedBox(
                  height: 82,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      _promoBanner(
                        title: 'Super Affordable Airtime',
                        subtitle:
                            'Top up any network at a super affordable rate,\nwith great value on every purchase',
                        onTap: () => _showNetworkPicker(airtime: true),
                      ),
                      const SizedBox(width: 10),
                      _promoBanner(
                        title: 'Super Affordable Data',
                        subtitle:
                            'Get data bundles at a super affordable rate,\nwith great value on every purchase',
                        onTap: () => _showNetworkPicker(airtime: false),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // ── Sub-Tabs: My Account | Share ──────────────────────────
                // ── Non-scrollable Content Below Sticky Tabs ────────────────
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141414),
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 0.8,
                      ),
                    ),
                  ),
                  child: Row(
                    children: List.generate(_subTabs.length, (i) {
                      final isSelected = _selectedSubTab == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSubTab = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color:
                                      isSelected ? _yellow : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                            ),
                            child: Text(
                              _subTabs[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFFB0B0B0),
                                fontSize: 14.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        // ── Active Sub-Tab List ─────────────────────────────
                        if (_selectedSubTab == 0) _buildMyAccountTab(),
                        if (_selectedSubTab == 1) _buildShareTab(),
                        if (_selectedSubTab == 2) _buildBorrowTab(),

                        const SizedBox(height: 14),

                        // ── Common Bottom Card (App Tour ... Log Out) ───────
                        _buildCommonBottomCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Floating Zigi Mascot ──────────────────────────────────────────
        ],
      ),
    );
  }

  Widget _promoBanner({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width - 42,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _yellow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 11.5,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Text(
                'View »',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sub-Tab 0: My Account ─────────────────────────────────────────────────
  Widget _buildMyAccountTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _navRow(
            icon: Icons.bar_chart_rounded,
            title: 'Transaction History',
            subtitle: 'See all your recent deposits,\nwithdrawals and recharges',
            onTap: () => Get.toNamed(Routes.transactionHistoryScreen),
          ),
          _rowDivider(),
          _switchRow(
            icon: Icons.refresh_rounded,
            title: 'Notification sound',
            subtitle: 'Play sound for push notifications\nand daily data reminders',
            value: _dailyDataNotif,
            onChanged: (v) {
              setState(() => _dailyDataNotif = v);
              DailyDataNotificationService.setEnabled(v);
            },
          ),
        ],
      ),
    );
  }

  // ── Sub-Tab 1: Share ──────────────────────────────────────────────────────
  Widget _buildShareTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _navRow(
            icon: Icons.send_to_mobile_rounded,
            title: 'Share Airtime',
            subtitle: 'Send airtime to family and\nfriends instantly',
            onTap: () => _showNetworkPicker(airtime: true, sharing: true),
          ),
          _rowDivider(),
          _navRow(
            icon: Icons.wifi_tethering_rounded,
            title: 'Share Data',
            subtitle: 'Gift data to family and\nfriends instantly',
            onTap: () => _showNetworkPicker(airtime: false, sharing: true),
          ),
        ],
      ),
    );
  }

  Widget _buildBorrowTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _navRow(
            icon: Icons.phone_callback_rounded,
            title: 'Borrow Airtime',
            subtitle: 'Request airtime when your\nbalance is low',
            onTap: () => _showNetworkPicker(airtime: true, borrowing: true),
          ),
          _rowDivider(),
          _navRow(
            icon: Icons.data_saver_on_rounded,
            title: 'Borrow Data',
            subtitle: 'Request a data bundle when\nyou need one urgently',
            onTap: () => _showNetworkPicker(airtime: false, borrowing: true),
          ),
        ],
      ),
    );
  }

  // ── Common Bottom Card (App Tour ... Log Out) ────────────────────────────
  Widget _buildCommonBottomCard() {
    final items = [
      (
        'Privacy Policy',
        () => Get.to(() => const MtnPrivacyScreen(),
            transition: Transition.rightToLeft)
      ),
      (
        'Terms And Conditions',
        () => Get.to(() => const MtnTermsScreen(),
            transition: Transition.rightToLeft)
      ),
      ('Delete Account', () => _confirmDeleteAccount()),
      ('Log Out', () => showBitelLogoutSheet(context)),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          return Column(
            children: [
              InkWell(
                onTap: items[i].$2,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        items[i].$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (i < items.length - 1)
                Divider(
                  color: Colors.white.withValues(alpha: 0.1),
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _confirmDeleteAccount() => showBitelDeleteAccountSheet(context);

  Widget _navRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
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
                  const SizedBox(height: 3),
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
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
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
                const SizedBox(height: 3),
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFFD4AC0D),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF4A4A4A),
          ),
        ],
      ),
    );
  }

  Widget _rowDivider() {
    return Divider(
      color: Colors.white.withValues(alpha: 0.14),
      height: 1,
      thickness: 0.7,
    );
  }
}

class BorrowFundingScreen extends StatefulWidget {
  const BorrowFundingScreen({super.key, required this.purpose});
  final String purpose;

  @override
  State<BorrowFundingScreen> createState() => _BorrowFundingScreenState();
}

class _BorrowFundingScreenState extends State<BorrowFundingScreen> {
  final amount = TextEditingController();
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
            child: Column(children: [
          Row(children: [
            IconButton(
                onPressed: Get.back,
                icon:
                    const Icon(Icons.arrow_back_ios_new, color: Colors.white)),
            Expanded(
                child: Text(widget.purpose,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700))),
            const SizedBox(width: 48)
          ]),
          Expanded(
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 120),
                  children: [
                const Center(
                    child: Text('Amount to Fund',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700))),
                const SizedBox(height: 18),
                Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF141B26), Color(0xFF2A211D)]),
                        borderRadius: BorderRadius.circular(16)),
                    child: TextField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700),
                        decoration: const InputDecoration(
                            prefixText: '₦ ',
                            prefixStyle:
                                TextStyle(color: Colors.white70, fontSize: 22),
                            hintText: '0.00',
                            hintStyle: TextStyle(color: Colors.white38),
                            border: InputBorder.none))),
                const SizedBox(height: 28),
                const Text('Payment',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: const Color(0xFF141B26),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: const Color(0xFFFCD402))),
                    child: const Row(children: [
                      Icon(Icons.credit_card, color: Colors.white, size: 25),
                      SizedBox(width: 16),
                      Expanded(
                          child: Text('Pay with Paystack',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700))),
                      Icon(Icons.check_circle, color: Color(0xFFFCD402))
                    ])),
              ])),
          Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                      onPressed: () {
                        if (amount.text.trim().isEmpty) {
                          Get.snackbar(
                              'Amount required', 'Enter an amount to continue',
                              colorText: Colors.white);
                          return;
                        }
                        Get.toNamed(Routes.addMoneyScreen, arguments: {
                          'amount': amount.text.trim(),
                          'purpose': widget.purpose,
                          'fundsEarningBalance': true
                        });
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFCD402),
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder()),
                      child: Text(
                          'Pay ( ₦${amount.text.isEmpty ? '0.00' : amount.text} )',
                          style:
                              const TextStyle(fontWeight: FontWeight.w800))))),
        ])),
      );
}
