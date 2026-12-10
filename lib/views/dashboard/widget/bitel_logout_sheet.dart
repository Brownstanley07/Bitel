import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/api/services/firebase_auth_service.dart';
import '../../../base/api/services/support_push_service.dart';
import '../../../base/utils/local_storage.dart';
import '../../../routes/routes.dart';
import '../../auth/login/controller/login_controller.dart';

Future<void> showBitelLogoutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .78),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 280),
    ),
    builder: (_) => const _BitelLogoutSheet(),
  );
}

class _BitelLogoutSheet extends StatefulWidget {
  const _BitelLogoutSheet();

  @override
  State<_BitelLogoutSheet> createState() => _BitelLogoutSheetState();
}

class _BitelLogoutSheetState extends State<_BitelLogoutSheet>
    with SingleTickerProviderStateMixin {
  bool _loggingOut = false;
  AnimationController? _iconCtrl;

  void _ensureAnim() {
    if (_iconCtrl != null) return;
    _iconCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void initState() {
    super.initState();
    _ensureAnim();
  }

  @override
  void dispose() {
    _iconCtrl?.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      await SupportPushService.unregisterCurrentDevice();
    } catch (_) {
      // Signing out still takes priority when push registration is unavailable.
    }
    try {
      await FirebaseAuthService.signOut();
    } catch (_) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {
        if (mounted) {
          setState(() => _loggingOut = false);
          Get.snackbar('Log out failed', 'Please try again.');
        }
        return;
      }
    }
    await LocalStorage.clear();
    if (!mounted) return;
    Navigator.of(context).pop();
    Get.offAllNamed(Routes.onboardScreen);
  }

  @override
  Widget build(BuildContext context) {
    _ensureAnim();
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final height =
        math.min(316.0 + bottomInset, MediaQuery.sizeOf(context).height * .72);

    return Container(
      width: double.infinity,
      height: height,
      padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 22),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(37)),
        border: Border.all(color: const Color(0xFF424242), width: .7),
        boxShadow: const [
          BoxShadow(
              color: Color(0xA6000000), blurRadius: 30, offset: Offset(0, -9)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 39,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF777777),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Spacer(flex: 2),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: .75, end: 1),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutBack,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 67,
              height: 67,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFD5C9), Color(0xFFFFEBE7)],
                ),
              ),
              child: AnimatedBuilder(
                animation: _iconCtrl!,
                builder: (_, __) => CustomPaint(
                  size: const Size(67, 67),
                  painter: _LogoutLinePainter(progress: _iconCtrl!.value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Log Out',
              style: TextStyle(color: Colors.white, fontSize: 17)),
          const Spacer(),
          const Text('Are you sure you want to log out?',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 12)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 47,
            child: ElevatedButton(
              onPressed: _loggingOut ? null : _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFED2B1D),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF98251C),
                shadowColor: Colors.transparent,
                overlayColor: Colors.white.withValues(alpha: 0.1),
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: _loggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Yes, Log Out',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _loggingOut ? null : () => Navigator.of(context).pop(),
            child: const Text('No, Go Back',
                style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _LogoutLinePainter extends CustomPainter {
  const _LogoutLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF03D20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Rounded door frame with gap on the left for the arrow
    final doorPath = Path()
      ..moveTo(cx - 4, cy - 6)
      ..lineTo(cx - 4, cy - 9)
      ..quadraticBezierTo(cx - 4, cy - 13, cx, cy - 13)
      ..lineTo(cx + 8, cy - 13)
      ..quadraticBezierTo(cx + 12, cy - 13, cx + 12, cy - 9)
      ..lineTo(cx + 12, cy + 9)
      ..quadraticBezierTo(cx + 12, cy + 13, cx + 8, cy + 13)
      ..lineTo(cx, cy + 13)
      ..quadraticBezierTo(cx - 4, cy + 13, cx - 4, cy + 9)
      ..lineTo(cx - 4, cy + 6);
    canvas.drawPath(doorPath, paint);

    // Animated line-pattern arrow entering from left
    final dx = (progress - 0.5) * 4.0;
    final arrowPath = Path()
      ..moveTo(cx - 14 + dx, cy)
      ..lineTo(cx + 4 + dx, cy)
      ..moveTo(cx - 1 + dx, cy - 5)
      ..lineTo(cx + 4 + dx, cy)
      ..lineTo(cx - 1 + dx, cy + 5);
    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(_LogoutLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

Future<void> showBitelDeleteAccountSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .78),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 280),
    ),
    builder: (_) => const _BitelDeleteAccountSheet(),
  );
}

