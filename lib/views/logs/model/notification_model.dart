import 'dart:convert';

NotificationModel notificationModelFromJson(String str) =>
    NotificationModel.fromJson(json.decode(str));

String notificationModelToJson(NotificationModel data) =>
    json.encode(data.toJson());

class NotificationModel {
  NotificationModelMessage message;
  Data data;
  String type;

  NotificationModel({
    required this.message,
    required this.data,
    required this.type,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        message: NotificationModelMessage.fromJson(json["message"]),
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
  List<UserNotification> userNotifications;

  Data({
    required this.userNotifications,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        userNotifications: List<UserNotification>.from(
            json["user_notifications"]
                .map((x) => UserNotification.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user_notifications":
            List<dynamic>.from(userNotifications.map((x) => x.toJson())),
      };
}

class UserNotification {
  String type;
  UserNotificationMessage message;
  DateTime createdAt;
  String createdAtFormatted;

  UserNotification({
    required this.type,
    required this.message,
    required this.createdAt,
    required this.createdAtFormatted,
  });

  factory UserNotification.fromJson(Map<String, dynamic> json) =>
      UserNotification(
        type: json["type"],
        message: UserNotificationMessage.fromJson(json["message"]),
        createdAtFormatted: json["created_at_formatted"],
        createdAt: DateTime.parse(json["created_at"]),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "message": message.toJson(),
        "created_at_formatted": createdAtFormatted,
        "created_at": createdAt.toIso8601String(),
      };
}

class UserNotificationMessage {
  String title;
  String message;
  dynamic time;
  String image;

  UserNotificationMessage({
    required this.title,
    required this.message,
    this.time,
    required this.image,
  });

  factory UserNotificationMessage.fromJson(Map<String, dynamic> json) =>
      UserNotificationMessage(
        title: json["title"],
        message: json["message"],
        time: json["time"] ?? '',
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "message": message,
        "time": time,
        "image": image,
      };
}

class NotificationModelMessage {
  List<String> success;

  NotificationModelMessage({
    required this.success,
  });

  factory NotificationModelMessage.fromJson(Map<String, dynamic> json) =>
      NotificationModelMessage(
        success: List<String>.from(json["success"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
