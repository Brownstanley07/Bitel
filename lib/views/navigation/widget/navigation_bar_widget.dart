import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/navigation_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Curved Bottom Navigation Bar with 4-Grid Center FAB (Screenshots 11-14)
// ─────────────────────────────────────────────────────────────────────────────
class NavigationBarWidget extends StatelessWidget {
  const NavigationBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NavigationController>();
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: 108 + bottomPad,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // ── Curved Bar Background ─────────────────────────────────────────
          CustomPaint(
            size: Size(double.infinity, 70 + bottomPad),
            painter: _CurvedNotchPainter(),
            child: Container(
              height: 70 + bottomPad,
              padding: EdgeInsets.only(bottom: bottomPad),
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Home
                    _buildNavItem(
                      label: 'Home',
                      icon: Icons.home_rounded,
                      isSelected: controller.selectedIndex.value == 0,
                      onTap: () => controller.changePage(0),
                    ),
                    // Activity
                    _buildNavItem(
                      label: 'Activity',
                      icon: Icons.history_rounded,
                      isSelected: controller.selectedIndex.value == 1,
                      onTap: () => controller.changePage(1),
                    ),

                    // Center spacing for the notched FAB
                    const SizedBox(width: 64),

                    // Help
                    _buildNavItem(
                      label: 'Help',
                      icon: Icons.help_outline_rounded,
                      isSelected: controller.selectedIndex.value == 2,
                      onTap: () => controller.changePage(2),
                    ),
                    // More
                    _buildNavItem(
                      label: 'More',
                      icon: Icons.more_horiz_rounded,
                      isSelected: controller.selectedIndex.value == 3,
                      onTap: () => controller.changePage(3),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Elevated Yellow 4-Grid Center Button ──────────────────────────
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: () => controller.toggleCenterMenu(),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Refined ambient glow + deep shadow
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.65),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                        BoxShadow(
                          color:
                              const Color(0xFFFCD402).withValues(alpha: 0.50),
                          blurRadius: 22,
                          spreadRadius: 4,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),

                  // Yellow circular FAB
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFCD402),
                    ),
                    child: Center(
                      // 2x2 grid of black squares
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _gridSquare(),
                              const SizedBox(width: 3.5),
                              _gridSquare(),
                            ],
                          ),
                          const SizedBox(height: 3.5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _gridSquare(),
                              const SizedBox(width: 3.5),
                              _gridSquare(),
                            ],
                          ),
                        ],
                      ),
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

  Widget _gridSquare() {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }

  Widget _buildNavItem({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final activeColor = const Color(0xFFFCD402);
    final inactiveColor = Colors.white.withValues(alpha: 0.55);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Painter for Smooth Curved Center Notch
// ─────────────────────────────────────────────────────────────────────────────
class _CurvedNotchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF18181B), Color(0xFF0A0A0C)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path();
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;

    path.moveTo(0, 0);
    // Left straight line to notch curve
    path.lineTo(cx - 52, 0);

    // Smooth bezier curve down and around the center button
    path.cubicTo(
      cx - 36,
      0,
      cx - 36,
      32,
      cx,
      32,
    );
    path.cubicTo(
      cx + 36,
      32,
      cx + 36,
      0,
      cx + 52,
      0,
    );

    // Right straight line to top right
    path.lineTo(w, 0);
    // Down to bottom right
    path.lineTo(w, h);
    // Across to bottom left
    path.lineTo(0, h);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(_CurvedNotchPainter oldDelegate) => false;
}
