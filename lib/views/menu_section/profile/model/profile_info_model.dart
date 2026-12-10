import '../../../../base/widgets/country_drop_down.dart';

class ProfileInfoModel {
  Data data;
  String type;

  ProfileInfoModel({
    required this.data,
    required this.type,
  });

  factory ProfileInfoModel.fromJson(Map<String, dynamic> json) =>
      ProfileInfoModel(
        data: Data.fromJson(json["data"]),
        type: json["type"],
      );
}

class Data {
  Instructions instructions;
  UserInfo userInfo;
  ImagePaths imagePaths;
  List<Country> countries;

  Data({
    required this.instructions,
    required this.userInfo,
    required this.imagePaths,
    required this.countries,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        instructions: Instructions.fromJson(json["instructions"]),
        userInfo: UserInfo.fromJson(json["user_info"]),
        imagePaths: ImagePaths.fromJson(json["image_paths"]),
        countries: List<Country>.from(
            json["countries"].map((x) => Country.fromJson(x))),
      );
}

class Country implements CountryDropdownModel {
  int id;
  String name;
  String mobileCode;
  String currencyName;
  String currencyCode;
  String currencySymbol;

  Country({
    required this.id,
    required this.name,
    required this.mobileCode,
    required this.currencyName,
    required this.currencyCode,
    required this.currencySymbol,
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        id: json["id"],
        name: json["name"],
        mobileCode: json["mobile_code"],
        currencyName: json["currency_name"],
        currencyCode: json["currency_code"],
        currencySymbol: json["currency_symbol"],
      );

  @override
  String get title => name;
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
}

class Instructions {
  String kycVerified;

  Instructions({
    required this.kycVerified,
  });

  factory Instructions.fromJson(Map<String, dynamic> json) => Instructions(
        kycVerified: json["kyc_verified"],
      );
}

class UserInfo {
  int id;
  String firstname;
  String lastname;
  String username;
  String email;
  dynamic mobileCode;
  dynamic mobile;
  dynamic image;
  int kycVerified;
  String country;
  String city;
  String state;
  String zipCode;
  String address;
  Kyc kyc;

  UserInfo({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.username,
    required this.email,
    this.mobileCode,
    this.mobile,
    this.image,
    required this.kycVerified,
    required this.country,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.address,
    required this.kyc,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        username: json["username"],
        email: json["email"],
        mobileCode: json["mobile_code"] ?? '',
        mobile: json["mobile"] ?? '',
        image: json["image"] ?? '',
        kycVerified: json["kyc_verified"],
        country: json["country"],
        city: json["city"],
        state: json["state"],
        zipCode: json["zip_code"],
        address: json["address"],
        kyc: Kyc.fromJson(json["kyc"]),
      );
}

class Kyc {
  List<dynamic> data;
  String rejectReason;

  Kyc({
    required this.data,
    required this.rejectReason,
  });

  factory Kyc.fromJson(Map<String, dynamic> json) => Kyc(
        data: List<dynamic>.from(json["data"].map((x) => x)),
        rejectReason: json["reject_reason"],
      );
}


