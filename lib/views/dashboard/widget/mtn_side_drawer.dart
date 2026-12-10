import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../base/utils/notification_store.dart';
import '../screen/mtn_drawer_pages.dart';
import '../screen/bitel_editable_profile_screen.dart';
import '../screen/bitel_account_summary_screen.dart';
import 'bitel_logout_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BS Side Drawer (100% Exact match to Screenshot 1)
// ─────────────────────────────────────────────────────────────────────────────
class MtnSideDrawer extends StatelessWidget {
  const MtnSideDrawer({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.80,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        children: [
          // ── Warm Dark-Gold Top Header ─────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              18,
              MediaQuery.of(context).padding.top + 18,
              18,
              18,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF14120A),
                  Color(0xFF282008),
                  Color(0xFF1A1504),
                ],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0xFF262626), width: 0.8),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF2E2E2E),
                  ),
                  child: const Center(
                    child: Text(
                      'BS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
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
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            TextSpan(
                              text: 'Brown Stanley',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '08166832641',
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

          // ── Drawer Menu Items ─────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _drawerItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isActive: true,
                  onTap: () => Navigator.of(context).pop(),
                ),
                _drawerItem(
                  icon: Icons.refresh_rounded,
                  label: 'Account Summary',
                  onTap: () {
                    Navigator.of(context).pop();
                    Get.to(() => const BitelAccountSummaryScreen(),
                        transition: Transition.rightToLeft);
                  },
                ),
                _drawerItem(
                  icon: Icons.verified_user_rounded,
                  label: 'Security Settings',
                  onTap: () {
                    Navigator.of(context).pop();
                    Get.to(() => const MtnSecuritySettingsScreen(),
                        transition: Transition.rightToLeft);
                  },
                ),
                _drawerItem(
                  icon: Icons.person_rounded,
                  label: 'My Profile',
                  onTap: () {
                    Navigator.of(context).pop();
                    Get.to(() => const BitelEditableProfileScreen(),
                        transition: Transition.rightToLeft);
                  },
                ),
                _drawerItem(
                  icon: Icons.lock_rounded,
                  label: 'Notification',
                  onTap: () {
                    Navigator.of(context).pop();
                    Get.to(() => const MtnNotificationScreen(),
                        transition: Transition.rightToLeft);
                  },
                ),
              ],
            ),
          ),

          // ── Pinned Log out Footer ─────────────────────────────────────────
          Divider(
            color: Colors.white.withValues(alpha: 0.14),
            height: 1,
            thickness: 0.8,
          ),
          InkWell(
            onTap: () {
              final nav = Navigator.of(context);
              final rootContext = nav.context;
              nav.pop();
              showBitelLogoutSheet(rootContext);
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).padding.bottom + 20,
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF5A0B0B),
                      border: Border.all(
                        color: const Color(0xFFE53935),
                        width: 1,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'i',
                        style: TextStyle(
                          color: Color(0xFFE53935),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Text(
                    'Log out',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: isActive ? _yellow : const Color(0xFF7D7D7D),
            ),
            const SizedBox(width: 18),
            Text(
              label,
              style: TextStyle(
                color: isActive ? _yellow : const Color(0xFFB5B5B5),
                fontSize: 14.5,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Screen (100% Exact match to Screenshot 2)
// ─────────────────────────────────────────────────────────────────────────────
class MtnNotificationScreen extends StatefulWidget {
  const MtnNotificationScreen({super.key});

  @override
  State<MtnNotificationScreen> createState() => _MtnNotificationScreenState();
}

class _MtnNotificationScreenState extends State<MtnNotificationScreen> {
  List<AppNotificationItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _items = NotificationStore.getAll();
    NotificationStore.revision.addListener(_refreshItems);
  }

  void _refreshItems() {
    if (mounted) setState(() => _items = NotificationStore.getAll());
  }

  @override
  void dispose() {
    NotificationStore.revision.removeListener(_refreshItems);
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    final month = months[dt.month - 1];
    return '$day-$month-${dt.year}';
  }

  void _openDetail(AppNotificationItem item) {
    if (!item.isRead) {
      NotificationStore.markRead(item.id);
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(item.createdAt),
                style: const TextStyle(color: Colors.white54, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              Text(
                item.message,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFCD402),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _items.where((e) => !e.isRead).length;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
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
                          'Notification',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: const ShapeDecoration(
                            color: Color(0xFFFCD402),
                            shape: StadiumBorder(),
                          ),
                          child: Text(
                            '$unreadCount New',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: _items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFCD402)
                                      .withValues(alpha: 0.14),
                                ),
                                child: const _RingingBellIcon(),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Message box is empty',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFF1F1F1F),
                          ),
                          itemBuilder: (_, index) {
                            final item = _items[index];
                            return Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.horizontal,
                              resizeDuration: const Duration(milliseconds: 220),
                              movementDuration:
                                  const Duration(milliseconds: 240),
                              background: Container(
                                color: const Color(0xFF49300B),
                                alignment: Alignment.centerLeft,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: const Icon(Icons.delete_outline,
                                    color: Color(0xFFFCD402)),
                              ),
                              secondaryBackground: Container(
                                color: const Color(0xFF49300B),
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: const Icon(Icons.delete_outline,
                                    color: Color(0xFFFCD402)),
                              ),
                              onDismissed: (_) =>
                                  NotificationStore.remove(item.id),
                              child: InkWell(
                                onTap: () => _openDetail(item),
                                child: Container(
                                  color: item.isRead
                                      ? Colors.black
                                      : const Color(0xFF181818),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 18),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF5A5A5A),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.notifications_none_outlined,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    item.title,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                                if (!item.isRead) ...[
                                                  const SizedBox(width: 10),
                                                  Container(
                                                    width: 16,
                                                    height: 16,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Color(0xFFFCD402),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              _formatDate(item.createdAt),
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: Color(0xFFFCD402),
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Floating Zigi Chat Mascot
        ],
      ),
    );
  }
}

class _RingingBellIcon extends StatefulWidget {
  const _RingingBellIcon();

  @override
  State<_RingingBellIcon> createState() => _RingingBellIconState();
}

class _RingingBellIconState extends State<_RingingBellIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = _ctrl.value;
        // Ring for first 60% of cycle, pause briefly, then ring again
        final angle = t < 0.6
            ? math.sin(t * math.pi * 6) * 0.22 * (1 - t / 0.6)
            : 0.0;
        return Transform.rotate(
          angle: angle,
          alignment: Alignment.topCenter,
          child: child,
        );
      },
      child: const Icon(
        Icons.notifications_rounded,
        color: Color(0xFFFFCA58),
        size: 48,
      ),
    );
  }
}
