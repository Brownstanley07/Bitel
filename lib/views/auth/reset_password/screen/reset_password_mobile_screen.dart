part of 'reset_password_screen.dart';

class ResetPasswordMobileScreen extends StatefulWidget {
  const ResetPasswordMobileScreen({super.key});

  @override
  State<ResetPasswordMobileScreen> createState() => _ResetPasswordMobileScreenState();
}

class _ResetPasswordMobileScreenState extends State<ResetPasswordMobileScreen> {
  // Bitel Official Design Palette & Typography Tokens (derived directly from bitel-web)
  static const Color yellowRadiant = Color(0xFFFCD402);      // Radiant Telecom Yellow (#FFD200)
  static const Color yellowLight = Color(0xFFFFFDE6);        // Yellow Tint Background (#FFFDE6)
  static const Color blueElectric = Color(0xFF0052FF);       // Cobalt Electric Blue (#0052FF)
  static const Color navyText = Color(0xFF002D8F);           // Deep Corporate Navy (#002D8F)
  static const Color darkText = Color(0xFF020B1E);           // Deep Corporate Dark Text (#020B1E)
  static const Color slateMuted = Color(0xFF64748B);         // Muted Label / Helper Text
  static const String fontFamily = 'MonaSans';

  final TextEditingController newPasscodeController = TextEditingController();
  final TextEditingController confirmPasscodeController = TextEditingController();
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: darkText, size: 20),
          onPressed: () => Get.back(),
        ),
        actions: const [],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 28),
            const Text(
              "Reset Passcode",
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: darkText,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Set your new 6-digit numeric passcode to regain access to your account.",
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 13.5,
                color: slateMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 36),

            // New Passcode Field
            _buildPasscodeField(
              label: "New 6-Digit Passcode",
              controller: newPasscodeController,
              obscure: obscureNew,
              onToggle: () {
                setState(() {
                  obscureNew = !obscureNew;
                });
              },
            ),
            const SizedBox(height: 20),

            // Confirm Passcode Field
            _buildPasscodeField(
              label: "Confirm 6-Digit Passcode",
              controller: confirmPasscodeController,
              obscure: obscureConfirm,
              onToggle: () {
                setState(() {
                  obscureConfirm = !obscureConfirm;
                });
              },
            ),
            const SizedBox(height: 44),

            // Reset Passcode Button
            Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(27),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x330052FF),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Color(0x59FFD200),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Get.offAllNamed(Routes.loginScreen);
                  Get.snackbar(
                    'Passcode Reset Successful',
                    'Your login passcode has been updated. Please log in with your new passcode.',
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: yellowRadiant,
                    colorText: navyText,
                    margin: const EdgeInsets.all(16),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellowRadiant,
                  elevation: 0,
                  side: const BorderSide(color: blueElectric, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
                child: const Text(
                  "RESET PASSCODE",
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: navyText,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasscodeField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: yellowLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: blueElectric, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E0052FF),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x59FFD200),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 14,
            top: -11,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: yellowRadiant,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: blueElectric, width: 1.2),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 11.5,
                  color: navyText,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    obscureText: obscure,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    cursorColor: blueElectric,
                    style: const TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                      letterSpacing: 4,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      counterText: "",
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onToggle,
                  child: Icon(
                    obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: blueElectric,
                    size: 22,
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
