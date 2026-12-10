part of 'registration_screen.dart';

class RegistrationMobileScreen extends StatefulWidget {
  const RegistrationMobileScreen({super.key});

  @override
  State<RegistrationMobileScreen> createState() =>
      _RegistrationMobileScreenState();
}

class _RegistrationMobileScreenState extends State<RegistrationMobileScreen> {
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

  final RegistrationController registrationController =
      Get.find<RegistrationController>();

  bool isAgreed = true;
  bool isInvitationExpanded = false;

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
            const SizedBox(height: 24),
            const Text(
              "Create an Account",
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
              "Join Bitel today and unlock seamless digital banking.",
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 13.5,
                color: slateMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),

            // 1. Full Name Input
            _buildInputField(
              label: "Full Name",
              controller: registrationController.fullNameController,
              hintText: "Enter your full name",
              keyboardType: TextInputType.name,
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 24),

            // 2. WhatsApp Number Input (with Nigeria +234 flag lockup)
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: yellowRadiant,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: blueElectric, width: 1.2),
                      ),
                      child: const Text(
                        "WhatsApp Number",
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: navyText,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        // Nigeria Flag Representation
                        Container(
                          width: 24,
                          height: 16,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Container(
                                      color: const Color(0xFF008751))),
                              Expanded(child: Container(color: Colors.white)),
                              Expanded(
                                  child: Container(
                                      color: const Color(0xFF008751))),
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
                            controller:
                                registrationController.phoneNumberController,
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
            const SizedBox(height: 24),

            // 3. Email Input
            _buildInputField(
              label: "Email Address",
              controller: registrationController.emailAddressController,
              hintText: "Enter your email address",
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 20),

            // 4. Have an Invitation / Referral Code (Expandable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isInvitationExpanded = !isInvitationExpanded;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: yellowLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isInvitationExpanded ? blueElectric : yellowRadiant,
                    width: isInvitationExpanded ? 2 : 1.5,
                  ),
                  boxShadow: isInvitationExpanded
                      ? const [
                          BoxShadow(
                            color: Color(0x2E0052FF),
                            blurRadius: 14,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: yellowRadiant,
                            shape: BoxShape.circle,
                            border: Border.all(color: blueElectric, width: 1.2),
                          ),
                          child: const Icon(Icons.card_giftcard,
                              color: navyText, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "Have an Invitation Code? (Optional)",
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 13.5,
                              color: navyText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          isInvitationExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: blueElectric,
                          size: 22,
                        ),
                      ],
                    ),
                    if (isInvitationExpanded) ...[
                      const SizedBox(height: 14),
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFCBD5E1), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.tag,
                                color: blueElectric, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller:
                                    registrationController.referralIdController,
                                cursorColor: blueElectric,
                                textCapitalization:
                                    TextCapitalization.characters,
                                style: const TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: darkText,
                                  letterSpacing: 1.2,
                                ),
                                decoration: const InputDecoration(
                                  hintText: "Enter Referral or Promo Code",
                                  hintStyle: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 13.5,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            if (registrationController
                                .referralIdController.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    registrationController.referralIdController
                                        .clear();
                                  });
                                },
                                child: const Icon(Icons.cancel,
                                    color: Color(0xFF94A3B8), size: 18),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),

            // NEXT Button (Bitel Radiant Yellow Pill with Navy Text & Blue Border)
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
                  if (registrationController.prepareRegistration(
                    acceptedTerms: isAgreed,
                  )) {
                    Get.toNamed(Routes.setPasscodeScreen);
                  }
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
                  "NEXT",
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
            const SizedBox(height: 22),

            // Checkbox Agreement
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isAgreed = !isAgreed;
                    });
                  },
                  child: Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(top: 2, right: 8),
                    decoration: BoxDecoration(
                      color: isAgreed ? yellowRadiant : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color:
                            isAgreed ? blueElectric : const Color(0xFF94A3B8),
                        width: 1.8,
                      ),
                    ),
                    child: isAgreed
                        ? const Icon(Icons.check, size: 15, color: navyText)
                        : null,
                  ),
                ),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      text: "I have read, understood and agreed to the ",
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12,
                        color: Color(0xFF475569),
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: "Terms & Conditions",
                          style: TextStyle(
                            fontFamily: fontFamily,
                            color: blueElectric,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(text: " and "),
                        TextSpan(
                          text: "Privacy Policy",
                          style: TextStyle(
                            fontFamily: fontFamily,
                            color: blueElectric,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(text: "."),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    required IconData prefixIcon,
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
                  fontWeight: FontWeight.w800,
                  color: navyText,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(prefixIcon, color: blueElectric, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    cursorColor: blueElectric,
                    style: const TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: const TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 14.5,
                        color: Color(0xFF94A3B8),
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
    );
  }
}
