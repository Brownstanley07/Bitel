class TransferMoneyCheckModel {
  Data data;
  String type;

  TransferMoneyCheckModel({
    required this.data,
    required this.type,
  });

  factory TransferMoneyCheckModel.fromJson(Map<String, dynamic> json) =>
      TransferMoneyCheckModel(
        data: Data.fromJson(json["data"]),
        type: json["type"],
      );
}

class Data {
  ExistUser existUser;

  Data({
    required this.existUser,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        existUser: ExistUser.fromJson(json["exist_user"]),
      );
}

class ExistUser {
  int id;
  String firstname;
  String lastname;
  String username;
  String email;

  dynamic image;

  ExistUser({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.username,
    required this.email,
    required this.image,
  });

  factory ExistUser.fromJson(Map<String, dynamic> json) => ExistUser(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        username: json["username"],
        email: json["email"],
        image: json["image"],
      );
}
