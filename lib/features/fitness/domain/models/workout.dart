class Workout {
  final String id;
  final String name;
  final String date;
  final String time;
  final String unit;
  final String status;
  final int reps;
  final int sets;
  final bool isCompleted;

  Workout({
    required this.id,
    required this.name,
    required this.date,
    required this.time,
    required this.unit,
    required this.status,
    required this.reps,
    required this.sets,
    this.isCompleted = false,
  });

  Workout copyWith({
    String? id,
    String? name,
    String? date,
    String? time,
    String? unit,
    String? status,
    int? reps,
    int? sets,
    bool? isCompleted,
  }) {
    return Workout(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      time: time ?? this.time,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      reps: reps ?? this.reps,
      sets: sets ?? this.sets,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
