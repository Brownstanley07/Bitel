part of 'otp_verification_screen.dart';

class OtpVerificationMobileScreen extends StatefulWidget {
  const OtpVerificationMobileScreen({super.key});

  @override
  State<OtpVerificationMobileScreen> createState() => _OtpVerificationMobileScreenState();
}

class _OtpVerificationMobileScreenState extends State<OtpVerificationMobileScreen> {
  // Bitel Official Design Palette & Typography Tokens (derived directly from bitel-web)
  static const Color yellowRadiant = Color(0xFFFCD402);      // Radiant Telecom Yellow (#FFD200)
  static const Color yellowLight = Color(0xFFFFFDE6);        // Yellow Tint Background (#FFFDE6)
  static const Color blueElectric = Color(0xFF0052FF);       // Cobalt Electric Blue (#0052FF)
  static const Color navyText = Color(0xFF002D8F);           // Deep Corporate Navy (#002D8F)
  static const Color darkText = Color(0xFF020B1E);           // Deep Corporate Dark Text (#020B1E)
  static const Color slateMuted = Color(0xFF64748B);         // Muted Label / Helper Text
  static const String fontFamily = 'MonaSans';

  String otpCode = "";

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
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 28),
                  const Text(
                    "Verify Phone Number",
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
                    "Enter the verification code sent to your registered phone number.",
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13.5,
                      color: slateMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Information Card with Bitel Radiant Yellow & Cobalt Blue Border
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: yellowLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: yellowRadiant, width: 1.8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Fill in the box below with the OTP",
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: navyText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              RichText(
                                text: const TextSpan(
                                  text: "Please check the OTP that has been sent to your phone number\n",
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 12.5,
                                    color: Color(0xFF475569),
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "+234 903 434 9041.",
                                      style: TextStyle(
                                        fontFamily: fontFamily,
                                        color: blueElectric,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Phone with Radiant Yellow OTP badge
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: blueElectric, width: 1.5),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.smartphone, size: 28, color: navyText),
                              Positioned(
                                top: 5,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: yellowRadiant,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: blueElectric, width: 1),
                                  ),
                                  child: const Text(
                                    "OTP",
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 8.5,
                                      color: navyText,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Box container for OTP inputs with Bitel Signboard border & shadow
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Enter 6-digit Code",
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: navyText,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            final hasDigit = index < otpCode.length;
                            final isCurrent = index == otpCode.length;
                            return Container(
                              width: 44,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isCurrent
                                      ? blueElectric // Cobalt Blue Active Border
                                      : const Color(0xFFCBD5E1),
                                  width: isCurrent ? 2 : 1,
                                ),
                                boxShadow: isCurrent
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x2E0052FF),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        )
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: hasDigit
                                    ? Text(
                                        otpCode[index],
                                        style: const TextStyle(
                                          fontFamily: fontFamily,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: navyText,
                                        ),
                                      )
                                    : (isCurrent
                                        ? Container(
                                            width: 2,
                                            height: 22,
                                            color: blueElectric,
                                          )
                                        : null),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Text(
                              "Didn't receive the OTP? Resend ",
                              style: TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 13,
                                color: slateMuted,
                              ),
                            ),
                            const Text(
                              "(58s)",
                              style: TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 13,
                                color: blueElectric,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Keypad
            MtnNumericKeypad(
              showSecurityBanner: false,
              onDigitTap: (digit) {
                if (otpCode.length < 6) {
                  setState(() {
                    otpCode += digit;
                  });
                  if (otpCode.length == 6) {
                    // Navigate to Reset Password Screen
                    Get.toNamed(Routes.resetPasswordScreen);
                  }
                }
              },
              onBackspace: () {
                if (otpCode.isNotEmpty) {
                  setState(() {
                    otpCode = otpCode.substring(0, otpCode.length - 1);
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
