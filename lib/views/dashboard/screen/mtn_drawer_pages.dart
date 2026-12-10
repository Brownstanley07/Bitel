import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../base/utils/local_storage.dart';
import '../../../../routes/routes.dart';
import '../../auth/login/controller/login_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared Floating Zigi Chat Mascot
// ─────────────────────────────────────────────────────────────────────────────
class MtnFloatingZigiBadge extends StatelessWidget {
  static const double homeBottom = 112;
  static const double homeRight = 18;

  const MtnFloatingZigiBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.tawkChatScreen),
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 36,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFFCD402),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. Roaming Offer Screen (100% Exact match to Screenshots 3, 4, 5)
// ─────────────────────────────────────────────────────────────────────────────
class MtnRoamingScreen extends StatefulWidget {
  const MtnRoamingScreen({super.key});

  @override
  State<MtnRoamingScreen> createState() => _MtnRoamingScreenState();
}

class _MtnRoamingScreenState extends State<MtnRoamingScreen> {
  static const Color _yellow = Color(0xFFFCD402);

  bool _buyForSelf = true;
  int _othersTab = 0; // 0 = New Number, 1 = Added Numbers, 2 = Beneficiaries
  final TextEditingController _destCtrl = TextEditingController();
  final TextEditingController _mobileCtrl = TextEditingController();

  final List<String> _countries = const [
    'Benin',
    'CANADA',
    'China',
    'GHANA',
    'Qatar',
    'Saudi Arabia',
    'South Africa',
    'UAE',
    'United Kingdom',
  ];

