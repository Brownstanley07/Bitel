import 'dart:convert';

import 'package:ibanking/base/utils/basic_import.dart';

TransferMoneyChargeInfoModel transferMoneyChargeInfoModelFromJson(String str) =>
    TransferMoneyChargeInfoModel.fromJson(json.decode(str));

String transferMoneyChargeInfoModelToJson(TransferMoneyChargeInfoModel data) =>
    json.encode(data.toJson());

class TransferMoneyChargeInfoModel {
  Message message;
  Data data;
  String type;

  TransferMoneyChargeInfoModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory TransferMoneyChargeInfoModel.fromJson(Map<String, dynamic> json) =>
      TransferMoneyChargeInfoModel(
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
  List<UserWallet> userWallets;
  List<Currency> receiverCurrencies;
  Charges charges;
  CurrencyImagePaths currencyImagePaths;

  Data({
    required this.userWallets,
    required this.receiverCurrencies,
    required this.charges,
    required this.currencyImagePaths,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userWallets: List<UserWallet>.from(
            json["user_wallets"].map((x) => UserWallet.fromJson(x))),
        receiverCurrencies: List<Currency>.from(
            json["receiver_currencies"].map((x) => Currency.fromJson(x))),
        charges: Charges.fromJson(json["charges"]),
        currencyImagePaths:
            CurrencyImagePaths.fromJson(json["currency_image_paths"]),
      );

  Map<String, dynamic> toJson() => {
        "user_wallets": List<dynamic>.from(userWallets.map((x) => x.toJson())),
        "receiver_currencies":
            List<dynamic>.from(receiverCurrencies.map((x) => x.toJson())),
        "currency_image_paths": currencyImagePaths.toJson(),
        "charges": charges.toJson(),
      };
}

class Charges {
  String title;
  dynamic fixedCharge;
  dynamic percentCharge;
  dynamic minLimit;
  dynamic maxLimit;
  int monthlyLimit;
  int dailyLimit;
  int status;

  Charges({
    required this.title,
    this.fixedCharge,
    this.percentCharge,
    this.minLimit,
    this.maxLimit,
    required this.monthlyLimit,
    required this.dailyLimit,
    required this.status,
  });

  factory Charges.fromJson(Map<String, dynamic> json) => Charges(
        title: json["title"],
        fixedCharge: json["fixed_charge"].toDouble() ?? 0.0,
        percentCharge: json["percent_charge"].toDouble() ?? 0.0,
        minLimit: json["min_limit"].toDouble() ?? 0.0,
        maxLimit: json["max_limit"].toDouble() ?? 0.0,
        monthlyLimit: json["monthly_limit"],
        dailyLimit: json["daily_limit"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "fixed_charge": fixedCharge,
        "percent_charge": percentCharge,
        "min_limit": minLimit,
        "max_limit": maxLimit,
        "monthly_limit": monthlyLimit,
        "daily_limit": dailyLimit,
        "status": status,
      };
}

class Currency implements DropdownModel {
  String code;
  String name;
  dynamic flag;
  String rate;
  bool? status;
  bool? currencyDefault;
  String type;
  bool both;
  bool senderCurrency;
  bool receiverCurrency;
  String editData;
  int? id;

  Currency({
    required this.name,
    required this.code,
    this.flag,
    required this.rate,
    this.status,
    this.currencyDefault,
    required this.type,
    required this.both,
    required this.senderCurrency,
    required this.receiverCurrency,
    required this.editData,
    this.id,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        name: json["name"],
        flag: json["flag"] ?? '',
        code: json["code"],
        rate: json["rate"],
        status: json["status"],
        currencyDefault: json["default"],
        type: json["type"],
        both: json["both"],
        senderCurrency: json["senderCurrency"],
        receiverCurrency: json["receiverCurrency"],
        editData: json["editData"],
        id: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "flag": flag,
        "code": code,
        "rate": rate,
        "status": status,
        "default": currencyDefault,
        "type": type,
        "both": both,
        "senderCurrency": senderCurrency,
        "receiverCurrency": receiverCurrency,
        "editData": editData,
        "id": id,
      };

  @override
  String get title => code;
}

class UserWallet implements DropdownModel {
  String balance;
  bool status;
  Currency currency;

  UserWallet({
    required this.balance,
    required this.status,
    required this.currency,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
        balance: json["balance"],
        status: json["status"],
        currency: Currency.fromJson(json["currency"]),
      );

  Map<String, dynamic> toJson() => {
        "balance": balance,
        "status": status,
        "currency": currency.toJson(),
      };

  @override
  String get title => currency.name;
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
