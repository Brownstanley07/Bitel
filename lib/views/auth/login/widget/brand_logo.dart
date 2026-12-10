import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/api/services/basic_services.dart';
import 'package:ibanking/base/utils/basic_import.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo(
      {super.key,
      this.isDarkLogo = false,
      this.scale,
      this.edgeInsets,
      this.height});
  final bool isDarkLogo;
  final EdgeInsets? edgeInsets;
  final double? scale;
  final double? height;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final remoteLogo = BasicServices.appBasicLogoWhite.value.trim();
      final validRemoteLogo =
          remoteLogo.startsWith('https://') || remoteLogo.startsWith('http://');
      return SizedBox(
        width: MediaQuery.of(context).size.width * 0.46,
        child: Container(
          margin:
              edgeInsets ?? EdgeInsets.only(bottom: Dimensions.verticalSize),
          alignment: Alignment.centerLeft,
          child: validRemoteLogo
              ? Image.network(remoteLogo,
                  scale: scale ?? 1,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _localLogo())
              : _localLogo(),
        ),
      );
    });
  }

  Widget _localLogo() => Image.asset(
        'assets/logo/basicLogo.png',
        scale: scale ?? 1,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text(
          'Bitel',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
      );
}
