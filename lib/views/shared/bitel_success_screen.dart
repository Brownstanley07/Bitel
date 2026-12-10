import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../routes/routes.dart';

class BitelSuccessScreen extends StatefulWidget {
  const BitelSuccessScreen({
    super.key,
    required this.message,
    this.destination,
    this.transactionId,
    this.paymentMethod,
    this.amount,
    this.completedAt,
    this.onContinue,
    this.actionLabel = 'Go to home',
  });

  final String message;
  final String? destination;
  final String? transactionId;
  final String? paymentMethod;
  final num? amount;
  final DateTime? completedAt;
  final VoidCallback? onContinue;
  final String actionLabel;

  @override
  State<BitelSuccessScreen> createState() => _BitelSuccessScreenState();
}

class _BitelSuccessScreenState extends State<BitelSuccessScreen>
    with SingleTickerProviderStateMixin {
  static const _yellow = Color(0xFFFFD000);
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
        _animation.value = 1;
      } else {
        _animation.forward();
      }
    });
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _continue() {
    if (widget.onContinue != null) {
      widget.onContinue!();
    } else {
      Get.offAllNamed(Routes.navigation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd-MMM-yyyy | h:mma')
        .format((widget.completedAt ?? DateTime.now()).toLocal());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _continue();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(children: [
            Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20),
                    onPressed: _continue)),
            Expanded(
                child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 88, 22, 32),
              children: [
                Center(
                    child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, _) => CustomPaint(
                      size: const Size(102, 102),
                      painter: _SuccessMarkPainter(_animation.value)),
                )),
                const SizedBox(height: 64),
                const Text('Successful',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 15),
                Text(widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 24),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1B1B1B),
                      borderRadius: BorderRadius.circular(9)),
                  child: Column(children: [
                    _row('Date & Time', date,
                        last: widget.destination == null &&
                            widget.transactionId == null &&
                            widget.paymentMethod == null &&
                            widget.amount == null),
                    if (widget.destination != null)
                      _row('Destination', widget.destination!,
                          last: widget.transactionId == null &&
                              widget.paymentMethod == null &&
                              widget.amount == null),
                    if (widget.transactionId != null)
                      _row('Transaction ID', widget.transactionId!,
                          last: widget.paymentMethod == null &&
                              widget.amount == null),
                    if (widget.paymentMethod != null)
                      _row('Payment Method', widget.paymentMethod!,
                          last: widget.amount == null),
                    if (widget.amount != null)
                      _row('Amount',
                          '₦ ${NumberFormat('#,##0.00').format(widget.amount)}',
                          last: true),
                  ]),
                ),
                const SizedBox(height: 20),
                SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _continue,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _yellow,
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder()),
                      icon: const Icon(Icons.home_outlined, size: 19),
                      label: Text(widget.actionLabel,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                    )),
              ],
            )),
          ]),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool last = false}) =>
      Column(children: [
        SizedBox(
            height: 42,
            child: Row(children: [
              Expanded(
                  flex: 2,
                  child: Text(label,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12.5))),
              const SizedBox(width: 8),
              Expanded(
                  flex: 3,
                  child: Text(value,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12.5))),
            ])),
        if (!last) const Divider(height: 1, color: Color(0xFF4A4A4A)),
      ]);
}

class _SuccessMarkPainter extends CustomPainter {
  const _SuccessMarkPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = Curves.easeOutBack.transform(progress.clamp(0, 1));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawCircle(
        center,
        42,
        Paint()
          ..color = const Color(0xFFB5B5B5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    canvas.drawCircle(center, 37, Paint()..color = const Color(0xFF71B56B));
    final badge = Path();
    for (var i = 0; i < 24; i++) {
      final angle = (i * math.pi / 12) - math.pi / 2;
      final radius = i.isEven ? 30.0 : 27.0;
      final point =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if (i == 0) {
        badge.moveTo(point.dx, point.dy);
      } else {
        badge.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(badge..close(), Paint()..color = const Color(0xFF1EAA70));
    if (progress > .54) {
      final checkProgress = ((progress - .54) / .33).clamp(0.0, 1.0);
      final check = Path()
        ..moveTo(center.dx - 17, center.dy)
        ..lineTo(center.dx - 5, center.dy + 12)
        ..lineTo(center.dx + 19, center.dy - 13);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
          metric.extractPath(0, metric.length * checkProgress),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
    }
    canvas.restore();
    final sparkle = Paint()..color = const Color(0xFFFFD000);
    canvas.drawCircle(Offset(center.dx - 49, center.dy + 22), 2.5, sparkle);
    canvas.drawCircle(Offset(center.dx + 47, center.dy - 30), 1.6,
        Paint()..color = Colors.white);
    canvas.drawCircle(Offset(center.dx + 47, center.dy + 31), 1.8,
        Paint()..color = const Color(0xFF23B46E));
  }

  @override
  bool shouldRepaint(covariant _SuccessMarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
