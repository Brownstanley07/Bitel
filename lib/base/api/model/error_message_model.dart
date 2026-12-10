class ErrorResponse {
  ErrorResponse({
    required this.message,
  });

  late final Message message;

  ErrorResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['message'];
    if (raw is Map) {
      final errors = raw['error'];
      message = Message(
        error: errors is List
            ? errors.map((item) => item.toString()).toList()
            : [
                json['detail']?.toString() ??
                    json['title']?.toString() ??
                    'Request failed.'
              ],
      );
    } else {
      message = Message(
        error: [
          json['message']?.toString() ??
              json['detail']?.toString() ??
              json['title']?.toString() ??
              'The server is temporarily unavailable. Please try again shortly.'
        ],
      );
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['message'] = message.toJson();
    return data;
  }
}

class Message {
  Message({
    required this.error,
  });

  late final List<String> error;

  Message.fromJson(Map<String, dynamic> json) {
    final raw = json['error'];
    error = raw is List
        ? raw.map((item) => item.toString()).toList()
        : ['Request failed.'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['error'] = error;
    return data;
  }
}

// import 'dart:convert';
//
// ErrorResponse errorResponseFromJson(String str) =>
//     ErrorResponse.fromJson(json.decode(str));
//
// String errorResponseToJson(ErrorResponse data) => json.encode(data.toJson());
//
// class ErrorResponse {
//   ErrorResponse({
//     this.data,
//     required this.message,
//   });
//
//   dynamic data;
//   Message message;
//
//   factory ErrorResponse.fromJson(Map<String, dynamic> json) => ErrorResponse(
//         data: json["data"],
//         message: Message.fromJson(json["message"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "data": data,
//         "message": message.toJson(),
//       };
// }
//
// class Message {
//   Message({
//     required this.error,
//   });
//
//   List<String> error;
//
//   factory Message.fromJson(Map<String, dynamic> json) => Message(
//         error: List<String>.from(json["error"].map((x) => x)),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "error": List<dynamic>.from(error.map((x) => x)),
//       };
// }
