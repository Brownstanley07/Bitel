import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/local_storage.dart';
import '../../../base/utils/notification_store.dart';
import '../../../routes/routes.dart';
import 'mtn_side_drawer.dart' show MtnNotificationScreen;
import 'bitel_network_picker.dart';

class BitelHomeHeader extends StatelessWidget {
  const BitelHomeHeader({super.key, required this.onAvatarTap});

  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = LocalStorage.fullName.trim().isNotEmpty
        ? LocalStorage.fullName.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Bitel user');
    final number = LocalStorage.phoneNumber.trim();

    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF343238), Color(0xFF242328), Color(0xFF1B1A1F)],
          stops: [0, .52, 1],
        ),
        border: const Border(
          bottom: BorderSide(color: Color(0x33FCD402), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFCD402).withValues(alpha: .13),
            blurRadius: 18,
            spreadRadius: -7,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAvatarTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3B3A3F), Color(0xFF1D1C20)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFF2D29F), width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x66FCD402), blurRadius: 12, spreadRadius: 1),
                    ],
                  ),
                  child: Text(name[0].toUpperCase(),
                      style:
                          const TextStyle(color: Colors.white, fontSize: 16)),
                ),
                Positioned(
                  right: -3,
                  top: -2,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: const Color(0xFFE5B66F),
                    child: const Icon(Icons.workspace_premium_rounded,
                        size: 12, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: "Y'ello, ",
                        style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontStyle: FontStyle.italic,
                        foreground: Paint()..color = const Color(0xFFFFF4DF))),
                    TextSpan(
                        text: name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF7F4F0))),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Color(0xFFF7F4F0),
                      fontSize: 15,
                      height: 1.05,
                      letterSpacing: .1),
                ),
                if (number.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(number,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                              color: Color(0xFFD4D0D2),
                              fontSize: 13,
                              height: 1.1,
                              letterSpacing: .35)),
                ],
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.search, color: Colors.white, size: 24),
            onPressed: () => _openHomeSearch(context),
          ),
          ValueListenableBuilder<int>(
            valueListenable: NotificationStore.revision,
            builder: (context, _, __) => IconButton(
              visualDensity: VisualDensity.compact,
              icon: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.notifications_none_outlined,
                    color: Colors.white, size: 24),
                if (NotificationStore.unreadCount > 0)
                  Positioned(
                      right: -7,
                      top: -7,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 17, minHeight: 17),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: const BoxDecoration(
                            color: Color(0xFFFCD402), shape: BoxShape.circle),
                        child: Text(
                            NotificationStore.unreadCount > 99
                                ? '99+'
                                : '${NotificationStore.unreadCount}',
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.w800)),
                      )),
              ]),
              onPressed: () => Get.to(() => const MtnNotificationScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

void _openHomeSearch(BuildContext context) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Search',
    barrierColor: Colors.black.withValues(alpha: 0.78),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, __) => const _HomeSearchOverlay(),
  );
}

class _SearchDestination {
  const _SearchDestination({
    required this.label,
    required this.icon,
    required this.bg,
    required this.route,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final String route;
}

class _HomeSearchOverlay extends StatefulWidget {
  const _HomeSearchOverlay();

  @override
  State<_HomeSearchOverlay> createState() => _HomeSearchOverlayState();
}

class _HomeSearchOverlayState extends State<_HomeSearchOverlay> {
  final _controller = TextEditingController();

  static const _items = <_SearchDestination>[
    _SearchDestination(
      label: 'Offers',
      icon: Icons.card_giftcard_outlined,
      bg: Color(0xFFF9CF90),
      route: Routes.dataScreen,
    ),
    _SearchDestination(
      label: 'Borrow',
      icon: Icons.input_rounded,
      bg: Color(0xFFF8D094),
      route: Routes.dataScreen,
    ),
    _SearchDestination(
      label: 'Usage History',
      icon: Icons.receipt_outlined,
      bg: Color(0xFFFDE6C4),
      route: Routes.transactionHistoryScreen,
    ),
    _SearchDestination(
      label: 'Transaction History',
      icon: Icons.receipt_long_outlined,
      bg: Color(0xFFCCFBF1),
      route: Routes.transactionHistoryScreen,
    ),
    _SearchDestination(
      label: 'Manage Subscription',
      icon: Icons.subscriptions_outlined,
      bg: Color(0xFFF7EDDB),
      route: Routes.dataScreen,
    ),
    _SearchDestination(
      label: 'Buy Airtime',
      icon: Icons.phone_android_outlined,
      bg: Color(0xFFF8E789),
      route: Routes.airtimeScreen,
    ),
    _SearchDestination(
      label: 'Buy Data',
      icon: Icons.wifi_outlined,
      bg: Color(0xFFE0E7FF),
      route: Routes.dataScreen,
    ),
    _SearchDestination(
      label: 'Deposit Funds',
      icon: Icons.add_card_outlined,
      bg: Color(0xFFD1FAE5),
      route: Routes.addMoneyScreen,
    ),
    _SearchDestination(
      label: 'Withdraw',
      icon: Icons.account_balance_outlined,
      bg: Color(0xFFDBEAFE),
      route: Routes.moneyOutScreen,
    ),
    _SearchDestination(
      label: 'Contact Us',
      icon: Icons.support_agent_outlined,
      bg: Color(0xFFE9D5FF),
      route: Routes.supportScreen,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? _items
        : _items
            .where((item) => item.label.toLowerCase().contains(query))
            .toList();

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            color: Color(0xFF374151), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 16,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 15.5,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (_controller.text.isNotEmpty) {
                              setState(() => _controller.clear());
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          child: const Icon(
                            Icons.cancel,
                            color: Color(0xFFD1D5DB),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (filtered.isNotEmpty)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1C1E),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFF2C2C2E),
                          ),
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            return InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                final action = item.label == 'Buy Airtime'
                                    ? BitelNetworkAction.airtime
                                    : item.label == 'Buy Data'
                                        ? BitelNetworkAction.data
                                        : null;
                                if (action == null) {
                                  Get.toNamed(item.route);
                                } else {
                                  Future.microtask(() {
                                    final root = Get.context;
                                    if (root != null) {
                                      showBitelNetworkPicker(root, action);
                                    }
                                  });
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 13),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: item.bg,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        item.icon,
                                        color: const Color(0xFF1C1C1E),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        item.label,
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
                ),
            ],
          ),
        ),
      ),
    );
  }
}
