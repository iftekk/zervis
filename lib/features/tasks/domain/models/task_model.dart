import 'dart:convert';

enum TaskStatus {
  pending('Pending'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;
  const TaskStatus(this.label);
}

enum TaskPriority {
  a('A'),
  b('B'),
  c('C'),
  d('D');

  final String label;
  const TaskPriority(this.label);
}

class TaskModel {
  final String id;
  final String name;
  final DateTime date;
  final String? time;
  final TaskStatus status;
  final TaskPriority priority;
  final String? reminder;
  final int estMinutes;
  final String? relatedGoalId;
  final String content;

  TaskModel({
    required this.id,
    required this.name,
    required this.date,
    this.time,
    this.status = TaskStatus.pending,
    this.priority = TaskPriority.b,
    this.reminder,
    this.estMinutes = 30,
    this.relatedGoalId,
    this.content = '',
  });

  TaskModel copyWith({
    String? name,
    DateTime? date,
    String? time,
    TaskStatus? status,
    TaskPriority? priority,
    String? reminder,
    int? estMinutes,
    String? relatedGoalId,
    String? content,
  }) {
    return TaskModel(
      id: id,
      name: name ?? this.name,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reminder: reminder ?? this.reminder,
      estMinutes: estMinutes ?? this.estMinutes,
      relatedGoalId: relatedGoalId ?? this.relatedGoalId,
      content: content ?? this.content,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
        'time': time,
        'status': status.name,
        'priority': priority.name,
        'reminder': reminder,
        'estMinutes': estMinutes,
        'relatedGoalId': relatedGoalId,
        'content': content,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'],
        name: json['name'],
        date: DateTime.parse(json['date']),
        time: json['time'],
        status: TaskStatus.values.byName(json['status'] ?? 'pending'),
        priority: TaskPriority.values.byName(json['priority'] ?? 'b'),
        reminder: json['reminder'],
        estMinutes: json['estMinutes'] ?? 30,
        relatedGoalId: json['relatedGoalId'],
        content: json['content'] ?? '',
      );

  static String encode(List<TaskModel> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  static List<TaskModel> decode(String source) =>
      (jsonDecode(source) as List).map((t) => TaskModel.fromJson(t)).toList();
}
