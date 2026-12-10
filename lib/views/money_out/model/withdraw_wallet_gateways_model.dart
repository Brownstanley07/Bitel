import 'dart:convert';

import 'package:ibanking/base/widgets/custom_drop_down.dart';

WithdrawWalletGatewaysModel withdrawWalletGatewaysModelFromJson(String str) =>
    WithdrawWalletGatewaysModel.fromJson(json.decode(str));

String withdrawWalletGatewaysModelToJson(WithdrawWalletGatewaysModel data) =>
    json.encode(data.toJson());

class WithdrawWalletGatewaysModel {
  Message message;
  Data data;
  String type;

  WithdrawWalletGatewaysModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory WithdrawWalletGatewaysModel.fromJson(Map<String, dynamic> json) =>
      WithdrawWalletGatewaysModel(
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
  List<PaymentGateway> paymentGateways;
  CurrencyImagePaths currencyImagePaths;

  Data({
    required this.userWallets,
    required this.paymentGateways,
    required this.currencyImagePaths,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userWallets: List<UserWallet>.from(
            json["user_wallets"].map((x) => UserWallet.fromJson(x))),
        paymentGateways: List<PaymentGateway>.from(
            json["payment_gateways"].map((x) => PaymentGateway.fromJson(x))),
        currencyImagePaths:
            CurrencyImagePaths.fromJson(json["currency_image_paths"]),
      );

  Map<String, dynamic> toJson() => {
        "user_wallets": List<dynamic>.from(userWallets.map((x) => x.toJson())),
        "payment_gateways":
            List<dynamic>.from(paymentGateways.map((x) => x.toJson())),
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

class PaymentGateway {
  int id;
  String type;
  String name;
  String alias;
  String desc;
  bool status;
  List<CurrencyElement> currencies;

  PaymentGateway({
    required this.id,
    required this.type,
    required this.name,
    required this.alias,
    required this.desc,
    required this.status,
    required this.currencies,
  });

  factory PaymentGateway.fromJson(Map<String, dynamic> json) => PaymentGateway(
        id: json["id"],
        type: json["type"],
        name: json["name"],
        alias: json["alias"],
        desc: json["desc"],
        status: json["status"],
        currencies: List<CurrencyElement>.from(
            json["currencies"].map((x) => CurrencyElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "name": name,
        "alias": alias,
        "desc": desc,
        "status": status,
        "currencies": List<dynamic>.from(currencies.map((x) => x.toJson())),
      };
}

class CurrencyElement implements DropdownModel {
  String gatewayAlias;
  int id;
  String alias;
  int paymentGatewayId;
  String name;
  String currencyCode;
  String currencySymbol;
  dynamic image;
  int minLimit;
  int maxLimit;
  int percentCharge;
  int fixedCharge;
  dynamic rate;
  DateTime createdAt;
  DateTime updatedAt;

  CurrencyElement({
    required this.gatewayAlias,
    required this.id,
    required this.alias,
    required this.paymentGatewayId,
    required this.name,
    required this.currencyCode,
    required this.currencySymbol,
    required this.image,
    required this.minLimit,
    required this.maxLimit,
    required this.percentCharge,
    required this.fixedCharge,
    required this.rate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CurrencyElement.fromJson(Map<String, dynamic> json) =>
      CurrencyElement(
        gatewayAlias: json["gateway_alias"],
        id: json["id"],
        alias: json["alias"],
        paymentGatewayId: json["payment_gateway_id"],
        name: json["name"],
        currencyCode: json["currency_code"],
        currencySymbol: json["currency_symbol"],
        image: json["image"],
        minLimit: json["min_limit"],
        maxLimit: json["max_limit"],
        percentCharge: json["percent_charge"],
        fixedCharge: json["fixed_charge"],
        rate: json["rate"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "gateway_alias": gatewayAlias,
        "id": id,
        "alias": alias,
        "payment_gateway_id": paymentGatewayId,
        "name": name,
        "currency_code": currencyCode,
        "currency_symbol": currencySymbol,
        "image": image,
        "min_limit": minLimit,
        "max_limit": maxLimit,
        "percent_charge": percentCharge,
        "fixed_charge": fixedCharge,
        "rate": rate,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };

  @override
  String get title => name;
}

class UserWallet implements DropdownModel {
  int userId;
  String balance;
  bool status;
  UserWalletCurrency currency;

  UserWallet({
    required this.userId,
    required this.balance,
    required this.status,
    required this.currency,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
        userId: json["user_id"],
        balance: json["balance"],
        status: json["status"],
        currency: UserWalletCurrency.fromJson(json["currency"]),
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "balance": balance,
        "status": status,
        "currency": currency.toJson(),
      };

  @override
  String get title => currency.code;
}

class UserWalletCurrency {
  int id;
  String name;
  String? flag;
  String code;
  String rate;
  String type;
  bool both;
  bool senderCurrency;
  bool receiverCurrency;
  String editData;

  UserWalletCurrency({
    required this.id,
    required this.name,
    required this.flag,
    required this.code,
    required this.rate,
    required this.type,
    required this.both,
    required this.senderCurrency,
    required this.receiverCurrency,
    required this.editData,
  });

  factory UserWalletCurrency.fromJson(Map<String, dynamic> json) =>
      UserWalletCurrency(
        id: json["id"],
        name: json["name"],
        flag: json["flag"],
        code: json["code"],
        rate: json["rate"],
        type: json["type"],
        both: json["both"],
        senderCurrency: json["senderCurrency"],
        receiverCurrency: json["receiverCurrency"],
        editData: json["editData"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "flag": flag,
        "code": code,
        "rate": rate,
        "type": type,
        "both": both,
        "senderCurrency": senderCurrency,
        "receiverCurrency": receiverCurrency,
        "editData": editData,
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
