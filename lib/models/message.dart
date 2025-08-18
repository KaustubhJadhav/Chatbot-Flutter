import 'package:uuid/uuid.dart';

enum MessageType {
  text,
  link,
  document,
}

enum MessageSender {
  user,
  bot,
}

class Message {
  final String id;
  final String content;
  final MessageType type;
  final MessageSender sender;
  final DateTime timestamp;
  final List<String>? suggestions;

  Message({
    String? id,
    required this.content,
    this.type = MessageType.text,
    required this.sender,
    DateTime? timestamp,
    this.suggestions,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.toString(),
      'sender': sender.toString(),
      'timestamp': timestamp.toIso8601String(),
      'suggestions': suggestions,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      content: json['content'],
      type: MessageType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MessageType.text,
      ),
      sender: MessageSender.values.firstWhere(
        (e) => e.toString() == json['sender'],
        orElse: () => MessageSender.user,
      ),
      timestamp: DateTime.parse(json['timestamp']),
      suggestions: (json['suggestions'] as List<dynamic>?)?.cast<String>(),
    );
  }
}
