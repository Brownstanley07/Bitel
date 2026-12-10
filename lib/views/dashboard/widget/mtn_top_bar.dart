import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import '../../../base/utils/notification_store.dart';
import '../../../../routes/routes.dart';
import '../screen/mtn_drawer_pages.dart';
import '../screen/bitel_editable_profile_screen.dart';
import '../screen/mtn_help_screen.dart';
import '../screen/mtn_prestige_screen.dart';
import 'mtn_side_drawer.dart';
import 'bitel_network_picker.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Dashboard Top Bar & Coins Banner (Screenshots 11-14)
// ─────────────────────────────────────────────────────────────────────────────
class MtnTopBar extends StatelessWidget {
  final VoidCallback? onAvatarTap;
  const MtnTopBar({super.key, this.onAvatarTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── User Profile Header ───────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Row(
            children: [
              // Avatar circle with initials "BS"
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1F1F1F),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'BS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Name, Phone & Prestige Bronze Badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: "Y'ello, ",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          TextSpan(
                            text: 'Brown Stanley',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '08166832641',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Prestige Bronze Pill
                    GestureDetector(
                      onTap: () => Get.to(() => const MtnPrestigeScreen(),
                          transition: Transition.rightToLeft),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B4423).withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFB57C3D),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.workspace_premium_rounded,
                                size: 13, color: Color(0xFFF3C079)),
                            SizedBox(width: 4),
                            Text(
                              'Prestige Bronze >',
                              style: TextStyle(
                                color: Color(0xFFF3C079),
                                fontSize: 11,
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

              // Search icon
              IconButton(
                icon: const Icon(Icons.search_rounded,
                    color: Colors.white, size: 26),
                onPressed: () => _openSearchOverlay(context),
              ),

              // Notification bell with the current unread count.
              ValueListenableBuilder<int>(
                valueListenable: NotificationStore.revision,
                builder: (context, _, __) => GestureDetector(
                  onTap: () => Get.to(() => const MtnNotificationScreen(),
                      transition: Transition.rightToLeft),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_none_rounded,
                          color: Colors.white, size: 26),
                      if (NotificationStore.unreadCount > 0)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFCD402),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              NotificationStore.unreadCount > 99
                                  ? '99+'
                                  : '${NotificationStore.unreadCount}',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Live Investor & Bulk Airtime Activity Visualizer ────────────────
        const _LiveActivityTickerBanner(),
      ],
    );
  }

  void _openSearchOverlay(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Search',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (ctx, _, __) => const _MtnDashboardSearchOverlay(),
    );
  }
}

