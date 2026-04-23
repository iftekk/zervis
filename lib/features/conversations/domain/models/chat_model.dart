enum MessageSender { user, ai }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final String? suggestedTask; // Stores the task title if AI suggests one
  final bool isSuggestionAccepted;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.suggestedTask,
    this.isSuggestionAccepted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'sender': sender.name,
    'timestamp': timestamp.toIso8601String(),
    'suggestedTask': suggestedTask,
    'isSuggestionAccepted': isSuggestionAccepted,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'],
    text: json['text'],
    sender: MessageSender.values.byName(json['sender']),
    timestamp: DateTime.parse(json['timestamp']),
    suggestedTask: json['suggestedTask'],
    isSuggestionAccepted: json['isSuggestionAccepted'] ?? false,
  );

  ChatMessage copyWith({
    String? id,
    String? text,
    MessageSender? sender,
    DateTime? timestamp,
    String? suggestedTask,
    bool? isSuggestionAccepted,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      suggestedTask: suggestedTask ?? this.suggestedTask,
      isSuggestionAccepted: isSuggestionAccepted ?? this.isSuggestionAccepted,
    );
  }
}

class ConversationModel {
  final String id;
  final String title;
  final List<ChatMessage> messages;
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.title,
    required this.messages,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'messages': messages.map((m) => m.toJson()).toList(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ConversationModel.fromJson(Map<String, dynamic> json) => ConversationModel(
    id: json['id'],
    title: json['title'],
    messages: (json['messages'] as List).map((m) => ChatMessage.fromJson(m)).toList(),
    updatedAt: DateTime.parse(json['updatedAt']),
  );
}
