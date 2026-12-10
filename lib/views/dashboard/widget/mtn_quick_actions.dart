import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/routes.dart';
import '../screen/bitel_account_summary_screen.dart';
import 'bitel_network_picker.dart';

class MtnQuickActions extends StatelessWidget {
  const MtnQuickActions({super.key, this.onReferAndEarn});

  final VoidCallback? onReferAndEarn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      child: GridView.count(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 122,
        children: [
          _shortcut('Become a\ndistributor', _ShortcutArt.distributor,
              () => Get.toNamed(Routes.addMoneyScreen)),
          _shortcut(
              'Buy airtime',
              _ShortcutArt.airtime,
              () =>
                  showBitelNetworkPicker(context, BitelNetworkAction.airtime)),
          _shortcut(
              'Redeem free\ndata',
              _ShortcutArt.freeData,
              () =>
                  showBitelNetworkPicker(context, BitelNetworkAction.freeData)),
          _shortcut('Buy data', _ShortcutArt.buyData,
              () => showBitelNetworkPicker(context, BitelNetworkAction.data)),
          _shortcut(
              'Refer & earn',
              _ShortcutArt.referEarn,
              onReferAndEarn ??
                  () => Get.to(
                      () => const BitelAccountSummaryScreen(initialTab: 3))),
          _shortcut('History', _ShortcutArt.history,
              () => Get.toNamed(Routes.transactionHistoryScreen)),
        ],
      ),
    );
  }

  Widget _shortcut(String label, _ShortcutArt art, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF303030), Color(0xFF191919)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF4B4B4B), width: .7),
          boxShadow: const [
            BoxShadow(
                color: Color(0x55000000), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF252525), Color(0xFF191919)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x99000000),
                      blurRadius: 12,
                      offset: Offset(0, 5)),
                ],
              ),
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFCD402), Color(0xFFFFFFFF)],
                ).createShader(bounds),
                child: Icon(
                  _serviceIcon(art),
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _serviceIcon(_ShortcutArt art) => switch (art) {
        _ShortcutArt.distributor => Icons.handshake_outlined,
        _ShortcutArt.airtime => Icons.phone_rounded,
        _ShortcutArt.freeData => Icons.card_giftcard_outlined,
        _ShortcutArt.buyData => Icons.phone_android_outlined,
        _ShortcutArt.referEarn => Icons.people_outline_rounded,
        _ShortcutArt.history => Icons.history_rounded,
      };
}

enum _ShortcutArt {
  distributor,
  airtime,
  freeData,
  buyData,
  referEarn,
  history
}
