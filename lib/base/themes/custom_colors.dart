part of 'token.dart';

class CustomColor {
  // Bitel Corporate Signboard Theme (from bitel-web)
  static const Color bitelYellow = Color(0xFFFCD402); // Radiant Telecom Yellow
  static const Color bitelYellowWarm =
      Color(0xFFFFC000); // Warm Golden Yellow Pill
  static const Color bitelYellowLight = Color(0xFFFFFDE6); // Warm Yellow Tint
  static const Color bitelBlue = Color(0xFF0052FF); // Cobalt Electric Blue
  static const Color bitelBlueDark = Color(0xFF002D8F); // Deep Corporate Navy
  static const Color bitelNavy = Color(0xFF020B1E); // Deep Navy Dark Text

  // Light Color with Dark App Background for Preview
  static Color primary = const Color(0xFFFCD402);
  static Color secondary = const Color(0xFF0052FF);
  static Color tertiary = const Color(0xFFFFFDE6);
  static Color background = const Color(0xFF0A0F1D); // Deep Dark App Background
  static Color typography = const Color(0xFFFFFFFF); // White Typography
  static Color disableColor = HexColor('#BCBCBC');

  //Dark Color
  static Color primaryDark = const Color(0xFFFCD402);
  static Color secondaryDark = const Color(0xFF0052FF);
  static Color tertiaryDark = const Color(0xFF141927);

  static Color backgroundDark = const Color(0xFF0A0F1D);
  static Color typographyDark = HexColor('#FFFFFF');

  // Status Color
  static Color ongoing = HexColor('#FFFFFF');
  static Color pending = HexColor('#FF9E45');
  static Color delivered = HexColor('#FFFFFF');
  static Color canceled = HexColor('#FFFFFF');
  static Color selected = HexColor('#27B059');
  static Color rejected = HexColor('#DC3A3A');

  // Shade Color
  static CSM typographyShade = CSM(typography.toARGB32(), typographyShadeToken);
  static CSM typographyDarkShade =
      CSM(typography.toARGB32(), typoDarkShadeToken);
  static CSM primaryShade = CSM(primary.toARGB32(), primaryShadeToken);

  // Others
  static const Color whiteColor = Color(0xFFffffff);
  static const Color blackColor = Color(0xFF000000);
  static const Color currencyColor = Color(0xFF1E9FF2);
  static const Color transparentColor = Colors.transparent;
  static const Color primaryColorShadeZero = Color(0xFFFFF2F0);

  // OPay Brand Colors
  static Color opayEmerald = HexColor('#00B875');
  static Color opayForest = HexColor('#083E2D');
  static Color opayCardBg = HexColor('#00BA77');
  static Color opayCardButton = HexColor('#00D287');
  static Color opayMintBg = HexColor('#EFFBF5');
  static Color opayBg = HexColor('#F4F6F8');
  static Color opayMuted = HexColor('#8E8E93');
  static Color opaySubtleText = HexColor('#5A626A');
  static Color opayBadgeRed = HexColor('#E53935');
  static Color opayHelpPink = HexColor('#FF4D6D');

  /// SHADE TOKENS (Done)
  static Map<int, Color> typographyShadeToken = {
    100: HexColor('#0A0A0A'),
    90: HexColor('#0D0D0D'),
    80: HexColor('#111111'),
    70: HexColor('#161616'),
    60: HexColor('#171717'),
    50: HexColor('#1A1A1A'),
    40: HexColor('#8C8C8C'),
    30: HexColor('#B9B9B9'),
    20: HexColor('#DDDDDD'),
    10: HexColor('#BBBBBB'),
    5: HexColor('#D2D2D2'),
    0: HexColor('#E8E8E8'),
  };

  //( Not Done)
  static Map<int, Color> typoDarkShadeToken = {
    100: HexColor('#FFFFFF'),
    90: HexColor('#0D0D0D'),
    80: HexColor('#111111'),
    70: HexColor('#161616'),
    60: HexColor('#171717'),
    50: HexColor('#1A1A1A'),
    40: HexColor('#FFFFFF'),
    30: HexColor('#B9B9B9'),
    20: HexColor('#DDDDDD'),
    10: HexColor('#BBBBBB'),
    5: HexColor('#D2D2D2'),
    0: HexColor('#E8E8E8'),
  };

  static Map<int, Color> primaryShadeToken = {
    100: HexColor('#ED1F2A'),
    80: HexColor('#1A88FF'),
    70: HexColor('#3395FF'),
    60: HexColor('#4DA3FF'),
    50: HexColor('#66B0FF'),
    40: HexColor('#80BDFF'),
    30: HexColor('#99CAFF'),
    20: HexColor('#B3D7FF'),
    10: HexColor('#CCE5FF'),
    0: HexColor('#E6F2FF'),
  };
}
