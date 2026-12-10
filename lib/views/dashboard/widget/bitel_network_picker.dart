import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/api/services/free_data_bonus_service.dart';
import '../../../base/api/services/vtuagent_service.dart';
import '../../../base/widgets/vtu_network_logo.dart';
import '../../../routes/routes.dart';
import '../../subscription/screen/mtn_services_screens.dart';

enum BitelNetworkAction { airtime, data, freeData }

Future<void> showBitelNetworkPicker(
  BuildContext context,
  BitelNetworkAction action,
) async {
  final network = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .78),
    isScrollControlled: true,
    builder: (sheetContext) => Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        border: Border.all(color: const Color(0xFF424242), width: .7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(37)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xA6000000),
            blurRadius: 30,
            offset: Offset(0, -9),
          ),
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
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              action == BitelNetworkAction.airtime
                  ? 'Choose airtime network'
                  : 'Choose data network',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF28282C),
                  width: 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: VtuAgentService.supportedNetworks
                    .map(
                      (item) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 7,
                        ),
                        leading: VtuNetworkLogo(network: item, size: 48),
                        title: Text(
                          item.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(item.id),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (network == null || !context.mounted) return;
  switch (action) {
    case BitelNetworkAction.airtime:
      Get.toNamed(Routes.airtimeScreen, arguments: {'network': network});
      return;
    case BitelNetworkAction.data:
      Get.toNamed(Routes.dataScreen, arguments: {'network': network});
      return;
    case BitelNetworkAction.freeData:
      try {
        if (await FreeDataBonusService.remainingMegabytes() <= 0) {
          await FreeDataBonusService.notifyNotEligible();
          return;
        }
        if (context.mounted) {
          Get.to(() => const MtnDataScreen(redeemFreeData: true),
              arguments: {'network': network});
        }
      } catch (error) {
        Get.snackbar('Free data bonus',
            error.toString().replaceFirst('Bad state: ', ''));
      }
  }
}
