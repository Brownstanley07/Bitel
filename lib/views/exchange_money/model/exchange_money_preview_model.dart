import 'dart:convert';

ExchangeMoneyPreviewModel exchangeMoneyPreviewModelFromJson(String str) =>
    ExchangeMoneyPreviewModel.fromJson(json.decode(str));

String exchangeMoneyPreviewModelToJson(ExchangeMoneyPreviewModel data) =>
    json.encode(data.toJson());

class ExchangeMoneyPreviewModel {
  Message message;
  Data data;
  String type;

  ExchangeMoneyPreviewModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory ExchangeMoneyPreviewModel.fromJson(Map<String, dynamic> json) =>
      ExchangeMoneyPreviewModel(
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
  Info info;

  Data({
    required this.info,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        info: Info.fromJson(json["info"]),
      );

  Map<String, dynamic> toJson() => {
        "info": info.toJson(),
      };
}

class Info {
  String amount;
  String exchangeRate;
  String fixedChargeCalc;
  String percentCharge;
  String totalCharge;
  String willGet;
  String fromCurrency;
  String toCurrency;

  Info({
    required this.amount,
    required this.exchangeRate,
    required this.fixedChargeCalc,
    required this.percentCharge,
    required this.totalCharge,
    required this.willGet,
    required this.fromCurrency,
    required this.toCurrency,
  });

  factory Info.fromJson(Map<String, dynamic> json) => Info(
        amount: json["amount"],
        exchangeRate: json["exchange_rate"],
        fixedChargeCalc: json["fixed_charge_calc"],
        percentCharge: json["percent_charge"],
        totalCharge: json["total_charge"],
        willGet: json["will_get"],
        fromCurrency: json["from_currency"],
        toCurrency: json["to_currency"],
      );

  Map<String, dynamic> toJson() => {
        "amount": amount,
        "exchange_rate": exchangeRate,
        "fixed_charge_calc": fixedChargeCalc,
        "percent_charge": percentCharge,
        "total_charge": totalCharge,
        "will_get": willGet,
        "from_currency": fromCurrency,
        "to_currency": toCurrency,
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
