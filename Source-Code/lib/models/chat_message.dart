class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.connectionId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.isFromCurrentUser = false,
  });

  final String id;
  final String connectionId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool isFromCurrentUser;

  Map<String, dynamic> toJson() => {
        'id': id,
        'connectionId': connectionId,
        'senderName': senderName,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
        'isFromCurrentUser': isFromCurrentUser,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        connectionId: (json['connectionId'] as String?) ?? '',
        senderName: (json['senderName'] as String?) ?? 'Member',
        text: (json['text'] as String?) ?? '',
        sentAt: DateTime.tryParse((json['sentAt'] as String?) ?? '') ??
            DateTime.now(),
        isFromCurrentUser: (json['isFromCurrentUser'] as bool?) ?? false,
      );
}
