import 'dart:convert';

TransferMoneyPreviewModel transferMoneyPreviewModelFromJson(String str) =>
    TransferMoneyPreviewModel.fromJson(json.decode(str));

String transferMoneyPreviewModelToJson(TransferMoneyPreviewModel data) =>
    json.encode(data.toJson());

class TransferMoneyPreviewModel {
  Message message;
  Data data;
  String type;

  TransferMoneyPreviewModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory TransferMoneyPreviewModel.fromJson(Map<String, dynamic> json) =>
      TransferMoneyPreviewModel(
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
  String exchangeRate;
  String enteredAmount;
  String senderCurrency;
  String receiverCurrency;
  dynamic conversionAmount;
  String totalCharge;
  String payable;
  dynamic remark;
  Receiver receiver;
  ProfileImagePaths profileImagePaths;

  Data({
    required this.exchangeRate,
    required this.enteredAmount,
    required this.senderCurrency,
    required this.receiverCurrency,
    this.conversionAmount,
    required this.totalCharge,
    required this.payable,
    required this.remark,
    required this.receiver,
    required this.profileImagePaths,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        exchangeRate: json["exchange_rate"],
        enteredAmount: json["entered_amount"],
        senderCurrency: json["sender_currency"],
        receiverCurrency: json["receiver_currency"],
        conversionAmount: json["conversion_amount"],
        totalCharge: json["total_charge"],
        payable: json["payable"],
        remark: json["remark"],
        receiver: Receiver.fromJson(json["receiver"]),
        profileImagePaths:
            ProfileImagePaths.fromJson(json["profile_image_paths"]),
      );

  Map<String, dynamic> toJson() => {
        "exchange_rate": exchangeRate,
        "entered_amount": enteredAmount,
        "sender_currency": senderCurrency,
        "receiver_currency": receiverCurrency,
        "conversion_amount": conversionAmount,
        "total_charge": totalCharge,
        "payable": payable,
        "remark": remark,
        "receiver": receiver.toJson(),
        "profile_image_paths": profileImagePaths.toJson(),
      };
}

class ProfileImagePaths {
  String baseUrl;
  String pathLocation;
  String defaultImage;

  ProfileImagePaths({
    required this.baseUrl,
    required this.pathLocation,
    required this.defaultImage,
  });

  factory ProfileImagePaths.fromJson(Map<String, dynamic> json) =>
      ProfileImagePaths(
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

class Receiver {
  String receiverName;
  String receiverEmail;
  int receiverKycStatus;
  dynamic image;

  Receiver({
    required this.receiverName,
    required this.receiverEmail,
    required this.receiverKycStatus,
    required this.image,
  });

  factory Receiver.fromJson(Map<String, dynamic> json) => Receiver(
        receiverName: json["receiver_name"],
        receiverEmail: json["receiver_email"],
        receiverKycStatus: json["receiver_kyc_status"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "receiver_name": receiverName,
        "receiver_email": receiverEmail,
        "receiver_kyc_status": receiverKycStatus,
        "image": image,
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
