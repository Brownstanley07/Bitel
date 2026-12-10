// To parse this JSON data, do
//
//     final dashboardInfoModel = dashboardInfoModelFromJson(jsonString);

import 'dart:convert';

import '../../../base/widgets/multi_currency_drop_down.dart';

DashboardInfoModel dashboardInfoModelFromJson(String str) =>
    DashboardInfoModel.fromJson(json.decode(str));

String dashboardInfoModelToJson(DashboardInfoModel data) =>
    json.encode(data.toJson());

class DashboardInfoModel {
  Message message;
  Data data;
  String type;

  DashboardInfoModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory DashboardInfoModel.fromJson(Map<String, dynamic> json) =>
      DashboardInfoModel(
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
  Instructions instructions;
  DataUserInfo userInfo;
  List<UserWallet> userWallets;
  List<RecentTransaction> recentTransactions;
  ImagePaths profileImagePaths;
  ImagePaths currencyImagePaths;
  List<UserCard> userCards;
  ModuleAccess moduleAccess;

  /// Active virtual card provider slug (`cardyfie`, `sudo`, ...), or null
  /// when the admin has no provider active. Older servers that don't send
  /// `card_provider` only support Cardyfie, so a missing key means cardyfie.
  String? cardProvider;

  Data({
    required this.instructions,
    required this.userInfo,
    required this.userWallets,
    required this.recentTransactions,
    required this.profileImagePaths,
    required this.currencyImagePaths,
    required this.userCards,
    required this.moduleAccess,
    this.cardProvider,
  });

  bool get isCardyfieProvider => cardProvider == 'cardyfie';
  bool get isSudoProvider => cardProvider == 'sudo';

  factory Data.fromJson(Map<String, dynamic> json) {
    final String? cardProvider;
    if (!json.containsKey("card_provider")) {
      cardProvider = 'cardyfie';
    } else {
      final provider = json["card_provider"];
      cardProvider =
          provider is Map ? provider["slug"]?.toString() : provider?.toString();
    }

    return Data(
      instructions: Instructions.fromJson(json["instructions"]),
      userInfo: DataUserInfo.fromJson(json["user_info"]),
      userWallets: List<UserWallet>.from(
          (json["user_wallets"] ?? []).map((x) => UserWallet.fromJson(x))),
      recentTransactions: List<RecentTransaction>.from(
          (json["recent_transactions"] ?? [])
              .map((x) => RecentTransaction.fromJson(x))),
      profileImagePaths: ImagePaths.fromJson(json["profile_image_paths"]),
      currencyImagePaths: ImagePaths.fromJson(json["currency_image_paths"]),
      userCards: _parseUserCards(json["user_cards"], cardProvider),
      moduleAccess: ModuleAccess.fromJson(json["module_access"]),
      cardProvider: cardProvider,
    );
  }

  /// `user_cards` comes from whichever provider is active. [UserCard] models
  /// the Cardyfie shape only, so cards from other providers (e.g. Sudo) are
  /// not parsed here. A single malformed card is skipped instead of failing
  /// the whole dashboard response.
  static List<UserCard> _parseUserCards(dynamic raw, String? cardProvider) {
    if (raw is! List || cardProvider != 'cardyfie') return [];
    final cards = <UserCard>[];
    for (final item in raw) {
      try {
        cards.add(UserCard.fromJson(item));
      } catch (_) {
        // Skip cards that don't match the Cardyfie shape.
      }
    }
    return cards;
  }

  Map<String, dynamic> toJson() => {
        "instructions": instructions.toJson(),
        "user_info": userInfo.toJson(),
        "user_wallets": List<dynamic>.from(userWallets.map((x) => x.toJson())),
        "recent_transactions":
            List<dynamic>.from(recentTransactions.map((x) => x.toJson())),
        "profile_image_paths": profileImagePaths.toJson(),
        "currency_image_paths": currencyImagePaths.toJson(),
        "user_cards": List<dynamic>.from(userCards.map((x) => x.toJson())),
      };
}

class ModuleAccess {
  bool depositMoney;
  bool withdrawMoney;
  bool virtualCard;
  bool moneyExchange;
  bool transferMoney;
  bool subscription;