  @override
  void dispose() {
    _destCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Roaming Offer',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // Hero: Roam For Less! + Airplane Tail
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Roam',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            Text(
                              'For Less!',
                              style: TextStyle(
                                color: _yellow,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Stay connected with family and friends while\ntravelling.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 96,
                        height: 70,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.14),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.airplanemode_active_rounded,
                          color: _yellow,
                          size: 52,
                        ),
                      ),
                    ],
                  ),
                ),

                // Pill Toggles: Buy for Self | Buy for Others
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: _pillToggle(
                          label: 'Buy for Self',
                          active: _buyForSelf,
                          onTap: () => setState(() => _buyForSelf = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _pillToggle(
                          label: 'Buy for Others',
                          active: !_buyForSelf,
                          onTap: () => setState(() => _buyForSelf = false),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Body
                Expanded(
                  child: _buyForSelf ? _buildSelfBody() : _buildOthersBody(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillToggle({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: active ? _yellow : Colors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: active ? _yellow : Colors.white.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.black : Colors.white,
              fontSize: 14.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelfBody() {
    final query = _destCtrl.text.trim().toLowerCase();
    final filtered = _countries
        .where((c) => query.isEmpty || c.toLowerCase().contains(query))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
      children: [
        // Travel destination search
        Row(
          children: [
            Expanded(
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _destCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Enter your travel destination',
                    hintStyle:
                        TextStyle(color: Color(0xFF8C8C8C), fontSize: 13.5),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF1F1F1F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.search_rounded,
                  color: Colors.white70, size: 22),
            ),
          ],
        ),

        const SizedBox(height: 18),
        const Text(
          'Search Countries',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),

        // Country List Card
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141414),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: List.generate(filtered.length, (i) {
              return Column(
                children: [
                  InkWell(
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            filtered[i],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: _yellow,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < filtered.length - 1)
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
        ),
      ],
    );
  }

  Widget _buildOthersBody() {
    final tabs = ['New Number', 'Added Numbers', 'Beneficiaries'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3 Sub-tabs
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.15),
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: List.generate(tabs.length, (i) {
              final active = _othersTab == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _othersTab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: active ? _yellow : Colors.transparent,
                          width: 2.2,
                        ),
                      ),
                    ),
                    child: Text(
                      tabs[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: active ? Colors.white : const Color(0xFF9A9A9A),
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 22),

        if (_othersTab == 0) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Mobile Number',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFF141414),
              border: Border(
                bottom: BorderSide(color: _yellow, width: 1.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'Enter Number',
                      hintStyle: TextStyle(
                        color: Color(0xFFD4AC0D),
                        fontSize: 14.5,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Icon(
                  Icons.contact_phone_outlined,
                  color: Color(0xFFD4AC0D),
                  size: 20,
                ),
              ],
            ),
          ),
        ] else ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Your Beneficiaries (0)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 44),
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F242A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 44,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F242A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 68,
                      height: 78,
                      decoration: BoxDecoration(
                        color: const Color(0xFF282E36),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Color(0xFF6B737E),
                        size: 36,
                      ),
                    ),
                    const Icon(
                      Icons.search_rounded,
                      color: Color(0xFFB4BECA),
                      size: 112,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      text: 'You do not have any saved beneficiaries, ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: 'click here',
                          style: TextStyle(color: _yellow),
                        ),
                        TextSpan(text: ' to manage added numbers'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. My Profile Screen (100% Exact match to Screenshots 6 & 7)
// ─────────────────────────────────────────────────────────────────────────────
class MtnProfileScreen extends StatelessWidget {
  const MtnProfileScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar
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
                          'Profile',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Row(
                        children: const [
                          Text(
                            'Edit ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Icon(
                            Icons.edit_note_rounded,
                            color: _yellow,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable Body
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 50),
                    children: [
                      // Centered Avatar & Header
                      Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF2D2D2D),
                          ),
                          child: const Center(
                            child: Text(
                              'BS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Brown Stanley',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          'fgcid185496@gmail.com',
                          style: TextStyle(
                            color: Color(0xFF9A9A9A),
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          '08166832641',
                          style: TextStyle(
                            color: Color(0xFF9A9A9A),
                            fontSize: 13.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                      _sectionDivider('Personal Information'),
                      const SizedBox(height: 16),

                      _infoCard(
                        icon: Icons.call_outlined,
                        label: 'Name',
                        value: 'Brown Stanley',
                      ),
                      _infoCard(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: 'fgcid185496@gmail.com',
                      ),
                      _infoCard(
                        icon: Icons.call_outlined,
                        label: 'Alternative Phone',
                        value: 'NA',
                      ),
                      _infoCard(
                        icon: Icons.calendar_today_outlined,
                        label: 'Birthday',
                        value: '',
                      ),
                      _infoCard(
                        icon: Icons.local_offer_outlined,
                        label: 'Tariff Plan',
                        value: '',
                      ),
                      _infoCard(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date of Activation',
                        value: '',
                      ),

                      // Device Name | Model Name
                      Row(
                        children: [
                          Expanded(
                            child: _compactInfoCard(
                              label: 'Device Name',
                              value: 'iPhone',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _compactInfoCard(
                              label: 'Model Name',
                              value: 'iPhone XR',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),
                      _sectionDivider('Communication Address'),
                      const SizedBox(height: 16),

                      const Text(
                        'Plot 390, HAMZA ABDUL ROAD,\n\nNEW MAITAMA KUBWA I, ABUJA FCT, NIGERIA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text(
                          'Get Direction',
                          style: TextStyle(
                            color: _yellow,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }

  Widget _sectionDivider(String title) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 0.8,
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 0.8,
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF303030), Color(0xFF222222), Color(0xFF191919)]),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6))
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF7D7D7D), size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8C8C8C),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactInfoCard({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF303030), Color(0xFF222222), Color(0xFF191919)]),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8C8C8C),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. View Details / Account Summary (100% Exact match to Screenshots 8, 9, 10)
// ─────────────────────────────────────────────────────────────────────────────
class MtnViewDetailsScreen extends StatefulWidget {
  final int initialTab;
  const MtnViewDetailsScreen({super.key, this.initialTab = 0});

  @override
  State<MtnViewDetailsScreen> createState() => _MtnViewDetailsScreenState();
}

class _MtnViewDetailsScreenState extends State<MtnViewDetailsScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  late int _selectedTab;

  final List<String> _tabs = ['Deposits', 'Earnings', 'Airtime', 'Data'];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar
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
                          'View Details',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // User Info + Switch Account
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Brown Stanley',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '08166832641',
                              style: TextStyle(
                                color: Color(0xFF8C8C8C),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 4 Tabs: Deposits | Earnings | Airtime | Data
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF121212),
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 0.8,
                      ),
                    ),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final active = _selectedTab == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: active ? _yellow : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                            ),
                            child: Text(
                              _tabs[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : const Color(0xFFB0B0B0),
                                fontSize: 13.5,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 22),

                // Active Tab Body
                if (_selectedTab == 0) _buildDepositsTab(),
                if (_selectedTab == 1) _buildEarningsTab(),
                if (_selectedTab == 2) _buildAirtimeTab(),
                if (_selectedTab == 3) _buildDataTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositsTab() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD84D), Color(0xFFFFC107)],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Available Balance',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₦-4,580.81',
                        style: TextStyle(
                          color: Color(0xFFD60000),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Text(
                        'Total Deposited',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₦0.00',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(Routes.addMoneyScreen),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A0A0A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Deposit',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => Get.toNamed(Routes.transactionHistoryScreen),
          child: const Text(
            'View Deposit History >',
            style: TextStyle(
              color: _yellow,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _fourQuickTiles(),
      ],
    );
  }

  Widget _buildEarningsTab() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD84D), Color(0xFFFFC107)],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Earning Balance',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₦0.00',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Text(
                        'Daily Return',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '2% / day',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(Routes.moneyOutScreen),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A0A0A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Withdraw',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => Get.toNamed(Routes.transactionHistoryScreen),
          child: const Text(
            'View Earnings History >',
            style: TextStyle(
              color: _yellow,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _fourQuickTiles(),
      ],
    );
  }

  Widget _buildDataTab() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD84D), Color(0xFFFFC107)],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Balance',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: '0 MB ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        TextSpan(
                          text: 'left',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    'Free Data Bonus',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '0 MB',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _fourQuickTiles(),
      ],
    );
  }

  Widget _buildAirtimeTab() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD84D), Color(0xFFFFC107)],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Airtime Balance',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₦0.00',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Text(
                        'Bonus',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₦0.00',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(Routes.airtimeScreen),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A0A0A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Recharge',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => Get.toNamed(Routes.airtimeScreen),
          child: const Text(
            'View Airtime Details >',
            style: TextStyle(
              color: _yellow,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _fourQuickTiles(),
      ],
    );
  }

  Widget _fourQuickTiles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _quickTile(
            icon: Icons.public_rounded,
            label: 'Roaming',
            onTap: () => Get.to(() => const MtnRoamingScreen()),
          ),
          _quickTile(
            icon: Icons.login_rounded,
            label: 'Share',
            onTap: () => Get.toNamed(Routes.transferMoneyScreen),
          ),
          _quickTile(
            icon: Icons.shopping_bag_outlined,
            label: 'Offers',
            onTap: () => Get.to(() => const MtnOfferScreen(),
                transition: Transition.rightToLeft),
          ),
          _quickTile(
            icon: Icons.layers_outlined,
            label: 'Subscription',
            onTap: () => Get.toNamed(Routes.subscriptionScreen),
          ),
        ],
      ),
    );
  }

  Widget _quickTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF303030), Color(0xFF191919)]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 5))
              ],
            ),
            child: Icon(icon, color: _yellow, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. Security Settings Screen (100% Exact match to Screenshots 11 & 12)
// ─────────────────────────────────────────────────────────────────────────────
class MtnSecuritySettingsScreen extends StatefulWidget {
  const MtnSecuritySettingsScreen({super.key});

  @override
  State<MtnSecuritySettingsScreen> createState() =>
      _MtnSecuritySettingsScreenState();
}

class _MtnSecuritySettingsScreenState extends State<MtnSecuritySettingsScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  int _tab = 0; // 0 = SignIn Authentication, 1 = Transaction Authentication
  String _selectedAuth = 'None - No Verification';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Security Settings',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // Two Pill Tabs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: _pillTab(
                          label: 'SignIn\nAuthentication',
                          active: _tab == 0,
                          onTap: () => setState(() => _tab = 0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _pillTab(
                          label: 'Transaction\nAuthentication',
                          active: _tab == 1,
                          onTap: () => setState(() => _tab = 1),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Body
                if (_tab == 0)
                  _buildSignInAuthCard()
                else
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 18),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141414),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Bitel Share & Data Gifting Authentication',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Safeguard your account while buying for and sharing with other Bitel numbers. Your existing share PIN can be used for your transactions.',
                                style: TextStyle(
                                  color: Color(0xFFB5B5B5),
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _radioOption('PIN'),
                              const SizedBox(height: 14),
                              _radioOption('OTP'),
                              const SizedBox(height: 14),
                              _radioOption('None - No Verification'),
                              const SizedBox(height: 18),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1F1F1F),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.info_rounded,
                                        color: Color(0xFF9A9A9A), size: 22),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Your selection will be used for all data transfers and purchases. PIN offers a quicker authentication',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                          child: SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                Get.snackbar(
                                  'Bitel',
                                  'Security settings saved',
                                  backgroundColor: const Color(0xFF1E1E1E),
                                  colorText: Colors.white,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _selectedAuth.isNotEmpty
                                    ? _yellow
                                    : const Color(0xFFA0A5AC),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              child: const Text(
                                'Save Settings',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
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
      ),
    );
  }

  Widget _buildSignInAuthCard() {
    final user = FirebaseAuth.instance.currentUser;
    final isGoogle =
        user?.providerData.any((p) => p.providerId == 'google.com') ?? false;
    final email = (user?.email?.trim().isNotEmpty == true)
        ? user!.email!.trim()
        : LocalStorage.email.trim();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Active Sign-In Method',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'This is the authentication method currently linked to your Bitel account.',
            style: TextStyle(
              color: Color(0xFFB5B5B5),
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1F24),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _yellow.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _yellow.withValues(alpha: 0.14),
                  ),
                  child: Icon(
                    isGoogle
                        ? Icons.g_mobiledata_rounded
                        : Icons.email_outlined,
                    color: _yellow,
                    size: isGoogle ? 28 : 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isGoogle ? 'Google Sign-In' : 'Email Sign-In',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFB5B5B5),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2FA866).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      color: Color(0xFF2FA866),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

  Widget _pillTab({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: active ? _yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.black : Colors.white,
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }

  Widget _radioOption(String value) {
    final bool selected = _selectedAuth == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedAuth = value),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? _yellow : const Color(0xFF9A9A9A),
                width: 2,
              ),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _yellow,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. Log Out Bottom Sheet (100% Exact match to Screenshot 1)
