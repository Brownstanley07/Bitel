import 'dart:convert';

WithdrawPreviewModel withdrawPreviewModelFromJson(String str) =>
    WithdrawPreviewModel.fromJson(json.decode(str));

String withdrawPreviewModelToJson(WithdrawPreviewModel data) =>
    json.encode(data.toJson());

class WithdrawPreviewModel {
  Message message;
  Data data;
  String type;

  WithdrawPreviewModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory WithdrawPreviewModel.fromJson(Map<String, dynamic> json) =>
      WithdrawPreviewModel(
        message: Message.fromJson(json["message"]),
        data: Data.fromJson(json["data"]),
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
        "type": type,
      };
}

class Data {
  String userWallet;
  String exchangeRate;
  String fixedCharge;
  String percentCharge;
  String totalCharge;
  String totalPayable;
  String gateway;
  CurrencyImagePaths currencyImagePaths;

  Data({
    required this.userWallet,
    required this.exchangeRate,
    required this.fixedCharge,
    required this.percentCharge,
    required this.totalCharge,
    required this.totalPayable,
    required this.gateway,
    required this.currencyImagePaths,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userWallet: json["user_wallet"],
        exchangeRate: json["exchange_rate"],
        fixedCharge: json["fixed_charge"],
        percentCharge: json["percent_charge"],
        totalCharge: json["total_charge"],
        totalPayable: json["total_payable"],
        gateway: json["gateway"],
        currencyImagePaths:
            CurrencyImagePaths.fromJson(json["currency_image_paths"]),
      );

  Map<String, dynamic> toJson() => {
        "user_wallet": userWallet,
        "exchange_rate": exchangeRate,
        "fixed_charge": fixedCharge,
        "percent_charge": percentCharge,
        "total_charge": totalCharge,
        "total_payable": totalPayable,
        "gateway": gateway,
        "currency_image_paths": currencyImagePaths.toJson(),
      };
}

class CurrencyImagePaths {
  String baseUrl;
  String pathLocation;
  String defaultImage;

  CurrencyImagePaths({
    required this.baseUrl,
    required this.pathLocation,
    required this.defaultImage,
  });

  factory CurrencyImagePaths.fromJson(Map<String, dynamic> json) =>
      CurrencyImagePaths(
        baseUrl: json["base_url"],
        pathLocation: json["path_location"],
        defaultImage: json["default_image"],
      );

  Map<String, dynamic> toJson() => {
        "base_url": baseUrl,
        "path_location": pathLocation,
        "default_image": defaultImage,
      };
}

class Message {
  List<String> success;

  Message({
    required this.success,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(json["success"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
