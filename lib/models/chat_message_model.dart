import 'brief_api_model.dart';

class ChatMessageModel {
  final String id;
  final String role;        // 'user' | 'assistant'
  final String content;
  final DateTime timestamp;

  /// 'text' (default) or 'brief'.
  /// Brief messages render as a styled card bubble instead of a plain bubble.
  final String messageType;

  /// Populated when [messageType] == 'brief'.
  final BriefEntry? briefEntry;

  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.messageType = 'text',
    this.briefEntry,
  });

  ChatMessageModel copyWith({
    String? id,
    String? role,
    String? content,
    DateTime? timestamp,
    String? messageType,
    BriefEntry? briefEntry,
  }) {
    return ChatMessageModel(
      id:          id          ?? this.id,
      role:        role        ?? this.role,
      content:     content     ?? this.content,
      timestamp:   timestamp   ?? this.timestamp,
      messageType: messageType ?? this.messageType,
      briefEntry:  briefEntry  ?? this.briefEntry,
    );
  }

  factory ChatMessageModel.user(String content) => ChatMessageModel(
    id:        DateTime.now().millisecondsSinceEpoch.toString(),
    role:      'user',
    content:   content,
    timestamp: DateTime.now(),
  );

  factory ChatMessageModel.assistant(String content) => ChatMessageModel(
    id:        DateTime.now().millisecondsSinceEpoch.toString(),
    role:      'assistant',
    content:   content,
    timestamp: DateTime.now(),
  );

  /// Creates a special brief-card message from a [BriefEntry].
  factory ChatMessageModel.brief(BriefEntry entry) => ChatMessageModel(
    id:          '${DateTime.now().millisecondsSinceEpoch}_brief_${entry.slot}',
    role:        'assistant',
    content:     entry.title,   // used as fallback text
    timestamp:   DateTime.now(),
    messageType: 'brief',
    briefEntry:  entry,
  );

  // ── JSON serialization (used by SharedPreferences history) ──────────────────

  Map<String, dynamic> toJson() => {
    'id':   id,
    'role': role,
    'content': content,
    'ts':  timestamp.toIso8601String(),
    'type': messageType,
    if (briefEntry != null) 'brief': briefEntry!.toJson(),
  };

  factory ChatMessageModel.fromJson(Map<String, dynamic> m) {
    final type = m['type'] as String? ?? 'text';
    BriefEntry? entry;
    if (type == 'brief' && m['brief'] != null) {
      try {
        entry = BriefEntry.fromJson(m['brief'] as Map<String, dynamic>);
      } catch (_) {}
    }
    return ChatMessageModel(
      id:          m['id']      as String,
      role:        m['role']    as String,
      content:     m['content'] as String,
      timestamp:   DateTime.parse(m['ts'] as String),
      messageType: type,
      briefEntry:  entry,
    );
  }
}

class FoodOptionModel {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final String deliveryTime;
  final String priceRange;
  final List<String> tags;
  final String? image;
  final String partner;
  final String? deepLink;
  final double certaintyScore;

  const FoodOptionModel({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.deliveryTime,
    required this.priceRange,
    required this.tags,
    this.image,
    required this.partner,
    this.deepLink,
    required this.certaintyScore,
  });

  factory FoodOptionModel.fromJson(Map<String, dynamic> json) => FoodOptionModel(
    id:             json['id'] ?? '',
    name:           json['name'] ?? '',
    cuisine:        json['cuisine'] ?? '',
    rating:         (json['rating'] as num?)?.toDouble() ?? 0,
    deliveryTime:   json['deliveryTime'] ?? '',
    priceRange:     json['priceRange'] ?? '',
    tags:           List<String>.from(json['tags'] ?? []),
    image:          json['image'],
    partner:        json['partner'] ?? '',
    deepLink:       json['deepLink'],
    certaintyScore: (json['certaintyScore'] as num?)?.toDouble() ?? 0,
  );
}
