import 'package:flutter/material.dart';

import '../api/services/vtuagent_service.dart';

class VtuNetworkLogo extends StatelessWidget {
  const VtuNetworkLogo({
    super.key,
    required this.network,
    this.size = 52,
    this.selected = false,
  });

  final VtuNetwork network;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isT2 = network.id == 'etisalat';
    final isAirtel = network.id == 'airtel';
    final isMtn = network.id == 'mtn';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      padding: EdgeInsets.all(isT2 ? 0 : size * .02),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isT2 ? Colors.white : Color(network.colorValue),
        border: Border.all(
          color: selected
              ? Color(network.colorValue)
              : Colors.white.withValues(alpha: .22),
          width: selected ? 2.5 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: Color(network.colorValue).withValues(alpha: .30),
                  blurRadius: 9,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: isMtn
            ? Center(
                child: Container(
                  width: size * .72,
                  height: size * .43,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: size * .035),
                    borderRadius: BorderRadius.all(
                        Radius.elliptical(size * .4, size * .24)),
                  ),
                  child: Text('MTN',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: size * .18,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          letterSpacing: -1)),
                ),
              )
            : isAirtel
                ? Padding(
                    padding: EdgeInsets.all(size * .14),
                    child: ColorFiltered(
                      colorFilter:
                          const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: .54,
                          child:
                              Image.asset(network.logoAsset, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  )
                : Image.asset(
                    network.logoAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
      ),
    );
  }
}
