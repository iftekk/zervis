import 'dart:convert';

class ScheduledMessage {
  final String id;
  final String content;
  final DateTime scheduledAt;

  ScheduledMessage({
    required this.id,
    required this.content,
    required this.scheduledAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'scheduledAt': scheduledAt.toIso8601String(),
  };

  factory ScheduledMessage.fromJson(Map<String, dynamic> json) => ScheduledMessage(
    id: json['id'],
    content: json['content'],
    scheduledAt: DateTime.parse(json['scheduledAt']),
  );

  static String encode(List<ScheduledMessage> msgs) =>
      jsonEncode(msgs.map((m) => m.toJson()).toList());

  static List<ScheduledMessage> decode(String source) =>
      (jsonDecode(source) as List).map((m) => ScheduledMessage.fromJson(m)).toList();
}
