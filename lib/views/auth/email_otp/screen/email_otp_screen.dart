import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../base/api/services/firebase_auth_service.dart';
import '../../../../base/widgets/custom_snackbar.dart';

class EmailLinkSentScreen extends StatefulWidget {
  const EmailLinkSentScreen({super.key});

  @override
  State<EmailLinkSentScreen> createState() => _EmailLinkSentScreenState();
}

class _EmailLinkSentScreenState extends State<EmailLinkSentScreen> {
  static const _yellow = Color(0xFFFCD402);
  late final String _email;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    final arguments = Map<String, dynamic>.from(Get.arguments as Map? ?? {});
    _email = arguments['email'] as String? ?? '';
  }

  Future<void> _resend() async {
    if (_resending) return;
    setState(() => _resending = true);
    try {
      await FirebaseAuthService.sendEmailSignInLink(_email);
      if (mounted) {
        CustomSnackBar.success(
          title: 'Email sent',
          message: 'A new sign-in link has been sent.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        CustomSnackBar.error(error.message ?? 'Could not resend the link.');
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              right: -100,
              bottom: -100,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _yellow.withValues(alpha: .18),
                      Colors.transparent
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 34),
                  Center(
                    child: Image.asset('assets/logo/bitel_wordmark.png',
                        height: 42),
                  ),
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: _yellow.withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        color: _yellow,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Center(
                    child: Text(
                      'Check your email',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'We sent a secure sign-in link to\n$_email\n\nTap the link in that email to continue.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: TextButton(
                      onPressed: _resending ? null : _resend,
                      child: Text(
                        _resending ? 'Sending...' : 'Resend sign-in link',
                        style: const TextStyle(
                          color: _yellow,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
