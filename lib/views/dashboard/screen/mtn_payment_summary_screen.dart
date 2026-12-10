import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'mtn_drawer_pages.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Payment Summary Screen (100% Exact Replication)
// ─────────────────────────────────────────────────────────────────────────────
class MtnPaymentSummaryScreen extends StatelessWidget {
  const MtnPaymentSummaryScreen({
    super.key,
    required this.amount,
    this.discount = 0.0,
    this.purpose = 'Deposit',
  });

  final double amount;
  final double discount;
  final String purpose;

  static const Color _yellow = Color(0xFFFCD402);
  static const Color _surface = Color(0xFF171717);
  static const Color _surfaceRaised = Color(0xFF222222);
  static const Color _muted = Color(0xFF9A9992);

  String _formatNaira(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];
    final buf = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final revIdx = intPart.length - i;
      buf.write(intPart[i]);
      if (revIdx > 1 && revIdx % 3 == 1) {
        buf.write(',');
      }
    }
    return '₦ $buf.$decPart';
  }

  void _onSelectMethod(String method) {
    Get.snackbar(
      method,
      '$purpose of ${_formatNaira((amount - discount).clamp(0, double.infinity))} initiated via $method',
      backgroundColor: const Color(0xFF1E1E1E),
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal = (amount - discount).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── App Bar ──────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 6, 16, 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D0D0D),
                    border:
                        Border(bottom: BorderSide(color: Color(0xFF242424))),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Payment Summary',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _yellow,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    children: [
                      // ── Purchase Details Divider ───────────────────────────
                      _sectionDivider('Purchase Details'),
                      const SizedBox(height: 14),

                      // ── Purchase Details Card with Overlapping Arcs ────────
                      Container(
                        height: 96,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [_surfaceRaised, _surface],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0x35FCD402),
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _SummaryArcsPainter(),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Amount to Pay',
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _formatNaira(grandTotal),
                                      style: const TextStyle(
                                        color: _yellow,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Purchase Summary Divider ───────────────────────────
                      _sectionDivider('Purchase Summary'),
                      const SizedBox(height: 14),

                      // ── Purchase Summary Card ──────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0x22FFFFFF)),
                        ),
                        child: Column(
                          children: [
                            _summaryRow('Sub-total', _formatNaira(amount)),
                            _rowDivider(),
                            _summaryRow('Discount', _formatNaira(discount)),
                            _rowDivider(),
                            _summaryRow(
                              'Grand Total',
                              _formatNaira(grandTotal),
                              valueColor: _yellow,
                              isBold: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // ── Purchase Methods Divider ───────────────────────────
                      _sectionDivider('Purchase Methods'),
                      const SizedBox(height: 14),

                      _methodTile(
                        icon: Icons.swap_horiz_rounded,
                        label: 'Pay With Bank Transfer',
                        onTap: () => _onSelectMethod('Bank Transfer'),
                      ),
                      const SizedBox(height: 14),
                      _methodTile(
                        icon: Icons.credit_card_outlined,
                        label: 'Pay With Card',
                        onTap: () => _onSelectMethod('Card'),
                      ),
                      const SizedBox(height: 14),
                      _methodTile(
                        icon: Icons.tag_rounded,
                        label: 'Pay With USSD',
                        onTap: () => _onSelectMethod('USSD'),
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

  Widget _sectionDivider(String title) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0x35FCD402),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color valueColor = Colors.white,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isBold ? Colors.white : const Color(0xFFDCDCDC),
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: isBold ? 15.5 : 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowDivider() {
    return Container(
      height: 1,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }

  Widget _methodTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF242424), Color(0xFF151515)]),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0x25FFFFFF)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x55000000), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0x1AFCD402),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0x35FCD402)),
              ),
              child: Icon(icon, color: _yellow, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: const Color(0xFFF4F2E8),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Color(0xFF8B897F), size: 15),
          ],
        ),
      ),
    );
  }
}

class _SummaryArcsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final greenPaint = Paint()
      ..color = const Color(0xFF3E8E63).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final yellowPaint = Paint()
      ..color = const Color(0xFFFCD402).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final whitePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.10),
      46,
      greenPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.88),
      34,
      yellowPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.77, size.height * 0.98),
      8,
      whitePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
