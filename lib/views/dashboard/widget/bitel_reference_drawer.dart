import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/utils/local_storage.dart';
import '../../../routes/routes.dart';
import '../screen/mtn_drawer_pages.dart';
import 'bitel_logout_sheet.dart';
import 'mtn_side_drawer.dart' show MtnNotificationScreen;
import '../screen/mtn_help_screen.dart';
import '../screen/bitel_editable_profile_screen.dart';
import '../screen/bitel_account_summary_screen.dart';
import '../../navigation/screen/activity_screen.dart';

class BitelReferenceDrawer extends StatefulWidget {
  const BitelReferenceDrawer({super.key});

  @override
  State<BitelReferenceDrawer> createState() => _BitelReferenceDrawerState();
}

class _BitelReferenceDrawerState extends State<BitelReferenceDrawer> {
  static const _muted = Color(0xFF858585);

  void _open(Widget page) {
    Navigator.of(context).pop();
    Get.to(() => page, transition: Transition.rightToLeft);
  }

  void _openRoute(String route) {
    Navigator.of(context).pop();
    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = LocalStorage.fullName.trim().isNotEmpty
        ? LocalStorage.fullName.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Bitel user');
    final number = LocalStorage.phoneNumber.trim();
    final initial = name[0].toUpperCase();
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Drawer(
      width: math.min(MediaQuery.sizeOf(context).width * .80, 320.0),
      backgroundColor: const Color(0xFF090909),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.85, -0.15),
            radius: 1.5,
            colors: [Color(0xFF171717), Color(0xFF090909)],
          ),
        ),
        child: Column(
          children: [
            _profileHeader(name, number, initial),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(11, 12, 11, 8),
                children: [
                  _standaloneSection(
                    'Account Summary',
                    'View your account & balance overview',
                    Icons.list_alt_outlined,
                    onTap: () => _open(const BitelAccountSummaryScreen()),
                  ),
                  _standaloneSection(
                    'My Profile',
                    'Personal info & account details',
                    Icons.person_outline,
                    onTap: () => _open(const BitelEditableProfileScreen()),
                  ),
                  _standaloneSection(
                    'Transaction History',
                    'Data, airtime & service records',
                    Icons.history,
                    onTap: () => _openRoute(Routes.transactionHistoryScreen),
                  ),
                  _standaloneSection(
                    'Payment History',
                    'View all your payments',
                    Icons.receipt_long_outlined,
                    onTap: () => _open(const ActivityScreen()),
                  ),
                  _standaloneSection(
                    'Contact Us',
                    'Chat, call or email support',
                    Icons.contact_support_outlined,
                    onTap: () => _open(const MtnContactUsScreen()),
                  ),
                  _standaloneSection(
                    'Notifications',
                    'View your alerts and messages',
                    Icons.notifications_none_outlined,
                    onTap: () => _open(const MtnNotificationScreen()),
                  ),
                  _standaloneSection(
                    'Privacy Policy',
                    'How your data is handled',
                    Icons.privacy_tip_outlined,
                    onTap: () => _open(const MtnPrivacyScreen()),
                  ),
                  _standaloneSection(
                    'Terms of Use',
                    'Service terms and conditions',
                    Icons.description_outlined,
                    onTap: () => _open(const MtnTermsScreen()),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: const Color(0xFF343434)),
            InkWell(
              onTap: () {
                final nav = Navigator.of(context);
                final rootContext = nav.context;
                nav.pop();
                showBitelLogoutSheet(rootContext);
              },
              child: Container(
                width: double.infinity,
                height: 56 + bottomInset,
                padding: EdgeInsets.fromLTRB(20, 15, 14, bottomInset + 12),
                alignment: Alignment.topLeft,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.logout_rounded,
                        color: Color(0xFFE34454), size: 19),
                    SizedBox(width: 12),
                    Text('Log out',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileHeader(String name, String number, String initial) {
    return Container(
      height: MediaQuery.paddingOf(context).top + 116,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          19, MediaQuery.paddingOf(context).top + 30, 7, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0B0B0B),
        border: Border(bottom: BorderSide(color: Color(0xFF303030))),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF303030),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE6C49A), width: 3),
            ),
            alignment: Alignment.center,
            child: Text(initial,
                style: const TextStyle(color: Colors.white, fontSize: 17)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    const TextSpan(
                        text: "Y'ello, ",
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic)),
                    TextSpan(text: name),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                if (number.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(number,
                      maxLines: 1,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _standaloneSection(
    String title,
    String subtitle,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF333333), Color(0xFF2B2B2B), Color(0xFF262626)],
          stops: [0, .48, 1],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF454545), width: .45),
        boxShadow: const [
          BoxShadow(
              color: Color(0xB8000000), blurRadius: 15, offset: Offset(0, 7)),
          BoxShadow(
              color: Color(0x1AFFFFFF), blurRadius: 8, offset: Offset(-2, -2)),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 55,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3D3D3D), Color(0xFF303030)],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF484848), width: .4),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _muted, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _muted, size: 18),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}
