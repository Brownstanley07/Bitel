part of 'login_screen.dart';

/// Provider-only login. Email/password and recovery do not live here.
class LogInMobileScreen extends StatefulWidget {
  const LogInMobileScreen({super.key});

  @override
  State<LogInMobileScreen> createState() => _LogInMobileScreenState();
}

class _LogInMobileScreenState extends State<LogInMobileScreen> {
  static const _yellow = Color(0xFFFCD402);

  bool _googleLoading = false;
  bool _appleLoading = false;

  bool get _isAuthenticating => _googleLoading || _appleLoading;

  Future<void> _routeAfterAuthentication(UserCredential credential) async {
    final user = credential.user;
    if (user == null) {
      CustomSnackBar.error('Authentication did not return a user account.');
      return;
    }

    final profile = await UserProfileService.getProfile(user);
    // Firebase knows whether this sign-in created the account. An existing
    // account must not see the signup-only WhatsApp and referral form merely
    // because its optional Firestore profile is missing.
    final needsSignupDetails =
        credential.additionalUserInfo?.isNewUser == true && profile == null;
    await LocalStorage.save(
      isLoggedIn: true,
      isEmailVerified: user.emailVerified,
      email: user.email ?? LocalStorage.email,
      fullName: profile?['fullName']?.toString() ?? user.displayName ?? '',
      phoneNumber:
          profile?['whatsappNumber']?.toString() ?? LocalStorage.phoneNumber,
      profileUid: user.uid,
    );
    NotificationStore.addNotification(
      title: 'Welcome back to Bitel',
      message: 'You have signed in successfully. Your account is ready to use.',
      type: 'login_success',
    );

    if (!mounted) return;
    Get.offAllNamed(Routes.navigation);
  }

  Future<void> _signInWithGoogle() async {
    if (_isAuthenticating) return;
    setState(() => _googleLoading = true);

    try {
      final credential = await FirebaseAuthService.signInWithGoogle();
      if (!mounted || credential == null) return;
      await _routeAfterAuthentication(credential);
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      if (error.code != GoogleSignInExceptionCode.canceled) {
        CustomSnackBar.error(
          error.description ?? 'Google sign-in could not be completed.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        CustomSnackBar.error(error.message ?? 'Google sign-in failed.');
      }
    } catch (error, stackTrace) {
      debugPrint('Google sign-in failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) CustomSnackBar.error('Google sign-in failed.');
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _signInWithApple() async {
    if (_isAuthenticating) return;
    setState(() => _appleLoading = true);

    try {
      final credential = await FirebaseAuthService.signInWithApple();
      if (!mounted) return;
      await _routeAfterAuthentication(credential);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      if (error.code != 'web-context-canceled' &&
          error.code != 'canceled' &&
          error.code != 'popup-closed-by-user') {
        CustomSnackBar.error(error.message ?? 'Apple sign-in failed.');
      }
    } catch (error, stackTrace) {
      debugPrint('Apple sign-in failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) CustomSnackBar.error('Apple sign-in failed.');
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bitel/login_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF151515),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Color(0x99000000),
                  Color(0xFF000000),
                ],
                stops: [0, 0.48, 0.78],
              ),
            ),
          ),
          Positioned(
            right: -100,
            bottom: 60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _yellow.withValues(alpha: 0.13),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 52,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const Spacer(flex: 6),
                        Container(
                          width: 92,
                          height: 92,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _yellow.withValues(alpha: 0.25),
                                blurRadius: 32,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/logo/appLauncher.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Welcome back',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Choose an account to continue securely.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(flex: 5),
                        _ProviderButton(
                          label: 'Continue with Google',
                          isLoading: _googleLoading,
                          enabled: !_isAuthenticating,
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          leading: const _GoogleMark(),
                          onTap: _signInWithGoogle,
                        ),
                        const SizedBox(height: 14),
                        _ProviderButton(
                          label: 'Continue with Apple',
                          isLoading: _appleLoading,
                          enabled: !_isAuthenticating,
                          backgroundColor: const Color(0xFF171717),
                          foregroundColor: Colors.white,
                          borderColor: Colors.white24,
                          leading: const Icon(
                            Icons.apple,
                            color: Colors.white,
                            size: 25,
                          ),
                          onTap: _signInWithApple,
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'By continuing, you agree to our',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _LegalLink(
                              label: 'Terms of Service',
                              onTap: () => Get.to(
                                () => const MtnTermsScreen(),
                              ),
                            ),
                            const Text(
                              '  •  ',
                              style: TextStyle(color: Colors.white38),
                            ),
                            _LegalLink(
                              label: 'Privacy Policy',
                              onTap: () => Get.to(
                                () => const MtnPrivacyScreen(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.leading,
    required this.isLoading,
    required this.enabled,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.borderColor,
  });

  final String label;
  final Widget leading;
  final bool isLoading;
  final bool enabled;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled || isLoading ? 1 : 0.55,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: Material(
          color: backgroundColor,
          shape: StadiumBorder(
            side: BorderSide(color: borderColor ?? Colors.transparent),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: [
                        leading,
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: foregroundColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 39),
                      ],
                    ),
                  ),
                  if (isLoading)
                    Positioned(
                      right: 22,
                      child: SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: foregroundColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: SvgPicture.asset(
        'assets/icons/google_g.svg',
        semanticsLabel: 'Google',
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: _LogInMobileScreenState._yellow,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
