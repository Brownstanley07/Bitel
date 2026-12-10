import '../../../base/widgets/custom_drop_down.dart';

class SubscriptionInfoModel {
  Data data;
  String type;

  SubscriptionInfoModel({
    required this.data,
    required this.type,
  });

  factory SubscriptionInfoModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionInfoModel(
        data: Data.fromJson(json["data"]),
        type: json["type"],
      );
}

class Data {
  List<UserSubscription> userSubscription;
  List<Package> packages;
  List<UserWallet> userWallet;
  DefaultCurrency defaultCurrency;
  List<String> type;

  Data({
    required this.userSubscription,
    required this.packages,
    required this.userWallet,
    required this.defaultCurrency,
    required this.type,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userSubscription: List<UserSubscription>.from(
            json["user_subscription"].map((x) => UserSubscription.fromJson(x))),
        packages: List<Package>.from(
            json["packages"].map((x) => Package.fromJson(x))),
        userWallet: List<UserWallet>.from(
            json["user_wallet"].map((x) => UserWallet.fromJson(x))),
        defaultCurrency: DefaultCurrency.fromJson(json["default_currency"]),
        type: List<String>.from(json["type"].map((x) => x)),
      );
}

class DefaultCurrency {
  String name;
  String symbol;
  String code;

  DefaultCurrency({
    required this.name,
    required this.symbol,
    required this.code,
  });

  factory DefaultCurrency.fromJson(Map<String, dynamic> json) =>
      DefaultCurrency(
        name: json["name"],
        symbol: json["symbol"],
        code: json["code"],
      );
}

class Package {
  int id;
  String title;
  bool status;

  double monthlyPrice;
  double yearlyPrice;

  int cardLimit;

  double universalCardFee;
  double platinumCardFee;
  double depositFee;
  double depositPercentFee;
  double withdrawFee;
  double withdrawPercentFee;
  double maintenanceFee;
  double transactionFee;
  double serviceFee;

  double minLimit;
  double maxLimit;
  double monthlyLimit;
  double dailyLimit;

  bool developerApi;
  List<String> extraFeature;

  bool discountStatus;
  double? discountPercentage;
  String? discountExpiryDate;

  dynamic jobId;
  DateTime? createdAt;
  bool? isBought;

  Package({
    required this.id,
    required this.title,
    required this.status,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.cardLimit,
    required this.universalCardFee,
    required this.platinumCardFee,
    required this.depositFee,
    required this.depositPercentFee,
    required this.withdrawFee,
    required this.withdrawPercentFee,
    required this.maintenanceFee,
    required this.transactionFee,
    required this.serviceFee,
    required this.minLimit,
    required this.maxLimit,
    required this.monthlyLimit,
    required this.dailyLimit,
    required this.developerApi,
    required this.extraFeature,
    required this.discountStatus,
    this.discountPercentage,
    this.discountExpiryDate,
    this.jobId,
    this.createdAt,
    this.isBought,
  });

  factory Package.fromJson(Map<String, dynamic> json) => Package(
        id: int.parse(json["id"].toString()),
        title: json["title"],
        status: json["status"],
        monthlyPrice: _toDouble(json["monthly_price"]),
        yearlyPrice: _toDouble(json["yearly_price"]),
        cardLimit: json["card_limit"] is int
            ? json["card_limit"]
            : int.tryParse(json["card_limit"].toString()) ?? 0,
        universalCardFee: _toDouble(json["universal_card_fee"]),
        platinumCardFee: _toDouble(json["platinum_card_fee"]),
        depositFee: _toDouble(json["deposit_fee"]),
        depositPercentFee: _toDouble(json["deposit_percent_fee"]),
        withdrawFee: _toDouble(json["withdraw_fee"]),
        withdrawPercentFee: _toDouble(json["withdraw_percent_fee"]),
        maintenanceFee: _toDouble(json["maintenance_fee"]),
        transactionFee: _toDouble(json["transaction_fee"]),
        serviceFee: _toDouble(json["service_fee"]),
        minLimit: _toDouble(json["min_limit"]),
        maxLimit: _toDouble(json["max_limit"]),
        monthlyLimit: _toDouble(json["monthly_limit"]),
        dailyLimit: _toDouble(json["daily_limit"]),
        developerApi: json["developer_api"],
        extraFeature: json["extra_feature"] != null
            ? List<String>.from(json["extra_feature"].map((x) => x.toString()))
            : [],
        discountStatus: json["discount_status"],
        discountPercentage: json["discount_percentage"] != null
            ? _toDouble(json["discount_percentage"])
            : null,
        discountExpiryDate: json["discount_expiry_date"]?.toString(),
        jobId: json["job_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        isBought: json["is_bought"],
      );

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

class UserSubscription {
  int id;
  int packageId;
  int userId;
  int? userWalletId;
  int status;
  String type;
  int cardLimit;
  DateTime? expiryDate;
  DateTime? renewalDate;
  DateTime? alertDate;
  String? trxId;
  String? alertJobId;
  String? renewalJobId;
  Package package;

  UserSubscription({
    required this.id,
    required this.packageId,
    required this.userId,
    required this.userWalletId,
    required this.status,
    required this.type,
    required this.cardLimit,
    required this.expiryDate,
    required this.renewalDate,
    required this.alertDate,
    required this.trxId,
    required this.alertJobId,
    required this.renewalJobId,
    required this.package,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) =>
      UserSubscription(
        id: json["id"],
        packageId: json["package_id"],
        userId: json["user_id"],
        userWalletId: json["user_wallet_id"],
        status: json["status"],
        type: json["type"],
        cardLimit: json["card_limit"],
        expiryDate: json["expiry_date"] == null
            ? null
            : DateTime.parse(json["expiry_date"]),
        renewalDate: json["renewal_date"] == null
            ? null
            : DateTime.parse(json["renewal_date"]),
        alertDate: json["alert_date"] == null
            ? null
            : DateTime.parse(json["alert_date"]),
        trxId: json["trx_id"],
        alertJobId: json["alert_job_id"],
        renewalJobId: json["renewal_job_id"],
        package: Package.fromJson(json["package"]),
      );
}

class UserWallet implements DropdownModel {
  int id;
  int userId;
  int currencyId;
  String balance;
  bool status;
  Currency currency;

  UserWallet({
    required this.id,
    required this.userId,
    required this.currencyId,
    required this.balance,
    required this.status,
    required this.currency,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
        id: json["id"],
        userId: json["user_id"],
        currencyId: json["currency_id"],
        balance: json["balance"],
        status: json["status"],
        currency: Currency.fromJson(json["currency"]),
      );

  @override
  String get title => currency.code;
}

class Currency {
  int id;
  String code;
  String rate;
  bool both;
  bool senderCurrency;
  bool receiverCurrency;
  String editData;

  Currency({
    required this.id,
    required this.code,
    required this.rate,
    required this.both,
    required this.senderCurrency,
    required this.receiverCurrency,
    required this.editData,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        id: json["id"],
        code: json["code"],
        rate: json["rate"],
        both: json["both"],
        senderCurrency: json["senderCurrency"],
        receiverCurrency: json["receiverCurrency"],
        editData: json["editData"],
      );
}