// ─────────────────────────────────────────────────────────────────────────────
void showMtnLogoutSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.14),
              width: 1,
            ),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          14,
          24,
          MediaQuery.of(sheetContext).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 28),

            // Soft Blush Circle with Orange-Red Exit Icon
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFFEAE6),
              ),
              child: const Center(
                child: Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFE84225),
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Log Out',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Are you sure you want to log out?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 24),

            // Solid Orange-Red Pill Button: Yes, Log Out
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  if (Get.isRegistered<LogInController>()) {
                    Get.find<LogInController>().logOutProcess();
                  } else {
                    Get.offAllNamed(Routes.onboardScreen);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE83A24),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'Yes, Log Out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            GestureDetector(
              onTap: () => Navigator.of(sheetContext).pop(),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'No, Go Back',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. Terms and Conditions Screen (100% Exact match to Screenshots 2 & 4)
// ─────────────────────────────────────────────────────────────────────────────
class MtnTermsScreen extends StatelessWidget {
  const MtnTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top-left Back Arrow
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),

                // Sticky Document + (i) Icon Badge
                Center(
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 58,
                          height: 62,
                          decoration: BoxDecoration(
                            color: const Color(0xFFBDBDBD),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 15,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                width: 28,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                    children: const [
                      Text(
                        'Terms and Conditions',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFCD402),
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Bitel Telecommunication Limited — User Agreement',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '1. ACCEPTANCE OF TERMS OF USE & CAPACITY TO CONTRACT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'By downloading, accessing, registering on, or using the Bitel Telecommunication mobile application and associated digital services ("Bitel App"), you agree to be legally bound by these Terms and Conditions ("Terms of Use"). You warrant that you are at least 18 years of age, possess full legal capacity to enter into a binding contract under the laws of the Federal Republic of Nigeria, and that all registration and verification details submitted by you are true, accurate, and complete.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '2. BITEL TELECOMMUNICATION SERVICES & DISTRIBUTION PROGRAM',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Bitel Telecommunication provides telecommunications, airtime, mobile data, bulk telecom distribution, and wallet services across Nigeria. Through our Deposit, Distribute & Earn program, eligible users may fund their Available Balance to participate in Bitel’s Internet data distribution network and receive daily distribution bonuses (up to 2% daily) into their Earning Balance, together with complimentary data bonuses where applicable. Users may request withdrawal of accrued earnings or liquidate distribution capital subject to platform settlement rules, minimum thresholds, and verification checks.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '3. AIRTIME, DATA & BULK TELECOM PURCHASES',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'All airtime, mobile data, and bulk telecom purchases initiated through the Bitel App are processed electronically in real time. Users may pay using their Available Balance, Earning Balance, Bank Transfer, Card, or USSD. You are solely responsible for verifying the recipient mobile number, network provider, and bundle selection prior to confirming any transaction. Successful telecom recharges and data deliveries are final and non-reversible once fulfilled by the underlying network operator.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '4. ACCOUNT SECURITY, KYC & PROHIBITED CONDUCT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'You are responsible for maintaining the confidentiality of your login credentials, email sign-in links, Google account access, and transaction PIN/OTP settings. Bitel Telecommunication reserves the right to request Know Your Customer (KYC) verification, suspend suspicious accounts, or delay settlements where fraud, money laundering, automated abuse, or unauthorized third-party access is suspected.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '5. DISCLAIMER & LIMITATION OF LIABILITY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Bitel Telecommunication shall not be held responsible for any indirect, incidental, or consequential loss, expense, or damage suffered or incurred by any User as a result of accessing this application, utilizing any service offered herein, or relying on any information contained herein, including but not limited to:\n\n5.1 Errors or discrepancies in recipient numbers or bank account details provided by the User;\n5.2 Any unauthorized access to the User’s device, email, or account by third parties;\n5.3 Temporary network downtime, telecom carrier maintenance, or failure of third-party banking and payment gateways beyond Bitel’s reasonable control.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '6. INTELLECTUAL PROPERTY & KNOW-HOW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        '6.1 All trademarks, brand logos, graphics, icons, interfaces, software code, Know-How, and trade secrets displayed or used in connection with this application are owned by or licensed exclusively to Bitel Telecommunication.\n\n6.2 "Know-How" means all technical architectures, distribution workflows, pricing models, designs, documentation, and operational processes developed by Bitel Telecommunication. No right or license is granted to copy, reverse-engineer, redistribute, or commercially exploit any part of the Bitel App without prior written consent.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '7. MODIFICATION OF TERMS & GOVERNING LAW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Bitel Telecommunication reserves the right, at its sole discretion, to amend or update these Terms of Use at any time. Updated terms take effect immediately upon publication in the Bitel App, and your continued use constitutes acceptance. These Terms of Use are governed by and construed in accordance with the laws of the Federal Republic of Nigeria.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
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
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. Privacy Policy Screen (100% Exact match to Screenshot 3)
// ─────────────────────────────────────────────────────────────────────────────
class MtnPrivacyScreen extends StatelessWidget {
  const MtnPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top-left Back Arrow
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),

                // Handshake Icon
                const Center(
                  child: Icon(
                    Icons.handshake_rounded,
                    color: Color(0xFFBDBDBD),
                    size: 72,
                  ),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 90),
                    children: const [
                      Text(
                        'Privacy Policy',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFCD402),
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'BITEL TELECOMMUNICATION\nPRIVACY AND DATA PROTECTION POLICY (PRIVACY NOTICE)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'We respect your right to privacy, it is very important to us, and we take the protection of your privacy and ensuring the security of your Personal Data very seriously. Bitel Telecommunication is committed to the fair, lawful, and transparent processing of your Personal Data in strict compliance with the Nigeria Data Protection Act (NDPA) and all applicable telecommunications and financial regulations.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '1. WHO ARE WE?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'In this Privacy Notice, "Bitel", "Bitel Telecommunication", "we", "our", and "us" refers to Bitel Telecommunication Limited, a telecommunications and digital distribution services provider operating in the Federal Republic of Nigeria, with its corporate office at Plot 390, Hamza Abdul Road, New Maitama Kubwa I, Abuja FCT, Nigeria.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '2. PERSONAL DATA WE COLLECT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'When you register, verify your identity, deposit funds, distribute for daily bonuses, or purchase airtime and data on the Bitel App, we may collect and process:\n\n• Identity & Contact Information: Full name, email address, WhatsApp/mobile phone number, referral code, and KYC verification details;\n• Financial & Transaction Data: Wallet balances (Available Balance and Earning Balance), deposit and withdrawal records, bank transfer references, and telecom recharge history;\n• Technical & Device Information: Device model, operating system version, IP address, authentication provider (Email or Google Sign-In), and diagnostic logs used to prevent fraud.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '3. HOW WE USE YOUR PERSONAL DATA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'We process your Personal Data solely for legitimate business, contractual, and regulatory purposes, including:\n\n• Creating, authenticating, and securing your Bitel account;\n• Processing deposits, withdrawals, capital liquidation, and 2% daily distribution bonuses;\n• Delivering airtime, mobile data, and bulk telecom bundles across supported networks;\n• Detecting unauthorized access, preventing fraud, and complying with anti-money laundering (AML) obligations;\n• Providing responsive customer support via email, WhatsApp, Telegram, and in-app channels.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '4. DATA SHARING, RETENTION & SECURITY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Bitel Telecommunication does not sell or rent your Personal Data to third parties. We share necessary transaction details only with licensed payment processors, banking partners, telecom aggregators, and regulatory authorities where required by law. All data in transit and at rest is protected using industry-standard encryption, strict access controls, and continuous security monitoring, and is retained only for as long as necessary to fulfill service and statutory requirements.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        '5. YOUR DATA PROTECTION RIGHTS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Under the Nigeria Data Protection Act (NDPA), you have the right to request access to the Personal Data we hold about you, request correction of inaccurate information, withdraw consent where processing is based on consent, object to certain processing activities, and request deletion of your account data subject to legal retention obligations. You may exercise these rights at any time by contacting Bitel Telecommunication Support through the Contact Us section in the app.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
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
}

// ─────────────────────────────────────────────────────────────────────────────
// 8. Offer Screen (100% Exact match to Offer Screenshots 1, 2, 3)
// ─────────────────────────────────────────────────────────────────────────────
class MtnOfferScreen extends StatelessWidget {
  const MtnOfferScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    final storedName = LocalStorage.fullName.trim();
    final storedPhone = LocalStorage.phoneNumber.trim();
    final displayName = storedName.isNotEmpty ? storedName : 'Brown Stanley';
    final displayPhone = storedPhone.isNotEmpty ? storedPhone : '2348166832641';
    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    final bulkDeals = [
      _MegaDealItem(
        tag: '20% OFF • Bulk Airtime',
        title: '?50,000 Airtime\nfor ?40,000',
        ctaLabel: 'Buy with Earnings',
        isDark: true,
        isPolkaEgg: true,
        onTap: () => Get.toNamed(Routes.airtimeScreen),
      ),
      _MegaDealItem(
        tag: '25% OFF • Bulk Data',
        title: '50GB Bulk Data\nfor ?12,000',
        ctaLabel: 'Buy with Earnings',
        isDark: false,
        isPolkaEgg: false,
        onTap: () => Get.toNamed(Routes.dataScreen),
      ),
      _MegaDealItem(
        tag: '18% OFF • All Networks',
        title: '10GB Data Bundle\nfor ?2,400',
        ctaLabel: 'Buy Now',
        isDark: true,
        isPolkaEgg: true,
        onTap: () => Get.toNamed(Routes.dataScreen),
      ),
      _MegaDealItem(
        tag: '15% OFF • Airtime',
        title: '?20,000 Airtime\nfor ?17,000',
        ctaLabel: 'Buy with Earnings',
        isDark: false,
        isPolkaEgg: false,
        onTap: () => Get.toNamed(Routes.airtimeScreen),
      ),
      _MegaDealItem(
        tag: '22% OFF • Reseller Pack',
        title: '100GB Bulk Data\nfor ?21,500',
        ctaLabel: 'Buy with Earnings',
        isDark: true,
        isPolkaEgg: true,
        onTap: () => Get.toNamed(Routes.dataScreen),
      ),
      _MegaDealItem(
        tag: 'Deposit Bonus',
        title: 'Free 2GB Data on\n?10,000+ Deposit',
        ctaLabel: 'Deposit & Claim',
        isDark: false,
        isPolkaEgg: false,
        onTap: () => Get.toNamed(Routes.addMoneyScreen),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Offers',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 100),
                    children: [
                      // User Header Row with Pay with Earnings Pill
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF222222),
                                border: Border.all(
                                  color: _yellow.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  initials.isEmpty ? 'BS' : initials,
                                  style: const TextStyle(
                                    color: _yellow,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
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
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    displayPhone,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _yellow.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _yellow.withValues(alpha: 0.45),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.trending_up_rounded,
                                      color: _yellow, size: 14),
                                  SizedBox(width: 5),
                                  Text(
                                    'Pay with Earnings',
                                    style: TextStyle(
                                      color: _yellow,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      _offerSectionDivider('Bulk & Discounted Deals ', '(6)'),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 162,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          itemCount: bulkDeals.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (ctx, i) =>
                              _buildMegaDealCard(context, bulkDeals[i]),
                        ),
                      ),

                      const SizedBox(height: 20),

                      _offerSectionDivider(
                          'Exclusive Distributor Drop ', '(1)'),
                      const SizedBox(height: 12),
                      _buildInvestorBonusCard(),

                      const SizedBox(height: 20),

                      _offerSectionDivider('Hot Deals From Earnings ', '(3)'),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          'Buy airtime & data cheaper directly from your earnings',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 166,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          children: [
                            _buildHotDealCard1(context),
                            const SizedBox(width: 12),
                            _buildHotDealCard2(context),
                            const SizedBox(width: 12),
                            _buildReferDealCard(context),
                          ],
                        ),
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

  Widget _offerSectionDivider(String label, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: count,
                    style: const TextStyle(
                      color: _yellow,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMegaDealCard(BuildContext context, _MegaDealItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        width: MediaQuery.of(context).size.width - 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: item.isDark
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF282A2E), Color(0xFF131416)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF3C4FB), Color(0xFFDF9EEB)],
                ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.tag,
                    style: TextStyle(
                      color: item.isDark ? _yellow : Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    style: TextStyle(
                      color: item.isDark ? Colors.white : Colors.black,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item.ctaLabel,
                    style: TextStyle(
                      color: item.isDark ? _yellow : Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 92,
              height: 120,
              child: CustomPaint(
                painter: _EasterEggPainter(isPolka: item.isPolkaEgg),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestorBonusCard() {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.addMoneyScreen),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        height: 168,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2B2D30), Color(0xFF111214)],
          ),
        ),
        child: Stack(
          children: [
            // Top-center yellow trapezoidal badge
            Align(
              alignment: Alignment.topCenter,
              child: CustomPaint(
                painter: _TrapezoidBadgePainter(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                  child: Text(
                    '2% Daily + Free Data',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 38, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DEPOSIT, DISTRIBUTE & EARN',
                          style: TextStyle(
                            color: _yellow,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Earn 2% Daily Bonus',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Plus free data bonus on every deposit',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _yellow,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Deposit Now',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 88,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _yellow.withValues(alpha: 0.25),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.auto_graph_rounded,
                        color: _yellow,
                        size: 52,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotDealCard1(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.dataScreen),
      child: Container(
        width: MediaQuery.of(context).size.width - 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF282A2E), Color(0xFF131416)],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '50GB Bulk Data Pack',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Get 50GB for ?12,000.\nSave ?4,000 via Earnings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Pay with Earnings',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _yellow.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(
                Icons.wifi_rounded,
                color: _yellow,
                size: 52,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotDealCard2(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.airtimeScreen),
      child: Container(
        width: MediaQuery.of(context).size.width - 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE0F8FA), Color(0xFFB7EAEF)],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '?25,000 Bulk Airtime',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Pay ?20,000 (20% OFF)\nAll major networks',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Pay with Earnings',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFB8860B),
                size: 52,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferDealCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.snackbar(
        'Refer & Earn',
        'Share your referral link to earn 1GB free data + 5% bonus!',
        backgroundColor: const Color(0xFF1E1E1E),
        colorText: Colors.white,
      ),
      child: Container(
        width: MediaQuery.of(context).size.width - 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3E2B10), Color(0xFF201507)],
          ),
          border: Border.all(color: _yellow.withValues(alpha: 0.3)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Refer & Earn Bonus',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Invite friends & earn 1GB\n+ 5% commission',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Invite Now',
                    style: TextStyle(
                      color: _yellow,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _yellow.withValues(alpha: 0.16),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: _yellow,
                size: 46,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MegaDealItem {
  final String tag;
  final String title;
  final String ctaLabel;
  final bool isDark;
  final bool isPolkaEgg;
  final VoidCallback onTap;

  const _MegaDealItem({
    required this.tag,
    required this.title,
    required this.ctaLabel,
    required this.isDark,
    required this.isPolkaEgg,
    required this.onTap,
  });
}

class _EasterEggPainter extends CustomPainter {
  final bool isPolka;
  const _EasterEggPainter({required this.isPolka});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    final eggPath = Path()..addOval(rect);

    final basePaint = Paint()
      ..color = isPolka ? const Color(0xFFFFD95A) : const Color(0xFFD65A5A)
      ..style = PaintingStyle.fill;
    canvas.drawPath(eggPath, basePaint);

    canvas.save();
    canvas.clipPath(eggPath);

    if (isPolka) {
      final dotPaint = Paint()..color = const Color(0xFFEF6C74);
      final dots = [
        Offset(size.width * 0.30, size.height * 0.20),
        Offset(size.width * 0.62, size.height * 0.22),
        Offset(size.width * 0.45, size.height * 0.36),
        Offset(size.width * 0.22, size.height * 0.48),
        Offset(size.width * 0.72, size.height * 0.48),
        Offset(size.width * 0.46, size.height * 0.60),
        Offset(size.width * 0.24, size.height * 0.74),
        Offset(size.width * 0.68, size.height * 0.74),
        Offset(size.width * 0.46, size.height * 0.86),
      ];
      for (final d in dots) {
        canvas.drawCircle(d, 5.5, dotPaint);
      }
    } else {
      final stripeWhite = Paint()
        ..color = const Color(0xFFF6EFE6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5;
      final stripeYellow = Paint()
        ..color = const Color(0xFFFFD233)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5;

      for (int i = -1; i < 4; i++) {
        final dx = i * 24.0;
        final path = Path()
          ..moveTo(dx, 0)
          ..quadraticBezierTo(dx + 22, size.height * 0.5, dx + 6, size.height);
        canvas.drawPath(path, i.isEven ? stripeWhite : stripeYellow);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_EasterEggPainter oldDelegate) =>
      oldDelegate.isPolka != isPolka;
}

class _TrapezoidBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFCD402)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - 14, size.height)
      ..lineTo(14, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrapezoidBadgePainter oldDelegate) => false;
}
