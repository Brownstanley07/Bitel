part of 'forgot_password_screen.dart';

class ForgotPasswordMobileScreen extends StatefulWidget {
  const ForgotPasswordMobileScreen({super.key});

  @override
  State<ForgotPasswordMobileScreen> createState() => _ForgotPasswordMobileScreenState();
}

class _ForgotPasswordMobileScreenState extends State<ForgotPasswordMobileScreen> {
  // Bitel Official Design Palette & Typography Tokens (derived directly from bitel-web)
  static const Color yellowRadiant = Color(0xFFFCD402);      // Radiant Telecom Yellow (#FFD200)
  static const Color yellowLight = Color(0xFFFFFDE6);        // Yellow Tint Background (#FFFDE6)
  static const Color blueElectric = Color(0xFF0052FF);       // Cobalt Electric Blue (#0052FF)
  static const Color navyText = Color(0xFF002D8F);           // Deep Corporate Navy (#002D8F)
  static const Color darkText = Color(0xFF020B1E);           // Deep Corporate Dark Text (#020B1E)
  static const Color slateMuted = Color(0xFF64748B);         // Muted Label / Helper Text
  static const String fontFamily = 'MonaSans';

  final TextEditingController phoneController = TextEditingController();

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
              "Forgot Passcode",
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
              "Enter your registered phone number to receive a verification OTP.",
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 13.5,
                color: slateMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 36),

            // Input Container with Bitel Radiant Yellow & Cobalt Blue Border
            Container(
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
                      child: const Text(
                        "Phone Number",
                        style: TextStyle(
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
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        // Flag Representation
                        Container(
                          width: 24,
                          height: 16,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Container(color: const Color(0xFF008751))),
                              Expanded(child: Container(color: Colors.white)),
                              Expanded(child: Container(color: const Color(0xFF008751))),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "+234",
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: navyText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 1.5,
                          height: 20,
                          color: const Color(0xFFCBD5E1),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            cursorColor: blueElectric,
                            style: const TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: darkText,
                              letterSpacing: 0.5,
                            ),
                            decoration: const InputDecoration(
                              hintText: "800 000 0000",
                              hintStyle: TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 15,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                                fontWeight: FontWeight.w500,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 44),

            // Submit Button (Bitel Radiant Yellow Pill with Navy Text & Blue Border)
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
                  Get.toNamed(Routes.otpVerificationScreen);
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
                  "CONTINUE",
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
            const SizedBox(height: 28),

            // Back to Login link
            Center(
              child: GestureDetector(
                onTap: () => Get.back(),
                child: const Text(
                  "Back to Login",
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14,
                    color: blueElectric,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
