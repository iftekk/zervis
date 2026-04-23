import 'dart:convert';

class Goal {
  final String id;
  final String name;
  final String description;
  final DateTime targetDate;
  final GoalLevel level;
  final List<String> types;
  final List<GoalUpdate> updates;
  final DateTime createdAt;

  Goal({
    required this.id,
    required this.name,
    required this.description,
    required this.targetDate,
    required this.level,
    required this.types,
    this.updates = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Goal copyWith({
    String? name,
    String? description,
    DateTime? targetDate,
    GoalLevel? level,
    List<String>? types,
    List<GoalUpdate>? updates,
  }) {
    return Goal(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      level: level ?? this.level,
      types: types ?? this.types,
      updates: updates ?? this.updates,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'targetDate': targetDate.toIso8601String(),
    'level': level.name,
    'types': types,
    'updates': updates.map((u) => u.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    id: json['id'],
    name: json['name'],
    description: json['description'] ?? '',
    targetDate: DateTime.parse(json['targetDate']),
    level: GoalLevel.values.firstWhere(
      (e) => e.name == json['level'],
      orElse: () => GoalLevel.basic,
    ),
    types: List<String>.from(json['types'] ?? []),
    updates: (json['updates'] as List?)
        ?.map((u) => GoalUpdate.fromJson(u))
        .toList() ?? [],
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );

  static String encode(List<Goal> goals) =>
      jsonEncode(goals.map((g) => g.toJson()).toList());

  static List<Goal> decode(String source) =>
      (jsonDecode(source) as List).map((g) => Goal.fromJson(g)).toList();
}

enum GoalLevel {
  basic('Basic Goal', 'Takes minimum 2 days to 60 days'),
  midLevel('Mid-Level Goal', 'Takes minimum 15 days to 120 days'),
  ultimate('Ultimate Goal', 'Long term goal, minimum 30 days');

  final String label;
  final String subtitle;
  const GoalLevel(this.label, this.subtitle);
}

class GoalUpdate {
  final String id;
  final String content;
  final DateTime date;
  final bool isAiNote;

  GoalUpdate({
    required this.id,
    required this.content,
    required this.date,
    this.isAiNote = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'date': date.toIso8601String(),
    'isAiNote': isAiNote,
  };

  factory GoalUpdate.fromJson(Map<String, dynamic> json) => GoalUpdate(
    id: json['id'],
    content: json['content'],
    date: DateTime.parse(json['date']),
    isAiNote: json['isAiNote'] ?? false,
  );
}
