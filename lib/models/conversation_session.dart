class ConversationSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final int messageCount;

  ConversationSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastUpdated,
    required this.messageCount,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'lastUpdated': lastUpdated.toIso8601String(),
    'messageCount': messageCount,
  };

  factory ConversationSession.fromJson(Map<String, dynamic> json) => ConversationSession(
    id: json['id'],
    title: json['title'],
    createdAt: DateTime.parse(json['createdAt']),
    lastUpdated: DateTime.parse(json['lastUpdated']),
    messageCount: json['messageCount'],
  );
}