class _SearchActionItem {
  const _SearchActionItem({
    required this.title,
    required this.icon,
    required this.circleColor,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color circleColor;
  final Color iconColor;
  final VoidCallback onTap;
}

class _MtnDashboardSearchOverlay extends StatefulWidget {
  const _MtnDashboardSearchOverlay();

  @override
  State<_MtnDashboardSearchOverlay> createState() =>
      _MtnDashboardSearchOverlayState();
}

class _MtnDashboardSearchOverlayState
    extends State<_MtnDashboardSearchOverlay> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  late final List<_SearchActionItem> _allItems = [
    _SearchActionItem(
      title: 'Buy Airtime',
      icon: Icons.refresh_rounded,
      circleColor: const Color(0xFFFFE066),
      iconColor: Colors.black,
      onTap: () => showBitelNetworkPicker(context, BitelNetworkAction.airtime),
    ),
    _SearchActionItem(
      title: 'Buy Data',
      icon: Icons.local_mall_outlined,
      circleColor: const Color(0xFFC86A32),
      iconColor: Colors.white,
      onTap: () => showBitelNetworkPicker(context, BitelNetworkAction.data),
    ),
    _SearchActionItem(
      title: 'Deposit',
      icon: Icons.add_circle_outline_rounded,
      circleColor: const Color(0xFF2FA866),
      iconColor: Colors.white,
      onTap: () => Get.toNamed(Routes.addMoneyScreen),
    ),
    _SearchActionItem(
      title: 'Withdraw',
      icon: Icons.arrow_upward_rounded,
      circleColor: const Color(0xFFFCD402),
      iconColor: Colors.black,
      onTap: () => Get.toNamed(Routes.moneyOutScreen),
    ),
    _SearchActionItem(
      title: 'Deposit, Distribute & Earn',
      icon: Icons.auto_graph_rounded,
      circleColor: const Color(0xFFFCD402),
      iconColor: Colors.black,
      onTap: () => Get.toNamed(Routes.subscriptionScreen),
    ),
    _SearchActionItem(
      title: 'Redeem Free Data',
      icon: Icons.card_giftcard_rounded,
      circleColor: const Color(0xFF7B1FA2),
      iconColor: Colors.white,
      onTap: () => showBitelNetworkPicker(context, BitelNetworkAction.freeData),
    ),
    _SearchActionItem(
      title: 'My Distributions',
      icon: Icons.auto_graph_rounded,
      circleColor: const Color(0xFF0077B6),
      iconColor: Colors.white,
      onTap: () => Get.toNamed(Routes.subscriptionScreen),
    ),
    _SearchActionItem(
      title: 'Share & Transfer',
      icon: Icons.login_rounded,
      circleColor: const Color(0xFF009688),
      iconColor: Colors.white,
      onTap: () => Get.toNamed(Routes.transferMoneyScreen),
    ),
    _SearchActionItem(
      title: 'Offers & Deals',
      icon: Icons.local_offer_outlined,
      circleColor: const Color(0xFFE91E63),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const MtnOfferScreen(),
          transition: Transition.rightToLeft),
    ),
    _SearchActionItem(
      title: 'Roaming',
      icon: Icons.public_rounded,
      circleColor: const Color(0xFF1976D2),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const MtnRoamingScreen(),
          transition: Transition.rightToLeft),
    ),
    _SearchActionItem(
      title: 'Transaction History',
      icon: Icons.receipt_long_rounded,
      circleColor: const Color(0xFF5C6BC0),
      iconColor: Colors.white,
      onTap: () => Get.toNamed(Routes.transactionHistoryScreen),
    ),
    _SearchActionItem(
      title: 'Contact Us',
      icon: Icons.headset_mic_rounded,
      circleColor: const Color(0xFF2E7D32),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const MtnContactUsScreen(),
          transition: Transition.rightToLeft),
    ),
    _SearchActionItem(
      title: 'FAQ',
      icon: Icons.quiz_outlined,
      circleColor: const Color(0xFFF57C00),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const MtnFaqScreen(),
          transition: Transition.rightToLeft),
    ),
    _SearchActionItem(
      title: 'Profile',
      icon: Icons.person_outline_rounded,
      circleColor: const Color(0xFF546E7A),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const BitelEditableProfileScreen(),
          transition: Transition.rightToLeft),
    ),
    _SearchActionItem(
      title: 'Security Settings',
      icon: Icons.security_rounded,
      circleColor: const Color(0xFFD32F2F),
      iconColor: Colors.white,
      onTap: () => Get.to(() => const MtnSecuritySettingsScreen(),
          transition: Transition.rightToLeft),
    ),
  ];

  List<_SearchActionItem> get _filteredItems {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return _allItems.take(5).toList(growable: false);
    }
    return _allItems
        .where((item) => item.title.toLowerCase().contains(q))
        .toList(growable: false);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredItems;
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withValues(alpha: 0.48),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── White Search Input Pill ────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: GestureDetector(
                      onTap: () {}, // absorb tap inside input
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded,
                                color: Colors.black87, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                autofocus: true,
                                cursorColor: Colors.black,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Search services...',
                                  hintStyle: TextStyle(
                                    color: Colors.black38,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  isDense: true,
                                  border: InputBorder.none,
                                ),
                                onChanged: (val) =>
                                    setState(() => _query = val),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                if (_searchCtrl.text.isNotEmpty) {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF9E9E9E),
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Matching Results Card ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: GestureDetector(
                      onTap: () {}, // absorb tap inside results card
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.42,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF181A1E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: results.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 18),
                                child: Text(
                                  'No matching results found',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: results.length,
                                separatorBuilder: (_, __) => Container(
                                  height: 1,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                                itemBuilder: (ctx, i) {
                                  final item = results[i];
                                  return InkWell(
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      item.onTap();
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 13),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: item.circleColor,
                                            ),
                                            child: Icon(
                                              item.icon,
                                              color: item.iconColor,
                                              size: 17,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live Non-Stop Investor & Bulk Airtime Activity Visualizer
// ─────────────────────────────────────────────────────────────────────────────
enum _TickerEventType { deposit, withdraw, bulkAirtime, bulkData }

class _TickerEvent {
  const _TickerEvent({
    required this.type,
    required this.actor,
    required this.actionLabel,
    required this.highlight,
    required this.extraTag,
  });

  final _TickerEventType type;
  final String actor;
  final String actionLabel;
  final String highlight;
  final String? extraTag;
}

class _LiveActivityTickerBanner extends StatefulWidget {
  const _LiveActivityTickerBanner();

  @override
  State<_LiveActivityTickerBanner> createState() =>
      _LiveActivityTickerBannerState();
}

class _LiveActivityTickerBannerState extends State<_LiveActivityTickerBanner>
    with SingleTickerProviderStateMixin {
  static const Color _green = Color(0xFF22C55E);
  static const Color _red = Color(0xFFEF4444);
  static const Color _yellow = Color(0xFFFCD402);

  late final Ticker _ticker;
  final ScrollController _scrollCtrl = ScrollController();
  final math.Random _rng = math.Random();
  final Map<int, _TickerEvent> _cache = {};
  final List<String> _recentActors = [];
  final List<int> _recentAmounts = [];

  Duration _lastElapsed = Duration.zero;
  double _pulsePhase = 0;

  static const List<String> _prefixes = [
    '0803',
    '0806',
    '0813',
    '0816',
    '0810',
    '0814',
    '0703',
    '0706',
    '0903',
    '0906',
    '0802',
    '0805',
    '0913',
    '0916',
  ];

  static const List<String> _investorTags = [
    'Chinedu',
    'Amina',
    'Tunde',
    'Ngozi',
    'Ibrahim',
    'Kemi',
    'Emeka',
    'Zainab',
    'Femi',
    'Blessing',
    'Sadiq',
    'Uche',
    'Damilola',
    'Halima',
    'Segun',
    'Chioma',
    'Yusuf',
    'Temi',
    'Obinna',
    'Aisha',
  ];

  static const List<int> _depositAmounts = [
    35000,
    85000,
    150000,
    320000,
    650000,
    1250000,
    2400000,
    4800000,
    7500000,
    10500000,
    13800000,
    16500000,
  ];

  static const List<int> _withdrawAmounts = [
    25000,
    70000,
    140000,
    290000,
    550000,
    1150000,
    2100000,
    3900000,
    6400000,
    9800000,
  ];

  static const List<int> _bulkTelecomAmounts = [
    15000,
    25000,
    45000,
    75000,
    120000,
    185000,
    260000,
    350000,
    480000,
    650000,
    820000,
  ];

  static const List<int> _discounts = [15, 18, 20, 22, 25];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt <= 0 || dt > 0.1) return;

    _pulsePhase = (elapsed.inMilliseconds % 1400) / 1400.0;
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(_scrollCtrl.offset + dt * 48.0);
    }
    if (mounted) {
      setState(() {});
    }
  }

  String _formatNaira(int amount) {
    final s = amount.toString();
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

  _TickerEvent _eventForIndex(int index) {
    final existing = _cache[index];
    if (existing != null) return existing;

    // Prune far-behind items so memory stays tiny during infinite scrolling
    if (_cache.length > 36) {
      _cache.removeWhere((k, _) => k < index - 16);
    }

    // Cycle Deposit -> Bulk Airtime -> Withdraw -> Bulk Data
    final type = switch (index % 4) {
      0 => _TickerEventType.deposit,
      1 => _TickerEventType.bulkAirtime,
      2 => _TickerEventType.withdraw,
      _ => _TickerEventType.bulkData,
    };

    String actor;
    int guard = 0;
    do {
      final prefix = _prefixes[_rng.nextInt(_prefixes.length)];
      final tail = (1000 + _rng.nextInt(9000)).toString();
      final name = _investorTags[_rng.nextInt(_investorTags.length)];
      actor = '$name • $prefix***$tail';
      guard++;
    } while (_recentActors.contains(actor) && guard < 12);

    _recentActors.add(actor);
    if (_recentActors.length > 18) _recentActors.removeAt(0);

    final List<int> pool = switch (type) {
      _TickerEventType.deposit => _depositAmounts,
      _TickerEventType.withdraw => _withdrawAmounts,
      _TickerEventType.bulkAirtime ||
      _TickerEventType.bulkData =>
        _bulkTelecomAmounts,
    };

    int amount;
    guard = 0;
    do {
      final base = pool[_rng.nextInt(pool.length)];
      final jitter = (type == _TickerEventType.bulkAirtime ||
              type == _TickerEventType.bulkData ||
              base < 1000000)
          ? (_rng.nextInt(9) + 1) * 500
          : (_rng.nextInt(95) + 5) * 1000;
      amount = base + jitter;
      guard++;
    } while (_recentAmounts.contains(amount) && guard < 12);

    _recentAmounts.add(amount);
    if (_recentAmounts.length > 18) _recentAmounts.removeAt(0);

    final formatted = _formatNaira(amount);
    late final _TickerEvent generated;

    switch (type) {
      case _TickerEventType.deposit:
        generated = _TickerEvent(
          type: type,
          actor: actor,
          actionLabel: 'Deposited',
          highlight: '+₦$formatted',
          extraTag: null,
        );
        break;
      case _TickerEventType.withdraw:
        generated = _TickerEvent(
          type: type,
          actor: actor,
          actionLabel: 'Withdrew',
          highlight: '-₦$formatted',
          extraTag: null,
        );
        break;
      case _TickerEventType.bulkAirtime:
        final discount = _discounts[_rng.nextInt(_discounts.length)];
        generated = _TickerEvent(
          type: type,
          actor: actor,
          actionLabel: 'Bulk Airtime',
          highlight: '₦$formatted',
          extraTag: '$discount% OFF',
        );
        break;
      case _TickerEventType.bulkData:
        final discount = _discounts[_rng.nextInt(_discounts.length)];
        generated = _TickerEvent(
          type: type,
          actor: actor,
          actionLabel: 'Bulk Data',
          highlight: '₦$formatted',
          extraTag: '$discount% OFF',
        );
        break;
    }

    _cache[index] = generated;
    return generated;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulseOpacity =
        0.45 + 0.55 * (0.5 + 0.5 * math.sin(_pulsePhase * math.pi * 2));

    return Container(
      height: 50,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111419),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Anchored LIVE Pill ─────────────────────────────────────────────
          Container(
            height: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF181C23),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(13),
              ),
              border: Border(
                right: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _green.withValues(alpha: pulseOpacity),
                    boxShadow: [
                      BoxShadow(
                        color: _green.withValues(alpha: pulseOpacity * 0.7),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),

          // ── Continuous Non-Stop Ticker Stream ──────────────────────────────
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(13),
              ),
              child: ListView.builder(
                controller: _scrollCtrl,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                itemBuilder: (ctx, index) {
                  final ev = _eventForIndex(index);
                  final Color accent = switch (ev.type) {
                    _TickerEventType.deposit => _green,
                    _TickerEventType.withdraw => _red,
                    _TickerEventType.bulkAirtime ||
                    _TickerEventType.bulkData =>
                      _yellow,
                  };
                  final IconData icon = switch (ev.type) {
                    _TickerEventType.deposit => Icons.arrow_downward_rounded,
                    _TickerEventType.withdraw => Icons.arrow_upward_rounded,
                    _TickerEventType.bulkAirtime => Icons.bolt_rounded,
                    _TickerEventType.bulkData => Icons.wifi_rounded,
                  };

                  return Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.28),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.18),
                          ),
                          child: Icon(icon, color: accent, size: 12.5),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          '${ev.actor} • ',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${ev.actionLabel} ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ev.highlight,
                          style: TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (ev.extraTag != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _yellow,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              ev.extraTag!,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
