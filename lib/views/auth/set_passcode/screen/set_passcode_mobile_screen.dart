part of 'set_passcode_screen.dart';

class SetPasscodeMobileScreen extends StatefulWidget {
  const SetPasscodeMobileScreen({super.key});

  @override
  State<SetPasscodeMobileScreen> createState() =>
      _SetPasscodeMobileScreenState();
}

class _SetPasscodeMobileScreenState extends State<SetPasscodeMobileScreen> {
  // Bitel Official Design Palette & Typography Tokens (derived directly from bitel-web)
  static const Color yellowRadiant =
      Color(0xFFFCD402); // Radiant Telecom Yellow (#FFD200)
  static const Color yellowLight =
      Color(0xFFFFFDE6); // Yellow Tint Background (#FFFDE6)
  static const Color blueElectric =
      Color(0xFF0052FF); // Cobalt Electric Blue (#0052FF)
  static const Color navyText =
      Color(0xFF002D8F); // Deep Corporate Navy (#002D8F)
  static const Color darkText =
      Color(0xFF020B1E); // Deep Corporate Dark Text (#020B1E)
  static const Color slateMuted =
      Color(0xFF64748B); // Muted Label / Helper Text
  static const String fontFamily = 'MonaSans';

  String passcode = "";
  bool isSubmitting = false;
  final RegistrationController registrationController =
      Get.find<RegistrationController>();

  @override
  Widget build(BuildContext context) {
    final isComplete = passcode.length == 6;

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
                  const SizedBox(height: 20),
                  // Lock / Security Icon in Radiant Yellow Disc
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: yellowRadiant,
                        shape: BoxShape.circle,
                        border: Border.all(color: blueElectric, width: 2.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x330052FF),
                            blurRadius: 14,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 38,
                          color: navyText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      "Set Login Passcode",
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: darkText,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      "Create a 6-digit numeric passcode to secure your Bitel account.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 13.5,
                        color: slateMuted,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 6-digit passcode display cells
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 22),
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
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            final hasDigit = index < passcode.length;
                            final isCurrent = index == passcode.length;
                            return Container(
                              width: 44,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isCurrent
                                      ? blueElectric
                                      : (hasDigit
                                          ? yellowRadiant
                                          : const Color(0xFFCBD5E1)),
                                  width: isCurrent || hasDigit ? 2 : 1.2,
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
                                    ? Container(
                                        width: 14,
                                        height: 14,
                                        decoration: const BoxDecoration(
                                          color: blueElectric,
                                          shape: BoxShape.circle,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Confirm Passcode Button
                  Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(27),
                      boxShadow: isComplete
                          ? const [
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
                            ]
                          : null,
                    ),
                    child: ElevatedButton(
                      onPressed: isComplete && !isSubmitting
                          ? () async {
                              setState(() => isSubmitting = true);
                              await registrationController
                                  .completeRegistration(passcode);
                              if (mounted) {
                                setState(() => isSubmitting = false);
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isComplete
                            ? yellowRadiant
                            : const Color(0xFFFFF9B3),
                        disabledBackgroundColor: const Color(0xFFFFF9B3),
                        elevation: 0,
                        side: BorderSide(
                          color: isComplete
                              ? blueElectric
                              : const Color(0xFFCBD5E1),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      child: Text(
                        isSubmitting ? "CREATING ACCOUNT..." : "CREATE ACCOUNT",
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color:
                              isComplete ? navyText : const Color(0xFF94A3B8),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Custom Secure Numeric Keypad
            MtnNumericKeypad(
              showSecurityBanner: true,
              onDigitTap: (digit) {
                if (passcode.length < 6) {
                  setState(() {
                    passcode += digit;
                  });
                }
              },
              onBackspace: () {
                if (passcode.isNotEmpty) {
                  setState(() {
                    passcode = passcode.substring(0, passcode.length - 1);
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