class _BitelDeleteAccountSheet extends StatefulWidget {
  const _BitelDeleteAccountSheet();

  @override
  State<_BitelDeleteAccountSheet> createState() =>
      _BitelDeleteAccountSheetState();
}

class _BitelDeleteAccountSheetState extends State<_BitelDeleteAccountSheet>
    with SingleTickerProviderStateMixin {
  bool _deleting = false;
  AnimationController? _iconCtrl;

  void _ensureAnim() {
    _iconCtrl ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void initState() {
    super.initState();
    _ensureAnim();
  }

  @override
  void dispose() {
    _iconCtrl?.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    if (_deleting) return;
    setState(() => _deleting = true);
    try {
      try {
        await SupportPushService.unregisterCurrentDevice();
      } catch (_) {}
      try {
        await Get.put(LogInController()).deleteAccountProcess();
      } catch (_) {}
      try {
        await FirebaseAuth.instance.currentUser?.delete();
      } catch (_) {
        try {
          await FirebaseAuthService.signOut();
        } catch (_) {
          await FirebaseAuth.instance.signOut();
        }
      }
      await LocalStorage.clear();
      if (!mounted) return;
      Navigator.of(context).pop();
      Get.offAllNamed(Routes.onboardScreen);
      Get.snackbar(
        'Account Deleted',
        'Your Bitel account has been permanently removed.',
        backgroundColor: const Color(0xFF1A1A1A),
        colorText: Colors.white,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        Get.snackbar(
          'Delete Account Failed',
          'Please re-authenticate and try again.',
          backgroundColor: const Color(0xFF1A1A1A),
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _ensureAnim();
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final height =
        math.min(334.0 + bottomInset, MediaQuery.sizeOf(context).height * .75);

    return Container(
      width: double.infinity,
      height: height,
      padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 22),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(37)),
        border: Border.all(color: const Color(0xFF424242), width: .7),
        boxShadow: const [
          BoxShadow(
              color: Color(0xA6000000), blurRadius: 30, offset: Offset(0, -9)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 39,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF777777),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Spacer(flex: 2),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: .75, end: 1),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutBack,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 67,
              height: 67,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFD5C9), Color(0xFFFFEBE7)],
                ),
              ),
              child: AnimatedBuilder(
                animation: _iconCtrl!,
                builder: (_, __) => CustomPaint(
                  size: const Size(67, 67),
                  painter: _DeleteTrashLinePainter(progress: _iconCtrl!.value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Delete Account',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          const Text(
            'This permanently removes your Bitel account and data.\nThis action cannot be undone.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 47,
            child: ElevatedButton(
              onPressed: _deleting ? null : _confirmDelete,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFED2B1D),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF98251C),
                shadowColor: Colors.transparent,
                overlayColor: Colors.white.withValues(alpha: 0.1),
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: _deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'Yes, Delete Account',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _deleting ? null : () => Navigator.of(context).pop(),
            child: const Text('No, Go Back',
                style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _DeleteTrashLinePainter extends CustomPainter {
  const _DeleteTrashLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF03D20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Trash bin body
    final bin = Path()
      ..moveTo(cx - 9, cy - 4)
      ..lineTo(cx - 7.5, cy + 10)
      ..quadraticBezierTo(cx - 7.2, cy + 12.5, cx - 4.5, cy + 12.5)
      ..lineTo(cx + 4.5, cy + 12.5)
      ..quadraticBezierTo(cx + 7.2, cy + 12.5, cx + 7.5, cy + 10)
      ..lineTo(cx + 9, cy - 4);
    canvas.drawPath(bin, paint);

    // Inner vertical lines
    canvas.drawLine(Offset(cx - 3.2, cy + 0.5), Offset(cx - 2.7, cy + 8), paint);
    canvas.drawLine(Offset(cx + 3.2, cy + 0.5), Offset(cx + 2.7, cy + 8), paint);

    // Animated lifting & tilting lid
    final lift = Curves.easeInOut.transform(progress);
    canvas.save();
    canvas.translate(cx + 11, cy - 7 - lift * 3.5);
    canvas.rotate(-lift * 0.22);
    canvas.translate(-(cx + 11), -(cy - 7));
    canvas.drawLine(Offset(cx - 11, cy - 7), Offset(cx + 11, cy - 7), paint);
    final handle = Path()
      ..moveTo(cx - 4, cy - 7)
      ..lineTo(cx - 3.2, cy - 11)
      ..lineTo(cx + 3.2, cy - 11)
      ..lineTo(cx + 4, cy - 7);
    canvas.drawPath(handle, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DeleteTrashLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
