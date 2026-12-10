import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/routes.dart';
import '../../dashboard/screen/mtn_drawer_pages.dart';
import '../../dashboard/screen/mtn_help_screen.dart';
import '../../dashboard/widget/bitel_network_picker.dart';

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Center shortcut popover.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class MtnCenterMenuOverlay extends StatelessWidget {
  final VoidCallback onClose;

  const MtnCenterMenuOverlay({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final panelWidth = (screenSize.width - 32).clamp(0.0, 320.0);
    void openNetworkPicker(BitelNetworkAction action) {
      onClose();
      Future.microtask(() {
        final root = Get.context;
        if (root != null) showBitelNetworkPicker(root, action);
      });
    }

    final List<_QuickMenuTile> items = [
      _QuickMenuTile(
        label: 'Offers',
        bg: const Color(0xFFF9CF90),
        icon: Icons.card_giftcard_outlined,
        onTap: () {
          onClose();
          Get.to(() => const MtnOfferScreen(),
              transition: Transition.rightToLeft);
        },
      ),
      _QuickMenuTile(
        label: 'Buy\nAirtime',
        bg: const Color(0xFFF8E789),
        icon: Icons.currency_exchange_outlined,
        customIcon: const _AirtimeNairaIcon(),
        onTap: () => openNetworkPicker(BitelNetworkAction.airtime),
      ),
      _QuickMenuTile(
        label: 'Buy\nData',
        bg: const Color(0xFFC96D38),
        icon: Icons.shopping_bag_outlined,
        iconColor: Colors.white,
        customIcon: const _DataBagIcon(),
        onTap: () => openNetworkPicker(BitelNetworkAction.data),
      ),
      _QuickMenuTile(
        label: 'Share',
        bg: const Color(0xFFC985A5),
        icon: Icons.outbox_outlined,
        customIcon: const _ShareBoltIcon(),
        onTap: () {
          onClose();
          Get.snackbar('Share', 'Coming soon');
        },
      ),
      _QuickMenuTile(
        label: 'Borrow\nAirtime',
        bg: const Color(0xFFF8D094),
        icon: Icons.input_rounded,
        customIcon: const _BorrowArrowIcon(),
        onTap: () {
          onClose();
          Get.toNamed(Routes.airtimeScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Borrow\nData',
        bg: const Color(0xFFF6D2BC),
        icon: Icons.input_rounded,
        customIcon: const _BorrowArrowIcon(),
        onTap: () {
          onClose();
          Get.toNamed(Routes.dataScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Deposit',
        bg: const Color(0xFFD1FAE5),
        icon: Icons.add_card_outlined,
        onTap: () {
          onClose();
          Get.toNamed(Routes.addMoneyScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Withdraw',
        bg: const Color(0xFFDBEAFE),
        icon: Icons.account_balance_outlined,
        onTap: () {
          onClose();
          Get.toNamed(Routes.moneyOutScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Liquidate\nDeposit',
        bg: const Color(0xFFFDE68A),
        icon: Icons.savings_outlined,
        onTap: () {
          onClose();
          Get.toNamed(Routes.moneyOutScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Transaction\nHistory',
        bg: const Color(0xFFBEE8EC),
        icon: Icons.notes_outlined,
        customIcon: const _TxHistoryIcon(),
        onTap: () {
          onClose();
          Get.toNamed(Routes.transactionHistoryScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Payment\nHistory',
        bg: const Color(0xFFF6D2BC),
        icon: Icons.receipt_long_outlined,
        customIcon: const _UsageHistoryIcon(),
        onTap: () {
          onClose();
          Get.toNamed(Routes.transactionHistoryScreen);
        },
      ),
      _QuickMenuTile(
        label: 'Contact\nUs',
        bg: const Color(0xFFD4CACA),
        icon: Icons.phone_in_talk_outlined,
        onTap: () {
          onClose();
          Get.to(() => const MtnContactUsScreen());
        },
      ),
    ];

    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: Colors.black.withValues(alpha: 0.62),
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: screenSize.height < 760 ? 72 : 142,
                  left: 16,
                  right: 16,
                ),
                child: GestureDetector(
                  onTap: () {}, // Prevent tap-through
                  child: SizedBox(
                    width: panelWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Dark Rounded Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1C1C1E),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.55),
                                blurRadius: 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: screenSize.height * 0.68,
                            ),
                            child: GridView.builder(
                              shrinkWrap: true,
                              itemCount: items.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 7,
                                crossAxisSpacing: 2,
                                childAspectRatio: 1.08,
                              ),
                              itemBuilder: (ctx, i) {
                                final item = items[i];
                                return GestureDetector(
                                  onTap: item.onTap,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: item.bg,
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: item.customIcon ??
                                            Icon(
                                              item.icon,
                                              color: item.iconColor,
                                              size: 25,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.label,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          height: 1.18,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Downward Triangle Pointer
                        CustomPaint(
                          size: const Size(28, 14),
                          painter: _DownTrianglePainter(
                            color: const Color(0xFF1C1C1E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickMenuTile {
  final String label;
  final Color bg;
  final IconData icon;
  final Widget? customIcon;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickMenuTile({
    required this.label,
    required this.bg,
    required this.icon,
    this.customIcon,
    this.iconColor = Colors.black,
    required this.onTap,
  });
}

class _DownTrianglePainter extends CustomPainter {
  final Color color;
  const _DownTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_DownTrianglePainter oldDelegate) => false;
}

class _AirtimeNairaIcon extends StatelessWidget {
  const _AirtimeNairaIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(26, 26),
          painter: _AirtimeNairaPainter(),
        ),
      );
}

class _AirtimeNairaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final rect = Rect.fromLTWH(2.5, 2.5, size.width - 5, size.height - 5);
    canvas.drawArc(rect, 3.4, 2.5, false, p);
    canvas.drawArc(rect, 0.25, 2.5, false, p);

    // Top-right arrowhead
    canvas.drawPath(
      Path()
        ..moveTo(size.width - 6, 3.5)
        ..lineTo(size.width - 3.5, 7)
        ..lineTo(size.width - 7.5, 7.5),
      p,
    );
    // Bottom-left arrowhead
    canvas.drawPath(
      Path()
        ..moveTo(6, size.height - 3.5)
        ..lineTo(3.5, size.height - 7)
        ..lineTo(7.5, size.height - 7.5),
      p,
    );

    final tp = TextPainter(
      text: const TextSpan(
        text: '₦',
        style: TextStyle(
          color: Colors.black,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DataBagIcon extends StatelessWidget {
  const _DataBagIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(24, 24),
          painter: _DataBagPainter(),
        ),
      );
}

class _DataBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Tied top + rounded pouch body
    final pouch = Path()
      ..moveTo(9, 4)
      ..lineTo(15, 4)
      ..lineTo(13.5, 7)
      ..lineTo(16.5, 7)
      ..quadraticBezierTo(19, 7, 19, 10)
      ..lineTo(19, 18.5)
      ..quadraticBezierTo(19, 21, 16.5, 21)
      ..lineTo(7.5, 21)
      ..quadraticBezierTo(5, 21, 5, 18.5)
      ..lineTo(5, 10)
      ..quadraticBezierTo(5, 7, 7.5, 7)
      ..lineTo(10.5, 7)
      ..close();
    canvas.drawPath(pouch, p);

    final tp = TextPainter(
      text: const TextSpan(
        text: '%',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, 9.5));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShareBoltIcon extends StatelessWidget {
  const _ShareBoltIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(24, 24),
          painter: _ShareBoltPainter(),
        ),
      );
}

class _ShareBoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Phone outline with right gap for arrow
    final phone = Path()
      ..moveTo(15, 9)
      ..lineTo(15, 6)
      ..quadraticBezierTo(15, 4, 13, 4)
      ..lineTo(6, 4)
      ..quadraticBezierTo(4, 4, 4, 6)
      ..lineTo(4, 18)
      ..quadraticBezierTo(4, 20, 6, 20)
      ..lineTo(13, 20)
      ..quadraticBezierTo(15, 20, 15, 18)
      ..lineTo(15, 15);
    canvas.drawPath(phone, p);

    // Lightning bolt inside
    canvas.drawPath(
      Path()
        ..moveTo(10.5, 7.5)
        ..lineTo(8, 12)
        ..lineTo(10.5, 12)
        ..lineTo(8.5, 16.5),
      p,
    );

    // Arrow exiting right
    canvas.drawPath(
      Path()
        ..moveTo(13.5, 12)
        ..lineTo(20.5, 12)
        ..moveTo(18, 9.5)
        ..lineTo(20.5, 12)
        ..lineTo(18, 14.5),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BorrowArrowIcon extends StatelessWidget {
  const _BorrowArrowIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(24, 24),
          painter: _BorrowArrowPainter(),
        ),
      );
}

class _BorrowArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5.5, 4, 13, 16),
        const Radius.circular(3),
      ),
      p,
    );

    canvas.drawPath(
      Path()
        ..moveTo(15, 12)
        ..lineTo(9, 12)
        ..moveTo(11.5, 9.5)
        ..lineTo(9, 12)
        ..lineTo(11.5, 14.5),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UsageHistoryIcon extends StatelessWidget {
  const _UsageHistoryIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(24, 24),
          painter: _UsageHistoryPainter(),
        ),
      );
}

class _UsageHistoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Document outline with gap for clock at bottom-right
    final doc = Path()
      ..moveTo(14.5, 17.5)
      ..lineTo(6.5, 17.5)
      ..quadraticBezierTo(4.5, 17.5, 4.5, 15.5)
      ..lineTo(4.5, 6)
      ..quadraticBezierTo(4.5, 4, 6.5, 4)
      ..lineTo(16, 4)
      ..quadraticBezierTo(18, 4, 18, 6)
      ..lineTo(18, 12.5);
    canvas.drawPath(doc, p);

    // 3 lines inside document
    canvas.drawLine(const Offset(7.5, 8), const Offset(15, 8), p);
    canvas.drawLine(const Offset(7.5, 11), const Offset(15, 11), p);
    canvas.drawLine(const Offset(7.5, 14), const Offset(11.5, 14), p);

    // Small clock badge at bottom-right
    const center = Offset(17.5, 17.5);
    canvas.drawCircle(center, 3.8, p);
    canvas.drawPath(
      Path()
        ..moveTo(17.5, 15.8)
        ..lineTo(17.5, 17.5)
        ..lineTo(18.8, 18.2),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TxHistoryIcon extends StatelessWidget {
  const _TxHistoryIcon();
  @override
  Widget build(BuildContext context) => Center(
        child: CustomPaint(
          size: const Size(24, 24),
          painter: _TxHistoryPainter(),
        ),
      );
}

class _TxHistoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4.5, 4.5, 15, 15),
        const Radius.circular(3.5),
      ),
      p,
    );
    canvas.drawLine(const Offset(8, 9), const Offset(16, 9), p);
    canvas.drawLine(const Offset(8, 12.5), const Offset(16, 12.5), p);
    canvas.drawLine(const Offset(8, 16), const Offset(12.5, 16), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
