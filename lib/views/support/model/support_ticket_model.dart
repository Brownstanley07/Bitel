class SupportTicket {
  SupportTicket({required this.id, required this.token, required this.subject, required this.message, required this.status, required this.replies});
  final int id;
  final String token;
  final String subject;
  final String message;
  final int status;
  final List<SupportReply> replies;

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
    id: int.tryParse('${json['id'] ?? 0}') ?? 0,
    token: '${json['token'] ?? ''}', subject: '${json['subject'] ?? ''}',
    message: '${json['desc'] ?? ''}', status: int.tryParse('${json['status'] ?? 0}') ?? 0,
    replies: ((json['conversations'] as List?) ?? []).map((e) => SupportReply.fromJson(Map<String, dynamic>.from(e))).toList(),
  );
}

class SupportReply {
  SupportReply({required this.message, required this.senderType});
  final String message;
  final String senderType;
  factory SupportReply.fromJson(Map<String, dynamic> json) => SupportReply(message: '${json['message'] ?? ''}', senderType: '${json['sender_type'] ?? ''}');
}

class SupportTicketsResponse {
  SupportTicketsResponse(this.tickets);
  final List<SupportTicket> tickets;
  factory SupportTicketsResponse.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json['data'] ?? {});
    final page = Map<String, dynamic>.from(data['tickets'] ?? {});
    return SupportTicketsResponse(((page['data'] as List?) ?? []).map((e) => SupportTicket.fromJson(Map<String, dynamic>.from(e))).toList());
  }
}