  ModuleAccess({
    required this.depositMoney,
    required this.withdrawMoney,
    required this.virtualCard,
    required this.moneyExchange,
    required this.transferMoney,
    required this.subscription,
  });

  factory ModuleAccess.fromJson(Map<String, dynamic> json) => ModuleAccess(
        depositMoney: json["deposit_money"],
        withdrawMoney: json["withdraw_money"],
        virtualCard: json["virtual_card"],
        moneyExchange: json["money_exchange"],
        transferMoney: json["transfer_money"],
        subscription: json["subscription"],
      );

  Map<String, dynamic> toJson() => {
        "deposit_money": depositMoney,
        "withdraw_money": withdrawMoney,
        "virtual_card": virtualCard,
        "money_exchange": moneyExchange,
        "transfer_money": transferMoney,
        "subscription": subscription,
      };
}

class ImagePaths {
  String baseUrl;
  String pathLocation;
  String defaultImage;

  ImagePaths({
    required this.baseUrl,
    required this.pathLocation,
    required this.defaultImage,
  });

  factory ImagePaths.fromJson(Map<String, dynamic> json) => ImagePaths(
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

class Instructions {
  List<String> transactionTypes;
  RecentTransactions recentTransactions;
  InstructionsUserInfo userInfo;

  Instructions({
    required this.transactionTypes,
    required this.recentTransactions,
    required this.userInfo,
  });

  factory Instructions.fromJson(Map<String, dynamic> json) => Instructions(
        transactionTypes:
            List<String>.from(json["transaction_types"].map((x) => x)),
        recentTransactions:
            RecentTransactions.fromJson(json["recent_transactions"]),
        userInfo: InstructionsUserInfo.fromJson(json["user_info"]),
      );

  Map<String, dynamic> toJson() => {
        "transaction_types": List<dynamic>.from(transactionTypes.map((x) => x)),
        "recent_transactions": recentTransactions.toJson(),
        "user_info": userInfo.toJson(),
      };
}

class RecentTransactions {
  String status;

  RecentTransactions({
    required this.status,
  });

  factory RecentTransactions.fromJson(Map<String, dynamic> json) =>
      RecentTransactions(
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
      };
}

class InstructionsUserInfo {
  String kycVerified;

  InstructionsUserInfo({
    required this.kycVerified,
  });

  factory InstructionsUserInfo.fromJson(Map<String, dynamic> json) =>
      InstructionsUserInfo(
        kycVerified: json["kyc_verified"],
      );

  Map<String, dynamic> toJson() => {
        "kyc_verified": kycVerified,
      };
}

class RecentTransaction {
  String type;
  String trxId;
  int? subscriptionId;
  int? cardId;
  dynamic requestAmount;
  String requestCurrency;
  double? exchangeRate;
  double percentCharge;
  double? fixedCharge;
  double? totalCharge;
  double totalPayable;
  double? receiveAmount;
  String? paymentCurrency;
  int status;
  DateTime createdAt;

  RecentTransaction({
    required this.type,
    required this.trxId,
    required this.subscriptionId,
    required this.cardId,
    required this.requestAmount,
    required this.requestCurrency,
    required this.exchangeRate,
    required this.percentCharge,
    required this.fixedCharge,
    required this.totalCharge,
    required this.totalPayable,
    required this.receiveAmount,
    required this.paymentCurrency,
    required this.status,
    required this.createdAt,
  });

  factory RecentTransaction.fromJson(Map<String, dynamic> json) =>
      RecentTransaction(
        type: json["type"],
        trxId: json["trx_id"],
        subscriptionId: json["subscription_id"],
        cardId: json["card_id"],
        requestAmount: json["request_amount"],
        requestCurrency: json["request_currency"],
        exchangeRate:
            double.tryParse(json["exchange_rate"]?.toString() ?? '') ?? 0.0,
        percentCharge:
            double.tryParse(json["percent_charge"]?.toString() ?? '') ?? 0.0,
        fixedCharge:
            double.tryParse(json["fixed_charge"]?.toString() ?? '') ?? 0.0,
        totalCharge:
            double.tryParse(json["total_charge"]?.toString() ?? '') ?? 0.0,
        totalPayable:
            double.tryParse(json["total_payable"]?.toString() ?? '') ?? 0.0,
        receiveAmount:
            double.tryParse(json["receive_amount"]?.toString() ?? '') ?? 0.0,
        paymentCurrency: json["payment_currency"],
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "trx_id": trxId,
        "subscription_id": subscriptionId,
        "card_id": cardId,
        "request_amount": requestAmount,
        "request_currency": requestCurrency,
        "exchange_rate": exchangeRate,
        "percent_charge": percentCharge,
        "fixed_charge": fixedCharge,
        "total_charge": totalCharge,
        "total_payable": totalPayable,
        "receive_amount": receiveAmount,
        "payment_currency": paymentCurrency,
        "status": status,
        "created_at": createdAt.toIso8601String(),
      };
}

class UserCard {
  int id;
  String userType;
  int userId;
  int packageId;
  String cardFee;
  String depositFee;
  String withdrawFee;
  String maintenanceFee;
  String transactionFee;
  String serviceFee;
  String minLimit;
  String maxLimit;
  String monthlyLimit;
  String dailyLimit;
  String referenceId;
  String ulid;
  String customerUlid;
  String cardName;
  String amount;
  String currency;
  String cardTier;
  String cardType;
  String cardExpTime;
  String maskedPan;
  String address;
  String status;
  String env;
  bool isDefault;
  DateTime createdAt;
  DateTime updatedAt;
  CardStatus cardStatus;

  UserCard({
    required this.id,
    required this.userType,
    required this.userId,
    required this.packageId,
    required this.cardFee,
    required this.depositFee,
    required this.withdrawFee,
    required this.maintenanceFee,
    required this.transactionFee,
    required this.serviceFee,
    required this.minLimit,
    required this.maxLimit,
    required this.monthlyLimit,
    required this.dailyLimit,
    required this.referenceId,
    required this.ulid,
    required this.customerUlid,
    required this.cardName,
    required this.amount,
    required this.currency,
    required this.cardTier,
    required this.cardType,
    required this.cardExpTime,
    required this.maskedPan,
    required this.address,
    required this.status,
    required this.env,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
    required this.cardStatus,
  });

  factory UserCard.fromJson(Map<String, dynamic> json) => UserCard(
        id: json["id"],
        userType: json["user_type"],
        userId: json["user_id"],
        packageId: json["package_id"],
        cardFee: json["card_fee"],
        depositFee: json["deposit_fee"],
        withdrawFee: json["withdraw_fee"],
        maintenanceFee: json["maintenance_fee"],
        transactionFee: json["transaction_fee"],
        serviceFee: json["service_fee"],
        minLimit: json["min_limit"],
        maxLimit: json["max_limit"],
        monthlyLimit: json["monthly_limit"],
        dailyLimit: json["daily_limit"],
        referenceId: json["reference_id"],
        ulid: json["ulid"],
        customerUlid: json["customer_ulid"],
        cardName: json["card_name"],
        amount: json["amount"],
        currency: json["currency"],
        cardTier: json["card_tier"],
        cardType: json["card_type"],
        cardExpTime: json["card_exp_time"],
        maskedPan: json["masked_pan"],
        address: json["address"],
        status: json["status"],
        env: json["env"],
        isDefault: json["is_default"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        cardStatus: CardStatus.fromJson(json["cardStatus"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_type": userType,
        "user_id": userId,
        "package_id": packageId,
        "card_fee": cardFee,
        "deposit_fee": depositFee,
        "withdraw_fee": withdrawFee,
        "maintenance_fee": maintenanceFee,
        "transaction_fee": transactionFee,
        "service_fee": serviceFee,
        "min_limit": minLimit,
        "max_limit": maxLimit,
        "monthly_limit": monthlyLimit,
        "daily_limit": dailyLimit,
        "reference_id": referenceId,
        "ulid": ulid,
        "customer_ulid": customerUlid,
        "card_name": cardName,
        "amount": amount,
        "currency": currency,
        "card_tier": cardTier,
        "card_type": cardType,
        "card_exp_time": cardExpTime,
        "masked_pan": maskedPan,
        "address": address,
        "status": status,
        "env": env,
        "is_default": isDefault,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "cardStatus": cardStatus.toJson(),
      };
}

class CardStatus {
  String cardStatusClass;
  String value;

  CardStatus({
    required this.cardStatusClass,
    required this.value,
  });

  factory CardStatus.fromJson(Map<String, dynamic> json) => CardStatus(
        cardStatusClass: json["class"],
        value: json["value"],
      );

  Map<String, dynamic> toJson() => {
        "class": cardStatusClass,
        "value": value,
      };
}

class DataUserInfo {
  int id;
  String firstname;
  String lastname;
  String fullname;
  String username;
  String email;
  String? image;
  dynamic mobileCode;
  dynamic mobile;
  dynamic fullMobile;
  int emailVerified;
  int kycVerified;
  int twoFactorVerified;
  int twoFactorStatus;
  dynamic twoFactorSecret;

  DataUserInfo({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.fullname,
    required this.username,
    required this.email,
    required this.image,
    required this.mobileCode,
    required this.mobile,
    required this.fullMobile,
    required this.emailVerified,
    required this.kycVerified,
    required this.twoFactorVerified,
    required this.twoFactorStatus,
    required this.twoFactorSecret,
  });

  factory DataUserInfo.fromJson(Map<String, dynamic> json) => DataUserInfo(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        fullname: json["fullname"],
        username: json["username"],
        email: json["email"],
        image: json["image"] ?? "",
        mobileCode: json["mobile_code"],
        mobile: json["mobile"],
        fullMobile: json["full_mobile"],
        emailVerified: json["email_verified"],
        kycVerified: json["kyc_verified"],
        twoFactorVerified: json["two_factor_verified"],
        twoFactorStatus: json["two_factor_status"],
        twoFactorSecret: json["two_factor_secret"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "firstname": firstname,
        "lastname": lastname,
        "fullname": fullname,
        "username": username,
        "email": email,
        "image": image,
        "mobile_code": mobileCode,
        "mobile": mobile,
        "full_mobile": fullMobile,
        "email_verified": emailVerified,
        "kyc_verified": kycVerified,
        "two_factor_verified": twoFactorVerified,
        "two_factor_status": twoFactorStatus,
        "two_factor_secret": twoFactorSecret,
      };
}

class UserWallet implements MultiCurrencyDropdownModel {
  int id;
  int userId;
  int currencyId;
  double balance;
  bool status;
  DateTime createdAt;
  Currency currency;

  UserWallet({
    required this.id,
    required this.userId,
    required this.currencyId,
    required this.balance,
    required this.status,
    required this.createdAt,
    required this.currency,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
        id: json["id"],
        userId: json["user_id"],
        currencyId: json["currency_id"],
        balance: double.parse(json["balance"].toString()),
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        currency: Currency.fromJson(json["currency"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "currency_id": currencyId,
        "balance": balance,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "currency": currency.toJson(),
      };

  @override
  String? get imageUrl => currency.flag;

  @override
  String get title => currency.name;
}

class Currency {
  int id;
  String name;
  String code;
  String? flag;
  bool both;
  bool senderCurrency;
  bool receiverCurrency;
  String editData;

  Currency({
    required this.id,
    required this.name,
    required this.code,
    required this.flag,
    required this.both,
    required this.senderCurrency,
    required this.receiverCurrency,
    required this.editData,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        id: json["id"],
        name: json["name"],
        code: json["code"],
        flag: json["flag"] ?? "",
        both: json["both"],
        senderCurrency: json["senderCurrency"],
        receiverCurrency: json["receiverCurrency"],
        editData: json["editData"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "code": code,
        "flag": flag,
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
