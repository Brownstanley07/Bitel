import 'package:flutter/material.dart';

class Assets {
  Assets._();
  static const $Icons icons = $Icons();
  static const $Logo logo = $Logo();
}

class AssetGen {
  const AssetGen(this._assetName, {this.size, this.flavors = const {}});

  final String _assetName;
  final Size? size;
  final Set<String> flavors;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = false,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.low,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({
    AssetBundle? bundle,
    String? package,
  }) {
    return AssetImage(
      _assetName,
      bundle: bundle,
      package: package,
    );
  }

  String get path => _assetName;
  String get keyName => _assetName;
}

class $Icons {
  const $Icons();
  String get aboutUus => 'assets/icons/about_us.svg';
  String get addMoney => 'assets/icons/addMoney.svg';
  String get demography => 'assets/icons/demography.svg';
  String get details => 'assets/icons/details.svg';
  String get empty => 'assets/icons/empty.svg';
  String get finger => 'assets/icons/finger.svg';
  String get fundUcard => 'assets/icons/fund_card.svg';
  String get fund => 'assets/icons/fund.svg';
  String get history => 'assets/icons/history.svg';
  String get kyc => 'assets/icons/kyc.svg';
  String get moneyOut => 'assets/icons/moneyOut.svg';
  AssetGen get people => const AssetGen('assets/icons/people.png');
  AssetGen get rectangle => const AssetGen('assets/icons/rectangle.png');
  String get reject => 'assets/icons/reject.svg';
  String get send => 'assets/icons/send.svg';
  String get success => 'assets/icons/success.svg';
  String get transactionsUlog => 'assets/icons/transactions_log.svg';
  AssetGen get visa => const AssetGen('assets/icons/visa.png');
  String get wifi => 'assets/icons/wifi.svg';
  String get withdrawUcard => 'assets/icons/withdraw_card.svg';
  List<dynamic> get values => [
    aboutUus,
    addMoney,
    demography,
    details,
    empty,
    finger,
    fundUcard,
    fund,
    history,
    kyc,
    moneyOut,
    people,
    rectangle,
    reject,
    send,
    success,
    transactionsUlog,
    visa,
    wifi,
    withdrawUcard,
  ];
}

class $Logo {
  const $Logo();
  AssetGen get appLauncher => const AssetGen('assets/logo/appLauncher.png');
  AssetGen get basicLogo => const AssetGen('assets/logo/basicLogo.png');
  AssetGen get chip => const AssetGen('assets/logo/chip.png');
  String get iosLauncher => 'assets/logo/iosLauncher.jpg';
  List<dynamic> get values => [
    appLauncher,
    basicLogo,
    chip,
    iosLauncher,
  ];
}



