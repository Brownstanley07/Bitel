import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../base/api/services/user_profile_service.dart';
import '../../../../base/widgets/custom_snackbar.dart';
import '../../../../routes/routes.dart';

Future<void> showBitelCompleteProfileOverlay(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .72),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 240),
    ),
    builder: (_) => const _CompleteProfileOverlayCard(),
  );
}

class _CompleteProfileOverlayCard extends StatefulWidget {
  const _CompleteProfileOverlayCard();

  @override
  State<_CompleteProfileOverlayCard> createState() =>
      _CompleteProfileOverlayCardState();
}

class _CompleteProfileOverlayCardState
    extends State<_CompleteProfileOverlayCard> {
  static const _yellow = Color(0xFFFCD402);
  final _whatsappController = TextEditingController();
  final _referralController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _whatsappController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final user = FirebaseAuth.instance.currentUser;
    final whatsapp =
        _whatsappController.text.replaceAll(RegExp(r'[\s()-]'), '');
    if (user == null) {
      Navigator.of(context).pop();
      return;
    }
    if (!RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(whatsapp)) {
      CustomSnackBar.error('Enter a valid WhatsApp number with country code.');
      return;
    }

    setState(() => _saving = true);
    try {
      final providerName = user.displayName?.trim() ?? '';
      final emailName = user.email?.split('@').first.trim() ?? '';
      final fullName = providerName.isNotEmpty
          ? providerName
          : (emailName.isNotEmpty ? emailName : 'Bitel User');
      await UserProfileService.saveProfile(
        user: user,
        fullName: fullName,
        whatsappNumber: whatsapp,
        referralCode: _referralController.text,
      );
      if (mounted) Navigator.of(context).pop();
    } on FirebaseException catch (error) {
      CustomSnackBar.error(error.message ?? 'Could not save your profile.');
    } catch (error) {
      CustomSnackBar.error('Could not save your profile: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: BoxDecoration(
          color: const Color(0xFF141416),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF343438), width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.7),
              blurRadius: 28,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 48),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5A5A60),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  width: 66,
                  height: 66,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _yellow.withValues(alpha: .28),
                        blurRadius: 20,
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
              ),
              const SizedBox(height: 18),
              const Text(
                'One last step',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add your WhatsApp number to finish setting up your account.',
                style: TextStyle(color: Colors.white60, fontSize: 13.5),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _whatsappController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]'))
                ],
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _inputDecoration(
                  label: 'WhatsApp number',
                  hint: '+234 800 000 0000',
                  icon: Icons.phone_outlined,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _referralController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _inputDecoration(
                  label: 'Referral code (optional)',
                  icon: Icons.card_giftcard_outlined,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _yellow,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: _yellow.withValues(alpha: .55),
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.2, color: Colors.black),
                        )
                      : const Text(
                          'Continue',
                          style: TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        hintStyle: const TextStyle(color: Colors.white30),
        prefixIcon: Icon(icon, color: _yellow, size: 20),
        filled: true,
        fillColor: const Color(0xFF1E1E22),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF343438)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _yellow, width: 1.5),
        ),
      );
}

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  static const _yellow = Color(0xFFFCD402);
  final _whatsappController = TextEditingController();
  final _referralController = TextEditingController();
  bool _checkingProfile = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _guardCompletedProfile();
  }

  @override
  void dispose() {
    _whatsappController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _guardCompletedProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.offAllNamed(Routes.loginScreen);
      return;
    }

    try {
      if (await UserProfileService.getProfile(user) != null) {
        Get.offAllNamed(Routes.navigation);
        return;
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        CustomSnackBar.error(
          error.message ?? 'Could not check your profile. Please try again.',
        );
      }
    }

    if (mounted) setState(() => _checkingProfile = false);
  }

  Future<void> _save() async {
    if (_saving) return;
    final user = FirebaseAuth.instance.currentUser;
    final whatsapp =
        _whatsappController.text.replaceAll(RegExp(r'[\s()-]'), '');
    if (user == null) {
      Get.offAllNamed(Routes.loginScreen);
      return;
    }
    if (!RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(whatsapp)) {
      CustomSnackBar.error('Enter a valid WhatsApp number with country code.');
      return;
    }

    setState(() => _saving = true);
    try {
      final providerName = user.displayName?.trim() ?? '';
      final emailName = user.email?.split('@').first.trim() ?? '';
      final fullName = providerName.isNotEmpty
          ? providerName
          : (emailName.isNotEmpty ? emailName : 'Bitel User');
      await UserProfileService.saveProfile(
        user: user,
        fullName: fullName,
        whatsappNumber: whatsapp,
        referralCode: _referralController.text,
      );
      Get.offAllNamed(Routes.navigation);
    } on FirebaseException catch (error) {
      CustomSnackBar.error(error.message ?? 'Could not save your profile.');
    } catch (error) {
      CustomSnackBar.error('Could not save your profile: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _checkingProfile
          ? const Center(
              child: CircularProgressIndicator(color: _yellow),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => Get.offAllNamed(Routes.navigation),
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 82,
                        height: 82,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _yellow.withValues(alpha: .22),
                              blurRadius: 24,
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
                    ),
                    const SizedBox(height: 44),
                    const Text(
                      'One last step',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Add your WhatsApp number to finish setting up your account.',
                      style: TextStyle(color: Colors.white60, fontSize: 15),
                    ),
                    const SizedBox(height: 34),
                    _field(
                      controller: _whatsappController,
                      label: 'WhatsApp number',
                      hint: '+234 800 000 0000',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]'))
                      ],
                    ),
                    const SizedBox(height: 16),
                    _field(
                      controller: _referralController,
                      label: 'Referral code (optional)',
                      icon: Icons.card_giftcard_outlined,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _yellow,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor:
                              _yellow.withValues(alpha: .55),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28)),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5, color: Colors.black),
                              )
                            : const Text('Continue',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white60),
        hintStyle: const TextStyle(color: Colors.white30),
        prefixIcon: Icon(icon, color: _yellow),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF383838)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _yellow, width: 1.5),
        ),
      ),
    );
  }
}
