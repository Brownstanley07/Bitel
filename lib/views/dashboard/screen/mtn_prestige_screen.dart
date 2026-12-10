import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'mtn_drawer_pages.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Prestige Screen
// ─────────────────────────────────────────────────────────────────────────────
class MtnPrestigeScreen extends StatelessWidget {
  const MtnPrestigeScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);
  static const Color _bronze = Color(0xFFC59B6D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
                    children: [
                      // ── Crown Badge & Member Title ─────────────────────────
                      Center(
                        child: _CrownCircleBadge(
                          bgColor: _bronze,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: RichText(
                          text: const TextSpan(
                            text: 'You are a ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: 'Bronze Prestige',
                                style: TextStyle(
                                  color: _bronze,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(text: ' Member'),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Bronze Prestige Card ───────────────────────────────
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFD7AD6F),
                              Color(0xFFA77A43),
                              Color(0xFFC3975C),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 16, 16, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Row: Avatar, Name, Pill, Valid till
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF555555),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Brown Stanley',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2.5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFD2A368),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.15),
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _CrownGlyph(
                                                      color: Colors.black,
                                                      size: 10),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Prestige Bronze >',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Text(
                                        'Valid till 31st December 2026',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  // Spend Tooltip Bubble
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 9),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0A0A0A),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Column(
                                          children: [
                                            Text(
                                              '₦13,910',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              '(Spend ₦166,090 more to level up)',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 22),
                                        child: CustomPaint(
                                          size: const Size(12, 6),
                                          painter: _TriangleDownPainter(
                                              const Color(0xFF0A0A0A)),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  // 5-Tier Horizontal Track
                                  SizedBox(
                                    height: 46,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Bottom Beige Upgrade Strip
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 13),
                              decoration: const BoxDecoration(
                                color: Color(0xFFCBB89D),
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(16),
                                ),
                              ),
                              child: Center(
                                child: RichText(
                                  text: const TextSpan(
                                    text: 'Spend up to ',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '₦180,000',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                      TextSpan(text: ' and upgrade to '),
                                      TextSpan(
                                        text: 'Silver',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Exclusive Benefits Header ──────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'Exclusive Benefits',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // ── Two Benefit Cards ──────────────────────────────────
                      Row(
                        children: const [
                          _BenefitSquareCard(
                            icon: Icons.verified_user_outlined,
                            label: 'Priority Access',
                          ),
                          SizedBox(width: 14),
                          _BenefitSquareCard(
                            icon: Icons.phone_in_talk_outlined,
                            label: 'Talktime & Data\nrewards',
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Explore Benefits > Link ────────────────────────────
                      Center(
                        child: GestureDetector(
                          onTap: () => Get.to(
                            () => const MtnPrestigeBenefitsScreen(),
                            transition: Transition.rightToLeft,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore Benefits',
                                style: TextStyle(
                                  color: _yellow,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.chevron_right,
                                  color: _yellow, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Prestige Level Benefits Screen (Timeline of All 5 Tiers)
// ─────────────────────────────────────────────────────────────────────────────
class MtnPrestigeBenefitsScreen extends StatelessWidget {
  const MtnPrestigeBenefitsScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);
  static const Color _goldLabel = Color(0xFFC5A24D);

  @override
  Widget build(BuildContext context) {
    final tiers = [
      (
        title: 'Yello (Min. annual spend ₦1,800,000)',
        badgeColor: _yellow,
        isCurrent: false,
        textColor: _goldLabel,
        borderColor: const Color(0xFF4B3D1A),
        items: const [
          (Icons.verified_user_outlined, 'Priority Access'),
          (Icons.event_available_outlined, 'Exclusive Events'),
          (Icons.phone_in_talk_outlined, 'Talktime & Data\nrewards'),
          (Icons.support_agent_outlined, 'Dedicated\nRelationship\nOfficer'),
          (Icons.card_giftcard_outlined, 'Premium Gifts'),
          (Icons.flight_takeoff_outlined, 'Airport Lounge\nAccess'),
        ],
      ),
      (
        title: 'Platinum (Min. annual spend ₦900,000)',
        badgeColor: const Color(0xFFE0E0E0),
        isCurrent: false,
        textColor: const Color(0xFFBDBDBD),
        borderColor: Colors.white12,
        items: const [
          (Icons.verified_user_outlined, 'Priority Access'),
          (Icons.phone_in_talk_outlined, 'Talktime & Data\nrewards'),
          (Icons.support_agent_outlined, 'Dedicated\nRelationship\nOfficer'),
          (Icons.event_available_outlined, 'Exclusive Events'),
          (Icons.flight_takeoff_outlined, 'Airport Lounge\nAccess'),
        ],
      ),
      (
        title: 'Gold (Min. annual spend ₦540,000)',
        badgeColor: _yellow,
        isCurrent: false,
        textColor: _goldLabel,
        borderColor: const Color(0xFF4B3D1A),
        items: const [
          (Icons.verified_user_outlined, 'Priority Access'),
          (Icons.phone_in_talk_outlined, 'Talktime & Data\nrewards'),
          (Icons.support_agent_outlined, 'Relationship\nOfficer'),
          (Icons.flight_takeoff_outlined, 'Airport Lounge\nAccess'),
        ],
      ),
      (
        title: 'Silver (Min. annual spend ₦180,000)',
        badgeColor: const Color(0xFFD9D9D9),
        isCurrent: false,
        textColor: const Color(0xFFBDBDBD),
        borderColor: Colors.white12,
        items: const [
          (Icons.verified_user_outlined, 'Priority Access'),
          (Icons.phone_in_talk_outlined, 'Talktime & Data\nrewards'),
        ],
      ),
      (
        title: 'Bronze (Min. annual spend ₦90,000)',
        badgeColor: const Color(0xFFC59B6D),
        isCurrent: true,
        textColor: _goldLabel,
        borderColor: const Color(0xFF4B3D1A),
        items: const [
          (Icons.verified_user_outlined, 'Priority Access'),
          (Icons.phone_in_talk_outlined, 'Talktime & Data\nrewards'),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 8, 14, 96),
                    itemCount: tiers.length,
                    itemBuilder: (ctx, idx) {
                      final tier = tiers[idx];
                      final isLast = idx == tiers.length - 1;
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left Timeline Column
                            SizedBox(
                              width: 30,
                              child: Column(
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      _CrownCircleBadge(
                                        bgColor: tier.badgeColor,
                                        size: 24,
                                      ),
                                      if (tier.isCurrent)
                                    ],
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: SizedBox(
                                        width: 2,
                                        child: CustomPaint(
                                          painter: _DashedLinePainter(),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Right Tier Title + Card
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        tier.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 18),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF141414),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: tier.borderColor, width: 1),
                                      ),
                                      child: Wrap(
                                        runSpacing: 22,
                                        children: tier.items.map((item) {
                                          return SizedBox(
                                            width: (MediaQuery.of(context)
                                                        .size
                                                        .width -
                                                    84) /
                                                3,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  item.$1,
                                                  color: Colors.white,
                                                  size: 22,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  item.$2,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: tier.textColor,
                                                    fontSize: 10.8,
                                                    fontWeight: FontWeight.w500,
                                                    height: 1.25,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(growable: false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper Widgets & Painters
// ─────────────────────────────────────────────────────────────────────────────
class _TierNode extends StatelessWidget {
  const _TierNode({
    required this.label,
    required this.color,
    this.italic = false,
  });

  final String label;
  final Color color;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CrownCircleBadge(bgColor: color, size: 22),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.black,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ],
    );
  }
}

class _BenefitSquareCard extends StatelessWidget {
  const _BenefitSquareCard({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _CrownCircleBadge extends StatelessWidget {
  const _CrownCircleBadge({
    required this.bgColor,
    required this.size,
  });

  final Color bgColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
      ),
      child: Center(
        child: _CrownGlyph(
          color: Colors.black,
          size: size * 0.52,
        ),
      ),
    );
  }
}

class _CrownGlyph extends StatelessWidget {
  const _CrownGlyph({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.78),
      painter: _CrownPainter(color),
    );
  }
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.28)
      ..lineTo(size.width * 0.28, size.height * 0.56)
      ..lineTo(size.width * 0.5, 0)
      ..lineTo(size.width * 0.72, size.height * 0.56)
      ..lineTo(size.width, size.height * 0.28)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TriangleDownPainter extends CustomPainter {
  const _TriangleDownPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.6;
    const double dashHeight = 5;
    const double dashSpace = 4;
    double y = 4;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + dashHeight).clamp(0, size.height)),
        paint,
      );
      y += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoldGeometricPainter extends CustomPainter {
  const _GoldGeometricPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8C6B28).withValues(alpha: 0.30)
      ..strokeWidth = 0.8;

    final lines = [
      (Offset(0, 30), Offset(size.width * 0.32, 95)),
      (Offset(size.width * 0.14, 0), Offset(size.width * 0.45, 110)),
      (Offset(size.width * 0.32, 95), Offset(size.width * 0.05, 165)),
      (Offset(size.width * 0.62, 0), Offset(size.width * 0.92, 120)),
      (Offset(size.width, 20), Offset(size.width * 0.58, 130)),
      (Offset(size.width * 0.76, 140), Offset(size.width, 85)),
      (Offset(0, 120), Offset(size.width, 160)),
    ];

    for (final l in lines) {
      canvas.drawLine(l.$1, l.$2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
